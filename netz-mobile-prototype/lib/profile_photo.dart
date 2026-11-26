part of 'prototype.dart';

extension _ProfilePhoto on _PrototypeState {
  void editProfilePhoto({bool onboarding = false}) {
    draftAvatarId = avatarId;
    draftPhoto = profilePhoto;
    draftPhotoZoom = photoZoom;
    photoOnboarding = onboarding;
    photoError = null;
    go('profile-photo');
  }

  Widget personalAvatar(double size, {bool draft = false}) {
    final bytes = draft ? draftPhoto : profilePhoto;
    final id = draft ? draftAvatarId : avatarId;
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: bytes != null
            ? Transform.scale(
                scale: draft ? draftPhotoZoom : photoZoom,
                child: Image.memory(
                  bytes,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const NetzIcon(Icons.person_outline),
                ),
              )
            : id != null
            ? CharacterAvatar(id, size: size)
            : Container(
                decoration: const BoxDecoration(gradient: Z.gradient),
                child: NetzIcon(
                  Icons.person_outline_rounded,
                  size: size * .54,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  void chooseAvatar(int id) => update(() {
    draftAvatarId = id;
    draftPhoto = null;
    draftPhotoZoom = 1;
    photoError = null;
  });

  Future<void> pickProfilePhoto(ImageSource source) async {
    if (photoBusy) return;
    update(() {
      photoBusy = true;
      photoError = null;
    });
    try {
      Uint8List? bytes;
      if (widget.photoPicker != null) {
        bytes = await widget.photoPicker!(source);
      } else {
        final file = await ImagePicker().pickImage(
          source: source,
          preferredCameraDevice: CameraDevice.front,
          requestFullMetadata: false,
        );
        if (file == null) return;
        if (await file.length() > 5 * 1024 * 1024) {
          throw const FormatException('Choose a photo smaller than 5 MB.');
        }
        bytes = await file.readAsBytes();
      }
      if (bytes == null) return;
      if (bytes.length > 5 * 1024 * 1024) {
        throw const FormatException('Choose a photo smaller than 5 MB.');
      }
      // Decode before accepting, bound resolution, then re-encode pixels only.
      // Source EXIF/location metadata is not copied into the profile image.
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      ui.ImageDescriptor? descriptor;
      ui.Codec? codec;
      try {
        descriptor = await ui.ImageDescriptor.encoded(buffer);
        if (descriptor.width * descriptor.height > 16000000) {
          throw const FormatException('Choose a photo up to 16 megapixels.');
        }
        final maxSide = descriptor.width > descriptor.height
            ? descriptor.width
            : descriptor.height;
        final factor = maxSide > 768 ? 768 / maxSide : 1.0;
        codec = await descriptor.instantiateCodec(
          targetWidth: (descriptor.width * factor).round().clamp(1, 768),
          targetHeight: (descriptor.height * factor).round().clamp(1, 768),
        );
        final frame = await codec.getNextFrame();
        final png = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        frame.image.dispose();
        if (!mounted || route != 'profile-photo') return;
        if (png == null) {
          throw const FormatException('This photo could not be read.');
        }
        update(() {
          draftPhoto = png.buffer.asUint8List();
          draftAvatarId = null;
          draftPhotoZoom = 1;
        });
      } finally {
        codec?.dispose();
        descriptor?.dispose();
        buffer.dispose();
      }
    } on FormatException catch (error) {
      if (mounted) update(() => photoError = error.message);
    } catch (_) {
      if (mounted) {
        update(
          () => photoError = 'Could not open this photo. Try Gallery, choose another image, or allow camera access in your device settings.',
        );
      }
    } finally {
      if (mounted) update(() => photoBusy = false);
    }
  }

  void saveProfilePhoto() {
    if (photoBusy || (draftPhoto == null && draftAvatarId == null)) return;
    update(() {
      avatarId = draftAvatarId;
      profilePhoto = draftPhoto;
      photoZoom = draftPhotoZoom;
    });
    go(photoOnboarding ? 'home' : 'profile', root: true);
  }

  Widget profilePhotoPage() => body([
    const SizedBox(height: 8),
    Row(
      children: [
        IconButton(
          tooltip: 'Cancel photo changes',
          onPressed: photoBusy ? null : back,
          icon: const NetzIcon(Icons.arrow_back_rounded),
        ),
        const Expanded(
          child: Text(
            'YOUR Net Z IDENTITY',
            style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: Z.muted),
          ),
        ),
        const Brand(),
      ],
    ),
    const SizedBox(height: 18),
    Text('Choose your look', style: Theme.of(context).textTheme.headlineMedium),
    Z.small,
    const Text(
      'A little personality. A lot more you.\nPick a character or use your own photo.',
      style: TextStyle(color: Z.muted),
    ),
    const SizedBox(height: 18),
    Center(
      child: Column(
        children: [
          AnimatedContainer(
            duration: motionOff
                ? Duration.zero
                : const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: Z.gradient,
              boxShadow: [
                BoxShadow(
                  color: Z.violet.withValues(alpha: .12),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: personalAvatar(88, draft: true),
            ),
          ),
          Z.small,
          Text(
            draftPhoto != null
                ? 'Your photo'
                : draftAvatarId != null
                ? '${avatarNames[draftAvatarId!]} selected'
                : 'Make it yours',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
    if (draftPhoto != null) ...[
      const SizedBox(height: 8),
      Row(
        children: [
          const Text('Zoom', style: TextStyle(fontSize: 12)),
          Expanded(
            child: Slider(
              value: draftPhotoZoom,
              min: 1,
              max: 2,
              label: '${draftPhotoZoom.toStringAsFixed(1)}×',
              onChanged: photoBusy
                  ? null
                  : (v) => update(() => draftPhotoZoom = v),
            ),
          ),
          TextButton(
            onPressed: photoBusy
                ? null
                : () => update(() {
                    draftPhoto = null;
                    draftPhotoZoom = 1;
                  }),
            child: const Text('Remove'),
          ),
        ],
      ),
    ],
    const SizedBox(height: 20),
    Text('Meet your avatars', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 4),
    const Text(
      'Six characters. Choose whoever feels like you.',
      style: TextStyle(fontSize: 12, color: Z.muted),
    ),
    Z.gap,
    LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 20) / 3;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(6, (id) {
            final selected = draftAvatarId == id && draftPhoto == null;
            return SizedBox(
              width: width,
              child: Semantics(
                button: true,
                selected: selected,
                label: 'Choose ${avatarNames[id]} avatar',
                child: InkWell(
                  onTap: photoBusy ? null : () => chooseAvatar(id),
                  borderRadius: BorderRadius.circular(MobileSize.cardRadius),
                  child: AnimatedContainer(
                    duration: motionOff
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? Z.lavender : Colors.white,
                      borderRadius: BorderRadius.circular(
                        MobileSize.cardRadius,
                      ),
                      border: Border.all(
                        color: selected ? Z.violet : Z.line,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CharacterAvatar(id, size: 60),
                            if (selected)
                              const Positioned(
                                right: 0,
                                bottom: 0,
                                child: CircleAvatar(
                                  radius: 9,
                                  backgroundColor: Z.violet,
                                  child: NetzIcon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          avatarNames[id],
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    ),
    const SizedBox(height: 18),
    Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: photoBusy
                ? null
                : () => pickProfilePhoto(ImageSource.gallery),
            icon: const NetzIcon(Icons.photo_library_outlined),
            label: const Text('Gallery'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: photoBusy
                ? null
                : () => pickProfilePhoto(ImageSource.camera),
            icon: const NetzIcon(Icons.photo_camera_outlined),
            label: const Text('Camera'),
          ),
        ),
      ],
    ),
    if (kIsWeb)
      const Padding(
        padding: EdgeInsets.only(top: 4),
        child: Text(
          'Camera availability depends on your browser. Gallery always lets you choose a file.',
          style: TextStyle(fontSize: 11, color: Z.muted),
        ),
      ),
    if (photoBusy)
      const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      ),
    if (photoError != null)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Semantics(
          liveRegion: true,
          child: Text(
            photoError!,
            style: const TextStyle(color: Color(0xffad284c), fontSize: 12),
          ),
        ),
      ),
    Z.gap,
    ActionButton(
      photoOnboarding ? 'Continue to Net Z' : 'Save profile photo',
      onTap: photoBusy || (draftPhoto == null && draftAvatarId == null)
          ? null
          : saveProfilePhoto,
    ),
    Z.small,
    const Center(
      child: Text(
        'You can change this anytime in Profile.',
        style: TextStyle(fontSize: 12, color: Z.muted),
      ),
    ),
    const SizedBox(height: 12),
    previewNote(
      'Design preview · no account is created. Photos stay in this session and are not uploaded. Reloading clears your choice.',
    ),
  ]);
}
