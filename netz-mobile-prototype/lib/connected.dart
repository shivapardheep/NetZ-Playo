import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'api.dart';
import 'avatars.dart';
import 'brand_opening.dart';
import 'design.dart';
part 'connected_discovery.dart';
part 'connected_booking.dart';
part 'connected_account.dart';
part 'connected_community.dart';
part 'connected_academy.dart';
part 'connected_academy_switch.dart';
part 'connected_academy_student.dart';
part 'connected_academy_documents.dart';
part 'connected_competition.dart';
part 'connected_home_art.dart';
part 'connected_games_art.dart';
part 'connected_match_art.dart';
part 'connected_venue_art.dart';

String rupees(dynamic value) =>
    '₹${((value as num) / 100).toStringAsFixed(value % 100 == 0 ? 0 : 2)}';
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String tomorrow() => dateKey(DateTime.now().add(const Duration(days: 1)));
String timeLabel(int hour) =>
    '${hour > 12 ? hour - 12 : hour}:00 ${hour >= 12 ? 'PM' : 'AM'}';
void push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
void message(BuildContext context, String text) => ScaffoldMessenger.of(context)
    .showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
Future<bool> signedIn(BuildContext context, NetzApi api) async {
  if (api.user != null) return true;
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => AuthPage(api: api)));
  return api.user != null;
}

