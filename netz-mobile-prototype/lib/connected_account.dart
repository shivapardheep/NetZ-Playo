part of 'connected.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.api});
  final NetzApi api;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) => AppPage(
      title: 'Your space',
      child: PageBody(
        children: [
          if (api.user == null) ...[
            const SizedBox(height: 20),
            const Brand(large: true),
            Z.gap,
            EmptyCard(
              title: 'One Net Z account',
              copy: 'Sign in to keep your bookings, orders, training, and games connected.',
              action: 'Sign in',
              onTap: () => push(context, AuthPage(api: api)),
            ),
            Z.gap,
            ActionButton(
              'Create an account',
              secondary: true,
              onTap: () => push(context, AuthPage(api: api, register: true)),
            ),
          ] else ...[
            const ClubHeading(
              eyebrow: 'Account',
              title: 'Your profile',
              icon: Icons.person_outline_rounded,
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Z.blue.withValues(alpha: .25),
                            width: 2,
                          ),
                        ),
                        child: UserAvatar(user: api.user, size: 68),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Net Z player',
                              style: TextStyle(
                                color: Z.blue,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              api.user!['name'],
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              api.user!['email'],
                              style: const TextStyle(
                                color: Z.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Z.gap,
                  ActionButton(
                    'Edit profile & picture',
                    secondary: true,
                    onTap: () => push(context, ProfileEditor(api: api)),
                  ),
                ],
              ),
            ),
            Z.gap,
            if (academyList(api,'memberships', personal:true).isNotEmpty || academyList(api,'documents',personal:true).isNotEmpty) ...[
              AcademyDocumentList(api:api,preview:true),
              Z.gap,
            ],
            Panel(
              child: Column(
                children: [
                  InfoRow(
                    'My activity',
                    'Courts, games and your calendar',
                    icon: Icons.calendar_month_rounded,
                    onTap: () => push(context, ActivityPage(api: api)),
                  ),
                  InfoRow(
                    'Orders',
                    'Your gear and fulfilment updates',
                    icon: Icons.shopping_bag_outlined,
                    onTap: () => push(
                      context,
                      ActivityPage(api: api, initial: 'Orders'),
                    ),
                  ),
                  InfoRow(
                    'My academy',
                    'Application, attendance and coaching notes',
                    icon: Icons.school_outlined,
                    onTap: () => push(
                      context,
                      AppPage(
                        title: 'My academy',
                        child: AcademyView(api: api, initial: 'My training'),
                      ),
                    ),
                  ),
                  InfoRow(
                    'Notifications',
                    'Updates from your connected account',
                    icon: Icons.notifications_none,
                    onTap: () => push(
                      context,
                      ActivityPage(api: api, initial: 'Notifications'),
                    ),
                  ),
                  InfoRow(
                    'Help & support',
                    'Send a request to the team',
                    icon: Icons.chat_bubble_outline,
                    onTap: () => push(context, SupportPage(api: api)),
                  ),
                ],
              ),
            ),
            if (api.has('coach')) ...[
              const SectionTitle('Your assigned spaces'),
              ActionButton(
                'Coach workspace',
                onTap: () => push(context, AcademyCoachPage(api: api)),
              ),
            ],
            if (api.has('umpire')) ...[
              Z.gap,
              ActionButton(
                'Umpire · assigned matches',
                onTap: () => push(
                  context,
                  AppPage(
                    title: 'Assigned matches',
                    child: TournamentView(api: api),
                  ),
                ),
              ),
            ],
            Z.gap,
            TextButton(
              onPressed: () async {
                try {
                  await api.signOut();
                  if (context.mounted) message(context, 'You have signed out.');
                } catch (e) {
                  if (context.mounted) message(context, e.toString());
                }
              },
              child: const Text('Sign out'),
            ),
          ],
          Z.gap,
          InfoRow(
            'Replay the Net Z opening',
            'Brand motion follows your device motion preference',
            icon: Icons.play_circle_outline,
            onTap: () => push(context, const LogoReplay()),
          ),
          const PreviewLabel(),
        ],
      ),
    ),
  );
}

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key, required this.api});
  final NetzApi api;
  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor>
    with SafeOperation<ProfileEditor> {
  late final name = TextEditingController(text: widget.api.user?['name'] ?? '');
  late int? avatar = widget.api.user?['avatar'];
  late String? photo = widget.api.user?['photo'];
  double zoom = 1;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> pick(ImageSource source) => perform(() async {
    final file = await ImagePicker().pickImage(
      source: source,
      requestFullMetadata: false,
      preferredCameraDevice: CameraDevice.front,
    );
    if (file == null) return;
    if (await file.length() > 5 * 1024 * 1024) {
      throw const FormatException('Choose an image smaller than 5 MB.');
    }
    final bytes = await file.readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      if (descriptor.width * descriptor.height > 16000000) {
        throw const FormatException('Choose an image up to 16 megapixels.');
      }
      final factor =
          768 /
          (descriptor.width > descriptor.height
              ? descriptor.width
              : descriptor.height);
      codec = await descriptor.instantiateCodec(
        targetWidth: (descriptor.width * factor).round(),
        targetHeight: (descriptor.height * factor).round(),
      );
      final frame = await codec.getNextFrame();
      final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      if (mounted && png != null) {
        setState(() {
          photo =
              'data:image/png;base64,${base64Encode(png.buffer.asUint8List())}';
          avatar = null;
          zoom = 1;
        });
      }
    } finally {
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  });
  Future<String?> cropped() async {
    if (photo == null) return null;
    final codec = await ui.instantiateImageCodec(
      base64Decode(photo!.split(',').last),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final side =
        (image.width < image.height ? image.width : image.height) / zoom;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(
      image,
      Rect.fromCenter(
        center: Offset(image.width / 2, image.height / 2),
        width: side,
        height: side,
      ),
      const Rect.fromLTWH(0, 0, 384, 384),
      Paint(),
    );
    final picture = recorder.endRecording();
    final output = await picture.toImage(384, 384);
    final png = await output.toByteData(format: ui.ImageByteFormat.png);
    output.dispose();
    picture.dispose();
    image.dispose();
    codec.dispose();
    return 'data:image/png;base64,${base64Encode(png!.buffer.asUint8List())}';
  }

  @override
  Widget build(BuildContext viewContext) => AppPage(
    title: 'Make it your own',
    child: PageBody(
      children: [
        const Text(
          'Choose your look',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        Z.small,
        const Text(
          'An avatar or a photo. A little more you.',
          style: TextStyle(color: Z.muted),
        ),
        const SizedBox(height: 24),
        Center(
          child: ClipOval(
            child: Transform.scale(
              scale: photo == null ? 1 : zoom,
              child: UserAvatar(
                user: {'avatar': avatar, 'photo': photo},
                size: 112,
              ),
            ),
          ),
        ),
        if (photo != null) ...[
          Slider(
            value: zoom,
            min: 1,
            max: 2,
            label: '${zoom.toStringAsFixed(1)}×',
            onChanged: busy ? null : (v) => setState(() => zoom = v),
          ),
          const Center(
            child: Text(
              'Adjust your framing',
              style: TextStyle(fontSize: 11, color: Z.muted),
            ),
          ),
        ],
        Z.gap,
        TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        const SectionTitle('Pick your character'),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < 6; i++)
                SizedBox(
                  width: (box.maxWidth - 24) / 3,
                  child: InkWell(
                    onTap: busy
                        ? null
                        : () => setState(() {
                            avatar = i;
                            photo = null;
                            zoom = 1;
                          }),
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: NetzMotion.duration(context, 180),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: avatar == i ? Z.lavender : Colors.white,
                        border: Border.all(
                          color: avatar == i ? Z.blue : Z.line,
                          width: avatar == i ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          CharacterAvatar(i, size: 54),
                          const SizedBox(height: 6),
                          Text(
                            '${avatarNames[i]}${avatar == i ? ' ✓' : ''}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Z.gap,
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ActionButton(
              'Gallery',
              secondary: true,
              icon: Icons.photo_library_outlined,
              onTap: busy ? null : () => pick(ImageSource.gallery),
            ),
            ActionButton(
              'Camera',
              secondary: true,
              icon: Icons.camera_alt_outlined,
              onTap: busy ? null : () => pick(ImageSource.camera),
            ),
          ],
        ),
        operationError(),
        Z.gap,
        ActionButton(
          busy ? 'Saving…' : 'Save profile',
          onTap: busy || (avatar == null && photo == null)
              ? null
              : () => perform(() async {
                  final normalized = await cropped();
                  await widget.api.saveProfile({
                    'name': name.text,
                    'avatar': avatar,
                    'photo': normalized,
                  });
                  if (mounted) {
                    message(context, 'Profile saved to your account.');
                    Navigator.pop(context);
                  }
                }),
        ),
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel — keep my current profile'),
        ),
        const Text(
          'Your email is not included in game listings or participant conversations.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Z.muted),
        ),
      ],
    ),
  );
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key, required this.api, this.initial = 'Calendar'});
  final NetzApi api;
  final String initial;
  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage>
    with SafeOperation<ActivityPage> {
  late String category = widget.initial;
  final tabs = ScrollController();
  final activeTab = GlobalKey();
  String? tabActor;
  @override
  void initState() {
    super.initState();
    revealTab();
  }

  void revealTab() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !tabs.hasClients) return;
    final target = activeTab.currentContext?.findRenderObject();
    if (target != null) {
      tabs.position.ensureVisible(
        target,
        alignment: .5,
        duration: NetzMotion.duration(context, 180),
        curve: Curves.easeOutCubic,
      );
    }
  });
  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext viewContext) => ListenableBuilder(
    listenable: widget.api,
    builder: (viewContext, _) {
      final api = widget.api;
      if (tabActor != api.user?['id']) {
        tabActor = api.user?['id'];
        revealTab();
      }
      final bookings = api.list(api.account, 'bookings'),
          holds = api.list(api.account, 'holds'),
          orders = api.list(api.account, 'orders'),
          admissions = api.list(api.account, 'admissions'),
          notes = api.list(api.account, 'notifications');
      return AppPage(
        title: 'Your activity',
        actions: [
          IconButton(
            tooltip: 'Refresh activity',
            onPressed: api.refresh,
            icon: const NetzIcon(Icons.refresh),
          ),
        ],
        child: PageBody(
          children: [
            if (api.user == null)
              EmptyCard(
                title: 'Keep your game connected.',
                copy: 'Sign in to view your personal activity.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else ...[
              SingleChildScrollView(
                controller: tabs,
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final c in [
                      'Calendar',
                      'Bookings',
                      'Orders',
                      'Academy',
                      'Notifications',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: category == c ? activeTab : null,
                          label: Text(c),
                          selected: category == c,
                          onSelected: (_) {
                            setState(() => category = c);
                            revealTab();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Z.gap,
              if (category == 'Calendar') ...[
                for (final c in academyList(api, 'classes', personal: true))
                  AcademyClassCard(api: api, session: c, personal: true),
              ],
              if (category == 'Academy') ...[
                ActionButton(
                  'Open my academy',
                  onTap: () => push(
                    context,
                    AppPage(
                      title: 'My academy',
                      child: AcademyView(api: api, initial: 'My training'),
                    ),
                  ),
                ),
                Z.gap,
              ],
              if (category == 'Calendar' || category == 'Bookings') ...[
                for (final h in holds)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MobileSize.gap),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Tag('Checkout in progress'),
                          Z.small,
                          Text(
                            h['quote']['venue'],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${h['quote']['date']} · ${timeLabel(h['quote']['hour'])} · Court ${h['quote']['court']}',
                          ),
                          const Text(
                            'Resume before the temporary hold expires. No payment has been collected.',
                            style: TextStyle(
                              fontSize: MobileSize.caption,
                              color: Z.muted,
                            ),
                          ),
                          Z.small,
                          ActionButton(
                            'Resume checkout',
                            onTap: () => push(
                              context,
                              BookingCheckoutPage(api: api, holdId: h['id']),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (bookings.isEmpty && holds.isEmpty)
                  EmptyCard(
                    icon: Icons.calendar_month_rounded,
                    title: 'Make room for a little play.',
                    copy: 'Your court reservations will appear here.',
                    action: 'Find a court',
                    onTap: () => push(
                      context,
                      AppPage(
                        title: 'Venues',
                        child: VenuesView(api: api),
                      ),
                    ),
                  ),
                for (final b in bookings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Tag(b['status'].toString().replaceAll('_', ' ')),
                          Z.small,
                          Text(
                            b['venue'],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Z.small,
                          Text(
                            '${b['date']} · ${timeLabel(b['hour'])} · Court ${b['court']}',
                          ),
                          Text(
                            'Demo value ${rupees(b['amount'])} · no payment',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Z.muted,
                            ),
                          ),
                          Text(
                            'Reference ${b['id'].toString().substring(0, 8)}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Z.muted,
                            ),
                          ),
                          if (b['terms'] != null)
                            ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              title: const Text(
                                'Accepted reservation terms',
                                style: TextStyle(fontSize: MobileSize.caption),
                              ),
                              children: [
                                Text(
                                  b['terms']['text'],
                                  style: const TextStyle(
                                    fontSize: MobileSize.caption,
                                    color: Z.muted,
                                  ),
                                ),
                                Text(
                                  'Version ${b['terms']['version']}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Z.muted,
                                  ),
                                ),
                              ],
                            ),
                          if (b['status'] != 'cancelled')
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => perform(() async {
                                      await api.request(
                                        '/bookings/${b['id']}/cancel',
                                        method: 'POST',
                                        body: {},
                                      );
                                      await api.refresh();
                                    }),
                              child: const Text('Cancel demo reservation'),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (category == 'Calendar') ...[
                  const SectionTitle('Your games'),
                  for (final g in api.games.where(
                    (g) =>
                        g['membership'] == 'accepted' || g['is_host'] == true,
                  ))
                    GameCard(api: api, game: g),
                  const Text(
                    'Your academy publishes class dates after batch approval.',
                    style: TextStyle(fontSize: 11, color: Z.muted),
                  ),
                ],
              ],
              if (category == 'Orders') ...[
                if (orders.isEmpty)
                  EmptyCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Your gear journey starts here.',
                    copy: 'Orders placed on the website or in the app appear together.',
                    action: 'Explore the store',
                    onTap: () => push(context, StorePage(api: api)),
                  ),
                for (final o in orders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Tag(o['status'].toString().replaceAll('_', ' ')),
                          Z.small,
                          Text(
                            'Order ${o['id'].toString().substring(0, 8)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          for (final line in api.list(o, 'lines'))
                            Text(
                              '${line['name']} × ${line['quantity']}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          Z.small,
                          Text('${rupees(o['amount'])} · ${o['fulfilment']}'),
                          const Text(
                            'Demo order · no payment collected',
                            style: TextStyle(fontSize: 11, color: Z.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (category == 'Academy') ...[
                if (admissions.isEmpty)
                  const EmptyCard(
                    title: 'No earlier applications.',
                    copy: 'Open My academy to see your current training or available programmes.',
                  ),
                for (final a in admissions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Tag(a['status']),
                          Z.small,
                          Text(
                            a['venue'],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            a['plan'],
                            style: const TextStyle(color: Z.muted),
                          ),
                          Z.small,
                          Text(
                            a['status'] == 'approved'
                                ? 'Demo academy access approved. Plan payment and class seat are not included.'
                                : 'The academy team is reviewing your enquiry.',
                            style: const TextStyle(fontSize: 12),
                          ),
                          for (final record
                              in api
                                  .list(api.account, 'attendance')
                                  .where((r) => r['admission_id'] == a['id']))
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${record['date']} · ${record['status']}',
                              ),
                            ),
                          for (final f
                              in api
                                  .list(api.account, 'feedback')
                                  .where((f) => f['admission_id'] == a['id']))
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text('Coach note: ${f['text']}'),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (category == 'Notifications') ...[
                if (notes.isEmpty)
                  const EmptyCard(
                    icon: Icons.notifications_none_rounded,
                    title: 'You’re all caught up.',
                    copy: 'Your reservation, academy and order updates appear here.',
                  ),
                for (final n in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n['title'],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Z.small,
                          Text(n['body'], style: const TextStyle(fontSize: 12)),
                          Z.small,
                          Text(
                            n['created'].toString().substring(0, 10),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Z.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              operationError(),
            ],
            const PreviewLabel(),
          ],
        ),
      );
    },
  );
}

class SupportPage extends StatefulWidget {
  const SupportPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage>
    with SafeOperation<SupportPage> {
  final text = TextEditingController();
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext viewContext) => AppPage(
    title: 'We’re on your team',
    child: PageBody(
      children: [
        const RallyHeader(
          eyebrow: 'We’re on your team',
          title: 'How can we help?',
          copy: 'Share what happened. Track your requests in one place.',
          dark: false,
        ),
        Z.gap,
        TextField(
          controller: text,
          maxLines: 5,
          maxLength: 2000,
          decoration: const InputDecoration(labelText: 'Tell us what happened'),
        ),
        operationError(),
        ActionButton(
          busy ? 'Sending…' : 'Send support request',
          onTap: busy
              ? null
              : () => perform(() async {
                  if (!await signedIn(context, widget.api) || !mounted) return;
                  await widget.api.request(
                    '/support',
                    method: 'POST',
                    body: {'text': text.text},
                  );
                  text.clear();
                  await widget.api.refresh();
                  if (mounted) {
                    message(context, 'Request saved for your platform team.');
                  }
                }),
        ),
        const SectionTitle('Your requests'),
        if (widget.api.list(widget.api.account, 'support').isEmpty)
          const EmptyCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'A conversation starts here.',
            copy: 'Once you send a request, you can follow its status in this space.',
          ),
        for (final t in widget.api.list(widget.api.account, 'support'))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: EmptyCard(
              title: t['status'] == 'open' ? 'Open request' : 'Resolved',
              copy: t['text'],
            ),
          ),
      ],
    ),
  );
}

class CoachPage extends StatefulWidget {
  const CoachPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<CoachPage> createState() => _CoachPageState();
}

class _CoachPageState extends State<CoachPage> with SafeOperation<CoachPage> {
  List<Json> _students = [];
  String? viewer;
  List<Json> get students => viewer == widget.api.user?['id']
      ? _students.where((s) => widget.api.has('coach', s['venue_id'])).toList()
      : [];
  String? get selectedStudent => students.any((s) => s['id'] == student)
      ? student
      : students.firstOrNull?['id'];
  String? student;
  final feedback = TextEditingController();
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    feedback.dispose();
    super.dispose();
  }

  Future<void> load() => perform(() async {
    final actor = widget.api.user?['id'];
    final result = await widget.api.request('/teaching');
    if (mounted && actor == widget.api.user?['id']) {
      setState(() {
        viewer = actor;
        _students = (result as List).map((s) => Json.from(s)).toList();
        if (students.isNotEmpty) student = students.first['id'];
      });
    }
  });
  @override
  Widget build(BuildContext viewContext) => ListenableBuilder(
    listenable: widget.api,
    builder: (viewContext, _) => AppPage(
      title: 'Coach workspace',
      child: PageBody(
        children: [
          if (!widget.api.has('coach'))
            const EmptyCard(
              title: 'This space is no longer available.',
              copy: 'Your current account has no coach assignment.',
            )
          else ...[
            const Text(
              'Player feedback',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            Z.gap,
            if (students.isEmpty)
              const EmptyCard(
                title: 'No assigned learners yet',
                copy: 'Approved demo learners in your assigned branch appear here.',
              )
            else ...[
              DropdownButtonFormField<String>(
                key: ValueKey(students.map((s) => s['id']).join(',')),
                initialValue: selectedStudent,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Learner · assigned branch',
                ),
                items: students
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s['id'],
                        child: Text(
                          '${s['name']} · ${s['venue']}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (s) => setState(() => student = s),
              ),
              Z.gap,
              TextField(
                controller: feedback,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Private training feedback',
                ),
              ),
              Z.gap,
              ActionButton(
                busy ? 'Sending…' : 'Share with learner',
                onTap: busy
                    ? null
                    : () => perform(() async {
                        await widget.api.request(
                          '/teaching/feedback',
                          method: 'POST',
                          body: {
                            'admission_id': selectedStudent,
                            'text': feedback.text,
                          },
                        );
                        feedback.clear();
                        if (mounted) {
                          message(
                            context,
                            'Feedback saved to the learner’s academy record.',
                          );
                        }
                      }),
              ),
            ],
            operationError(),
            TextButton(
              onPressed: busy ? null : load,
              child: const Text('Refresh learners'),
            ),
          ],
        ],
      ),
    ),
  );
}

class LogoReplay extends StatefulWidget {
  const LogoReplay({super.key});
  @override
  State<LogoReplay> createState() => _LogoReplayState();
}

class _LogoReplayState extends State<LogoReplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: BrandOpening.duration,
  );
  bool started = false, finished = false;
  void finish() {
    if (!mounted || finished) return;
    finished = true;
    controller.stop();
    Navigator.pop(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    controller.duration = NetzMotion.reduced(context)
        ? BrandOpening.reducedDuration
        : BrandOpening.duration;
    controller.forward().then((_) => finish());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext viewContext) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: BrandOpening.background),
      child: AnimatedBuilder(
        animation: controller,
        builder: (viewContext, _) => BrandOpening(
          progress: controller.value,
          reducedMotion: NetzMotion.reduced(context),
          onSkip: finish,
        ),
      ),
    ),
  );
}
