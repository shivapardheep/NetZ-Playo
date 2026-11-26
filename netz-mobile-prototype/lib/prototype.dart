import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'avatars.dart';
import 'brand_opening.dart';

import 'package:flutter/material.dart';

import 'design.dart';
part 'discovery.dart';
part 'journeys.dart';
part 'games.dart';
part 'store.dart';
part 'profile_photo.dart';

void main() => runApp(const NetzPrototype());

class NetzPrototype extends StatelessWidget {
  const NetzPrototype({super.key, this.skipIntro = false});
  final bool skipIntro;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Net Z · Mobile design prototype',
    debugShowCheckedModeBanner: false,
    theme: Z.theme,
    home: Prototype(skipIntro: skipIntro),
  );
}

class Prototype extends StatefulWidget {
  const Prototype({super.key, this.skipIntro = false, this.photoPicker});
  final Future<Uint8List?> Function(ImageSource)? photoPicker;
  final bool skipIntro;
  @override
  State<Prototype> createState() => _PrototypeState();
}

class _PrototypeState extends State<Prototype>
    with SingleTickerProviderStateMixin {
  late final AnimationController intro;
  final List<String> history = [];
  String route = 'splash', profile = 'Net Z · Personal';
  List<String> grants = [];
  int? avatarId, draftAvatarId;
  Uint8List? profilePhoto, draftPhoto;
  double photoZoom = 1, draftPhotoZoom = 1;
  bool photoBusy = false, photoOnboarding = false;
  String? photoError;
  bool reducedMotion = false,
      favourite = false,
      rental = false,
      booked = false,
      leaveRequested = false,
      checkoutAccepted = false;
  String query = '',
      category = 'All',
      day = '24',
      court = 'Court 1',
      selectedVenue = 'Smash Arena',
      selectedProduct = 'Aero Control racket',
      delivery = 'Branch collection';
  int productPrice = 2499, scoreA = 18, scoreB = 16;
  final Map<String, int> bag = {};
  final Set<String> savedProducts = {};
  String storeBrand = 'All';
  final Map<String, int> bagPrices = {};
  Map<String, Object>? lastBooking;
  String selectedGameId = 'g1',
      gameArea = 'HSR Layout',
      gameSkill = 'All levels',
      gameView = 'Nearby';
  double gameRadius = 5;
  final Set<String> acceptedGames = {}, requestedGames = {};
  final List<HostedGame> hostedGames = [];
  List<HostedGame> get allGames => [...sampleGames, ...hostedGames];
  HostedGame get selectedGame =>
      allGames.firstWhere((g) => g.id == selectedGameId);
  bool get joined => acceptedGames.contains(selectedGameId);
  set joined(bool value) {
    value
        ? acceptedGames.add(selectedGameId)
        : acceptedGames.remove(selectedGameId);
  }

  int seatsLeft(HostedGame game) =>
      (game.capacity - game.players - (acceptedGames.contains(game.id) ? 1 : 0))
          .clamp(0, game.capacity);
  List<HostedGame> get nearbyGames =>
      allGames
          .where(
            (g) =>
                g.distanceFrom(gameArea) <= gameRadius &&
                (gameSkill == 'All levels' || g.skill == gameSkill),
          )
          .toList()
        ..sort(
          (a, b) =>
              a.distanceFrom(gameArea).compareTo(b.distanceFrom(gameArea)),
        );
  void openGame(HostedGame game) {
    update(() {
      selectedGameId = game.id;
      messageInput.clear();
    });
    go('game');
  }

  void requestGame() {
    if (!joined && seatsLeft(selectedGame) > 0) {
      update(() => requestedGames.add(selectedGameId));
    }
  }

  void acceptDemoRequest() {
    if (requestedGames.contains(selectedGameId) &&
        seatsLeft(selectedGame) > 0) {
      update(() {
        requestedGames.remove(selectedGameId);
        joined = true;
      });
    }
  }

  int get cart => bag.values.fold(0, (sum, qty) => sum + qty);
  int get cartTotal => bag.entries.fold(
    0,
    (sum, item) => sum + item.value * bagPrices[item.key]!,
  );
  int get rate => selectedVenue == 'Net Z Sports Hub'
      ? 500
      : selectedVenue == 'PlayPoint Badminton'
      ? 350
      : 400;
  final Set<String> slots = {}, present = {};
  final List<String> scoreHistory = [];
  final Map<String, List<String>> gameMessages = {};
  List<String> get messages => gameMessages.putIfAbsent(
    selectedGameId,
    () => ['Welcome! We’re playing friendly doubles. See you on court.'],
  );
  final TextEditingController messageInput = TextEditingController(),
      gameTitle = TextEditingController(text: 'Evening doubles'),
      feedbackInput = TextEditingController();
  String? savedFeedback;
  Timer? splashTimer;
  bool get motionOff =>
      reducedMotion || MediaQuery.disableAnimationsOf(context);
  int get total => slots.length * rate + (rental ? 80 : 0);
  void confirmDemoBooking() => update(() {
    booked = true;
    lastBooking = {
      'venue': selectedVenue,
      'court': court,
      'day': day,
      'slots': slots.join(' · '),
      'rental': rental,
      'total': total,
    };
  });
  List<String> get contexts => ['Net Z · Personal', ...grants];
  bool get academicAccess =>
      profile.startsWith('Student') || profile.startsWith('Parent');
  bool get teachingAccess =>
      profile.startsWith('Coach') || profile.startsWith('Teacher');
  bool get umpireAccess => profile.startsWith('Umpire');
  @override
  void initState() {
    super.initState();
    route = widget.skipIntro ? 'home' : 'splash';
    intro = AnimationController(vsync: this, duration: BrandOpening.duration)
      ..forward();
    if (!widget.skipIntro) {
      splashTimer = Timer(BrandOpening.duration, () {
        if (mounted && route == 'splash') setState(() => route = 'welcome');
      });
    }
  }

  @override
  void dispose() {
    splashTimer?.cancel();
    intro.dispose();
    messageInput.dispose();
    gameTitle.dispose();
    feedbackInput.dispose();
    super.dispose();
  }

  void update(VoidCallback callback) => setState(callback);
  void go(String next, {bool root = false}) {
    FocusScope.of(context).unfocus();
    setState(() {
      if ((next == 'venues' || next == 'store') && next != route) {
        query = '';
        category = 'All';
        storeBrand = 'All';
      }
      if (root) {
        history.clear();
      } else {
        history.add(route);
      }
      route = next;
    });
  }

  void back() =>
      setState(() => route = history.isEmpty ? 'home' : history.removeLast());
  void notice(String text) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );
  void changeContext(String value) {
    if (!contexts.contains(value)) return;
    setState(() {
      profile = value;
      history.clear();
      savedFeedback = null;
      feedbackInput.clear();
      route = teachingAccess
          ? 'coach-work'
          : umpireAccess
          ? 'assignments'
          : academicAccess
          ? 'academy-private'
          : 'home';
    });
  }

  Future<void> switcher() async {
    if (grants.isEmpty) {
      go('profile');
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Z.background,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your spaces',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Z.small,
              const Text(
                'One account. Only the access you have been given.',
                style: TextStyle(color: Z.muted),
              ),
              Z.gap,
              for (final value in contexts)
                InfoRow(
                  value,
                  value.startsWith('Net Z')
                      ? 'Bookings, games and the community'
                      : 'Net Z Rajajinagar · sample access',
                  icon: value.startsWith('Net Z')
                      ? Icons.person_outline
                      : Icons.school_outlined,
                  onTap: () {
                    Navigator.pop(sheet);
                    changeContext(value);
                  },
                ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheet);
                  go('profile');
                },
                icon: const NetzIcon(Icons.settings_outlined),
                label: const Text('Account & prototype settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void sampleAccess(String fixture) {
    setState(() {
      grants = switch (fixture) {
        'Student' => ['Student · Alex'],
        'Parent' => ['Parent · Aarav', 'Parent · Meera'],
        'Coach' => ['Coach · Rajajinagar'],
        'Teacher' => ['Teacher · Rajajinagar'],
        'Umpire' => ['Umpire · Net Z Open'],
        _ => [],
      };
      profile = 'Net Z · Personal';
      history.clear();
      route = 'profile';
      savedFeedback = null;
      present.clear();
    });
    notice('Sample scenario loaded. This does not grant real access.');
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (route) {
      'splash' => splash(),
      'welcome' => welcome(),
      'home' => home(),
      'venues' => venues(),
      'venue' => venue(),
      'slots' => slotPage(),
      'rentals' => rentals(),
      'checkout' => checkout(),
      'confirmed' => confirmed(),
      'academy' => academy(),
      'academy-detail' => academyDetail(),
      'coach-profile' => coachProfile(),
      'academy-private' => academicAccess ? academyPrivate() : denied(),
      'calendar' => calendar(),
      'feedback' => academicAccess ? feedback() : denied(),
      'fees' => academicAccess ? fees() : denied(),
      'coach-work' => teachingAccess ? coachWork() : denied(),
      'attendance' => teachingAccess ? attendance() : denied(),
      'write-feedback' => teachingAccess ? writeFeedback() : denied(),
      'store' => storePage(),
      'product' => product(),
      'cart' => cartPage(),
      'order' => order(),
      'games' => games(),
      'host' => host(),
      'game' => game(),
      'chat' => joined ? chat() : denied(),
      'tournaments' => tournaments(),
      'tournament' => tournament(),
      'rankings' => rankings(),
      'player' => player(),
      'assignments' => umpireAccess ? assignments() : denied(),
      'score' => umpireAccess ? scoring() : denied(),
      'profile' => profilePage(),
      'profile-photo' => profilePhotoPage(),
      'settings' => settings(),
      'nutrition' => nutrition(),
      'membership' => membership(),
      'notifications' => notifications(),
      'terms' => terms(),
      'credentials' => academicAccess ? credentials() : denied(),
      _ => home(),
    };
    final immersive =
        route == 'splash' || route == 'welcome' || route == 'profile-photo';
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: motionOff),
      child: PopScope(
        canPop: route == 'home' || route == 'welcome',
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) back();
        },
        child: Scaffold(
          backgroundColor: const Color(0xffeef0f9),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Material(
                color: Z.background,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: route == 'splash'
                        ? BrandOpening.background
                        : null,
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        if (!immersive) header(),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: motionOff
                                ? Duration.zero
                                : const Duration(milliseconds: 260),
                            switchInCurve: Curves.easeOutCubic,
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(.025, .01),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: KeyedSubtree(
                              key: ValueKey(route),
                              child: page,
                            ),
                          ),
                        ),
                        if (!immersive)
                          WaveNav(
                            selected: navIndex,
                            onSelect: (i) => go(
                              [
                                'home',
                                'venues',
                                'games',
                                'tournaments',
                                'academy',
                              ][i],
                              root: true,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  int get navIndex => switch (route) {
    'home' => 0,
    'venues' ||
    'venue' ||
    'slots' ||
    'rentals' ||
    'checkout' ||
    'confirmed' => 1,
    'games' || 'game' || 'host' || 'chat' => 2,
    'tournaments' ||
    'tournament' ||
    'rankings' ||
    'player' ||
    'assignments' ||
    'score' => 3,
    'academy' || 'academy-detail' || 'academy-private' || 'coach-work' => 4,
    _ => -1,
  };
  Widget header() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
    child: Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => go('home', root: true),
            child: const Brand(),
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => go('notifications'),
          icon: const Badge(
            smallSize: 7,
            child: NetzIcon(Icons.notifications_none_rounded, color: Z.ink),
          ),
        ),
        IconButton(
          tooltip: grants.isEmpty ? 'Profile' : 'Switch profile',
          onPressed: switcher,
          icon: personalAvatar(32),
        ),
      ],
    ),
  );
  Widget body(List<Widget> children) => SingleChildScrollView(
    key: PageStorageKey(route),
    padding: const EdgeInsets.fromLTRB(
      MobileSize.gutter,
      4,
      MobileSize.gutter,
      16,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
  Widget pageTitle(String title, String subtitle, {bool backButton = true}) =>
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (backButton)
              IconButton(
                onPressed: back,
                tooltip: 'Back',
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                icon: const NetzIcon(Icons.arrow_back_rounded),
              ),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(color: Z.muted, height: 1.45),
            ),
          ],
        ),
      );
  Widget previewNote([String text = 'Design preview · sample data']) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(text, style: const TextStyle(fontSize: 11, color: Z.muted)),
  );
  Widget splash() => AnimatedBuilder(
    animation: intro,
    builder: (context, _) => BrandOpening(
      progress: intro.value,
      reducedMotion: motionOff,
      onSkip: () => go('welcome', root: true),
    ),
  );
  Widget welcome() => body([
    const SizedBox(height: 24),
    const Brand(large: true),
    const SizedBox(height: 22),
    ArtBanner(
      title: 'Play Better.',
      accent: 'Train Smarter.',
      subtitle:
          'Courts, coaching and competition.\nYour badminton world, together.',
      asset: 'assets/hero.png',
      height: 260,
      label: 'Explore Net Z',
      action: () => go('home', root: true),
      eyebrow: 'BADMINTON. REIMAGINED.',
    ),
    const SizedBox(height: 18),
    Panel(
      padding: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to Net Z',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Z.small,
          const Text(
            'A little more play. A lot more possibility.',
            style: TextStyle(color: Z.muted),
          ),
          Z.gap,
          const TextField(
            enabled: false,
            decoration: InputDecoration(
              prefixIcon: NetzIcon(Icons.phone_iphone_rounded),
              hintText: '+91  ·  Mobile number',
            ),
          ),
          Z.gap,
          ActionButton(
            'Explore the prototype',
            onTap: () => editProfilePhoto(onboarding: true),
          ),
          Z.gap,
          const Center(
            child: Text(
              'SIGN-IN PREVIEW',
              style: TextStyle(fontSize: 10, letterSpacing: 2, color: Z.muted),
            ),
          ),
          Z.small,
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => notice(
                    'Google sign-in is a visual concept; no account is connected.',
                  ),
                  icon: const NetzIcon(Icons.g_mobiledata, size: 30),
                  label: const Text('Google'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => notice(
                    'Apple sign-in is a visual concept; no account is connected.',
                  ),
                  icon: const NetzIcon(Icons.apple, size: 25),
                  label: const Text('Apple'),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => go('terms'),
            child: const Text('Terms of Service & Privacy Policy'),
          ),
          const Text(
            'No live sign-in or payment. Optional profile photos stay in this session.',
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
        ],
      ),
    ),
  ]);
  Widget denied() => body([
    pageTitle(
      'This space is private',
      'Switch to an authorised academy or assigned staff profile to continue.',
    ),
    const FeatureIcon(Icons.lock_outline, size: 80),
    Z.gap,
    ActionButton('Back to Net Z', onTap: () => go('home', root: true)),
  ]);
  Widget profilePage() => body([
    pageTitle(
      'Your Net Z',
      'Play your way. Keep your details private.',
      backButton: false,
    ),
    Panel(
      child: Row(
        children: [
          personalAvatar(64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alex · Sample player',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Z.small,
                Text(profile, style: const TextStyle(color: Z.muted)),
              ],
            ),
          ),
        ],
      ),
    ),
    Z.gap,
    InfoRow(
      'Edit profile photo',
      'Choose an avatar or add your own photo',
      icon: Icons.add_a_photo_outlined,
      onTap: () => editProfilePhoto(),
    ),
    if (grants.isNotEmpty)
      InfoRow(
        'Switch profile',
        '${grants.length} authorised sample spaces',
        icon: Icons.swap_horiz_rounded,
        onTap: switcher,
      ),
    InfoRow(
      'My bookings & calendar',
      booked
          ? 'Your sample booking is ready'
          : 'Everything coming up, in one place',
      icon: Icons.calendar_month_outlined,
      onTap: () => go('calendar'),
    ),
    InfoRow(
      'Games & community',
      'Host, join and chat without sharing contacts',
      icon: Icons.groups_outlined,
      onTap: () => go('games'),
    ),
    InfoRow(
      'Player statistics',
      'Verified sport records, separate from training',
      icon: Icons.bar_chart_rounded,
      onTap: () => go('player'),
    ),
    InfoRow(
      'Privacy & terms',
      'Control what others can see',
      icon: Icons.shield_outlined,
      onTap: () => go('terms'),
    ),
    InfoRow(
      'Prototype settings',
      'Sample access scenarios & reduced motion',
      icon: Icons.tune_rounded,
      onTap: () => go('settings'),
    ),
    previewNote(
      'All administrative workspaces belong to the separate web portal.',
    ),
  ]);
  Widget settings() => body([
    pageTitle(
      'Prototype settings',
      'Design-review controls only. These are not account permissions.',
    ),
    Panel(
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Reduce motion'),
        subtitle: const Text('Also respects your device setting'),
        value: reducedMotion,
        onChanged: (v) => update(() => reducedMotion = v),
      ),
    ),
    const SectionTitle('Sample access scenarios'),
    const Text(
      'Load one fictional server-granted access scenario. The real app will never let a user grant themselves a role.',
      style: TextStyle(color: Z.muted),
    ),
    Z.gap,
    for (final value in [
      'Normal player',
      'Student',
      'Parent',
      'Coach',
      'Teacher',
      'Umpire',
    ])
      InfoRow(
        value,
        value == 'Normal player'
            ? 'No academic or staff access'
            : 'Preview $value experience',
        icon: Icons.person_outline,
        onTap: () => sampleAccess(value),
      ),
    ActionButton(
      'Replay welcome & logo',
      secondary: true,
      onTap: () {
        intro.forward(from: 0);
        go('splash');
        splashTimer?.cancel();
        splashTimer = Timer(const Duration(milliseconds: 2300), () {
          if (mounted) go('welcome', root: true);
        });
      },
    ),
  ]);
  Widget notifications() => body([
    pageTitle('Notifications', 'The updates that matter.'),
    InfoRow(
      'Your next session',
      'Tomorrow · 6:00 PM · Rajajinagar',
      icon: Icons.calendar_month,
      onTap: () => go('calendar'),
    ),
    InfoRow(
      'A new game nearby',
      'Friendly doubles · 1 place available',
      icon: Icons.groups,
      onTap: () => go('games'),
    ),
    previewNote(),
  ]);
  Widget terms() => body([
    pageTitle(
      'Privacy, by design',
      'Your game can be public. Your contact details stay private.',
    ),
    const InfoRow(
      'Public player profile',
      'Display name and approved sporting statistics. No phone number, email or date of birth.',
      icon: Icons.shield_outlined,
    ),
    const InfoRow(
      'Academy records',
      'Visible only to you, verified guardians and assigned staff with the right access.',
      icon: Icons.school_outlined,
    ),
    const InfoRow(
      'Calendar birthdays',
      'Staff only, with consent. No birth year or age.',
      icon: Icons.cake_outlined,
    ),
    const InfoRow(
      'Before you pay',
      'Show the venue cancellation policy and total price before agreement. Store versioned acceptance in production.',
      icon: Icons.receipt_long_outlined,
    ),
    const Text(
      'This is a design summary, not the final legal agreement. Production Terms of Service, privacy notice and service-specific policies require completion and review.',
    ),
    Z.gap,
    ActionButton('Back', onTap: back),
  ]);
}