mixin SafeOperation<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? error;
  Future<void> perform(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget operationError() => error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Semantics(
            liveRegion: true,
            child: Panel(
              color: const Color(0xfffff1f3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NetzIcon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: Color(0xffa51d43),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      error!,
                      style: const TextStyle(
                        color: Color(0xffa51d43),
                        fontSize: MobileSize.caption,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
}

class NetzApp extends StatefulWidget {
  const NetzApp({super.key, this.api, this.skipIntro = false});
  final NetzApi? api;
  final bool skipIntro;
  @override
  State<NetzApp> createState() => _NetzAppState();
}

class _NetzAppState extends State<NetzApp> {
  late final NetzApi api = widget.api ?? NetzApi();
  @override
  void initState() {
    super.initState();
    if (widget.api == null) api.initialize();
  }

  @override
  void dispose() {
    if (widget.api == null) api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext viewContext) => MaterialApp(
    title: 'Net Z · Play. Connect. Grow.',
    debugShowCheckedModeBanner: false,
    theme: Z.theme,
    home: AppShell(api: api, skipIntro: widget.skipIntro),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.api, this.skipIntro = false});
  final NetzApi api;
  final bool skipIntro;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController intro = AnimationController(
    vsync: this,
    duration: BrandOpening.duration,
  );
  late bool opening = !widget.skipIntro;
  bool introStarted = false;
  int selected = 0;
  NetzApi get api => widget.api;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final hash = Uri.base.fragment;
      if (hash == 'venues') setState(() => selected = 1);
      if (hash == 'games') setState(() => selected = 2);
      if (hash == 'academy') setState(() => selected = 4);
      if (hash.startsWith('umpire=')) {
        push(
          context,
          CompetitionUmpirePage(api: api, initial: hash.substring(7)),
        );
      }
      if (['register', 'profile'].contains(hash)) {
        push(
          context,
          hash == 'register'
              ? AuthPage(api: api, register: true)
              : ProfilePage(api: api),
        );
      }
    });
  }

  void finishIntro() {
    if (!mounted || !opening) return;
    intro.stop();
    setState(() => opening = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (opening && !introStarted) {
      introStarted = true;
      intro.duration = NetzMotion.reduced(context)
          ? BrandOpening.reducedDuration
          : BrandOpening.duration;
      intro.forward().then((_) => finishIntro());
    }
  }

  @override
  void dispose() {
    intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext viewContext) => ListenableBuilder(
    listenable: api,
    builder: (viewContext, _) {
      if (opening) {
        return Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(gradient: BrandOpening.background),
            child: AnimatedBuilder(
              animation: intro,
              builder: (viewContext, _) => BrandOpening(
                progress: intro.value,
                reducedMotion: NetzMotion.reduced(context),
                onSkip: finishIntro,
              ),
            ),
          ),
        );
      }
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
                    child: Row(
                      children: [
                        const Brand(),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Notifications',
                          onPressed: () => push(
                            context,
                            ActivityPage(api: api, initial: 'Notifications'),
                          ),
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const NetzIcon(
                                Icons.notifications_none_rounded,
                              ),
                              if (api.list(api.account, 'notifications').isNotEmpty)
                                Positioned(
                                  right: -1,
                                  top: -1,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Z.blue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Your profile',
                          onPressed: () => push(context, ProfilePage(api: api)),
                          icon: UserAvatar(user: api.user, size: 36),
                        ),
                      ],
                    ),
                  ),
                  if (api.connectionError != null)
                    MaterialBanner(
                      content: Text(
                        api.connectionError!,
                        style: const TextStyle(fontSize: 12),
                      ),
                      actions: [
                        TextButton(
                          onPressed: api.refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: !api.ready
                        ? const Center(child: CircularProgressIndicator())
                        : AnimatedSwitcher(
                            duration: NetzMotion.reduced(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            child: KeyedSubtree(
                              key: ValueKey(selected),
                              child: [
                                home(),
                                VenuesView(api: api),
                                GamesView(api: api),
                                TournamentView(api: api),
                                AcademyView(api: api),
                              ][selected],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: WaveNav(
                selected: selected,
                onSelect: (i) => setState(() => selected = i),
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget home() => PageBody(
    children: [
      const ClubHeading(
        eyebrow: 'Bengaluru · Badminton',
        title: 'Courts, games, and coaching',
      ),
      InkWell(
        onTap: () => setState(() => selected = 1),
        borderRadius: BorderRadius.circular(12),
        child: const InputDecorator(
          decoration: InputDecoration(prefixIcon: Icon(Icons.search_rounded)),
          child: Text(
            'Search courts, areas, coaching',
            style: TextStyle(fontSize: 13, color: Z.muted),
          ),
        ),
      ),
      Z.gap,
      HomePlayHero(onTap: () => setState(() => selected = 1)),
      Z.gap,
      LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ServiceTile(
                  title: 'Book a\nCourt',
                  subtitle: 'Indoor court slots\nand shared inventory',
                  asset: 'assets/home-court-3d.png',
                  icon: Icons.grid_4x4_rounded,
                  tall: true,
                  height: MobileSize.homePromoHeight * scale,
                  onTap: () => setState(() => selected = 1),
                ),
              ),
              const SizedBox(width: MobileSize.gap),
              Expanded(
                child: Column(
                  children: [
                    ServiceTile(
                      title: 'Coaching',
                      subtitle: 'Batches and\nbranch coaches',
                      asset: 'assets/home-coaching-3d.png',
                      icon: Icons.sports_rounded,
                      height: (MobileSize.homePromoHeight * scale - 12) / 2,
                      onTap: () => setState(() => selected = 4),
                    ),
                    Z.gap,
                    ServiceTile(
                      title: 'Membership',
                      subtitle: 'Monthly or\nsession packages',
                      asset: 'assets/home-member-3d.png',
                      icon: Icons.workspace_premium_rounded,
                      height: (MobileSize.homePromoHeight * scale - 12) / 2,
                      onTap: () => setState(() => selected = 4),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      Z.gap,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          shortcut(
            'Training',
            Icons.school_rounded,
            () => setState(() => selected = 4),
          ),
          shortcut(
            'Calendar',
            Icons.calendar_month_rounded,
            () => push(context, ActivityPage(api: api)),
          ),
          shortcut(
            'Live',
            Icons.sensors_rounded,
            () => setState(() => selected = 3),
          ),
          shortcut(
            'Store',
            Icons.storefront_rounded,
            () => push(context, StorePage(api: api)),
          ),
        ],
      ),
      SectionTitle(
        'Venues near you',
        action: () => setState(() => selected = 1),
      ),
      for (final venue in api.venues.take(2)) VenueCard(api: api, venue: venue),
      SectionTitle(
        'Play together',
        label: 'See games',
        action: () => setState(() => selected = 2),
      ),
      if (api.games.isEmpty)
        HomeInvitationCard(
          asset: 'assets/games-community-3d.png',
          color: Colors.white,
          title: 'Start a local doubles game',
          copy: 'Host a friendly game, review requests, and meet on court.',
          action: 'Host a game',
          onTap: () => push(context, HostPage(api: api)),
        )
      else
        GameCard(api: api, game: api.games.first),
      SectionTitle(
        'Your game plan',
        label: 'View all',
        action: () => push(context, ActivityPage(api: api)),
      ),
      HomeInvitationCard(
        asset: 'assets/home-planner-3d.png',
        color: Colors.white,
        title: api.user == null
            ? 'One Net Z account'
            : '${api.user!['name']} · Activity',
        copy: 'Bookings, training, games, and gear connected in one place.',
        action: api.user == null ? 'Create your account' : 'Open your activity',
        onTap: () => push(
          context,
          api.user == null
              ? AuthPage(api: api, register: true)
              : ActivityPage(api: api),
        ),
      ),
      const PreviewLabel(),
    ],
  );
  Widget shortcut(String title, IconData icon, VoidCallback action) => Expanded(
    child: InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            FeatureIcon(icon),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(
      MobileSize.gutter,
      4,
      MobileSize.gutter,
      28,
    ),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    children: [
      for (var i = 0; i < children.length; i++)
        MotionReveal(index: i, child: children[i]),
    ],
  );
}

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });
  final String title;
  final Widget child;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: AppBar(
            toolbarHeight: 64,
            title: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            backgroundColor: Z.background,
            actions: actions,
          ),
        ),
      ),
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: child,
        ),
      ),
    ),
  );
}

class PreviewLabel extends StatelessWidget {
  const PreviewLabel({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 22),
    child: Text(
      'Local preview · synthetic venues, prices and events.\nNo payments collected.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 10, color: Z.muted),
    ),
  );
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.size = 64});
  final Json? user;
  final double size;
  @override
  Widget build(BuildContext context) {
    final photo = user?['photo'] as String?;
    if (photo != null) {
      return ClipOval(
        child: Image.memory(
          base64Decode(photo.split(',').last),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stack) => CharacterAvatar(0, size: size),
        ),
      );
    }
    if (user?['avatar'] != null) {
      return CharacterAvatar(user!['avatar'] as int, size: size);
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Z.lavender,
      child: NetzIcon(
        Icons.person_outline_rounded,
        color: Z.blue,
        size: size / 2,
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  const EmptyCard({
    super.key,
    required this.title,
    required this.copy,
    this.action,
    this.onTap,
    this.icon = Icons.sports_tennis_rounded,
  });
  final String title, copy;
  final String? action;
  final VoidCallback? onTap;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Panel(
    color: Colors.white,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FeatureIcon(icon, color: Z.blue),
        Z.gap,
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        Z.small,
        Text(copy, style: const TextStyle(color: Z.muted, fontSize: 12)),
        if (action != null) ...[Z.gap, ActionButton(action!, onTap: onTap)],
      ],
    ),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.api, this.register = false});
  final NetzApi api;
  final bool register;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  late bool register = widget.register;
  bool accepted = false, adult = false, busy = false, obscure = true;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.api.signIn({
        'name': name.text,
        'email': email.text,
        'password': password.text,
        'accepted': accepted,
        'adult': adult,
      }, register: register);
      if (!mounted) return;
      if (register) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProfileEditor(api: widget.api),
          ),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext viewContext) => AppPage(
    title: register ? 'Join Net Z' : 'Sign in',
    child: PageBody(
      children: [
        const Brand(large: true),
        Z.gap,
        RallyHeader(
          eyebrow: register ? 'New account' : 'Account access',
          title: register ? 'Create your Net Z account' : 'Sign in to Net Z',
          copy: 'One account for courts, training, games, and gear.',
          dark: false,
        ),
        const SizedBox(height: 24),
        Form(
          key: form,
          child: Column(
            children: [
              if (register) ...[
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Your name'),
                  validator: (v) =>
                      (v?.trim().length ?? 0) < 2 ? 'Enter your name.' : null,
                ),
                Z.gap,
              ],
              TextFormField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Email address'),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username],
                validator: (v) =>
                    v != null &&
                        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)
                    ? null
                    : 'Enter a valid email.',
              ),
              Z.gap,
              TextFormField(
                controller: password,
                obscureText: obscure,
                autofillHints: [
                  register ? AutofillHints.newPassword : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  labelText: 'Password',
                  helperText: 'At least 10 characters',
                  suffixIcon: IconButton(
                    tooltip: 'Show or hide password',
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: NetzIcon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (v) => (v?.length ?? 0) < 10
                    ? 'Use at least 10 characters.'
                    : null,
                onFieldSubmitted: (_) => busy ? null : submit(),
              ),
            ],
          ),
        ),
        if (register) ...[
          Z.gap,
          CheckboxListTile(
            value: adult,
            onChanged: busy ? null : (v) => setState(() => adult = v!),
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'I am 18 or older.',
              style: TextStyle(fontSize: 12),
            ),
            subtitle: const Text(
              'Guardian-managed junior onboarding is not available yet.',
              style: TextStyle(fontSize: 10),
            ),
          ),
          CheckboxListTile(
            value: accepted,
            onChanged: busy ? null : (v) => setState(() => accepted = v!),
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'I accept the local preview terms.',
              style: TextStyle(fontSize: 12),
            ),
            subtitle: const Text(
              'Test information only. Stored on this computer. No real purchases, court access or payments.',
              style: TextStyle(fontSize: 10),
            ),
          ),
        ],
        if (error != null) ...[
          Z.gap,
          Text(error!, style: const TextStyle(color: Colors.red)),
        ],
        const SizedBox(height: 20),
        ActionButton(
          busy
              ? 'Connecting…'
              : register
              ? 'Create account'
              : 'Sign in',
          onTap: busy || (register && (!accepted || !adult)) ? null : submit,
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => setState(() {
                  register = !register;
                  error = null;
                }),
          child: Text(
            register
                ? 'Already a player? Sign in'
                : 'New here? Create an account',
          ),
        ),
        if (!register)
          const Text(
            'Password recovery is not configured for this local edition.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
        const PreviewLabel(),
      ],
    ),
  );
}
