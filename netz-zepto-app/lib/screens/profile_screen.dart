import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/nz_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.auth});
  final AuthService? auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NZ.surface,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          const SliverToBoxAdapter(child: _IdentityCard()),
          const SliverToBoxAdapter(child: SizedBox(height: NZ.base)),
          const SliverToBoxAdapter(child: _StatsRow()),
          const SliverToBoxAdapter(child: SizedBox(height: NZ.base)),
          const SliverToBoxAdapter(child: _MenuSection()),
          if (auth != null) ...[
            const SliverToBoxAdapter(child: SizedBox(height: NZ.base)),
            SliverToBoxAdapter(child: _SignOutButton(auth: auth!)),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: NZ.x2l)),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return const SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: NZ.surface,
      surfaceTintColor: Colors.transparent,
      title: Text(
        'Profile',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: NZ.text,
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NZ.base),
      child: Container(
        padding: const EdgeInsets.all(NZ.base),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [NZ.blue, Color(0xFF6C3CE1)],
          ),
          borderRadius: NZ.card,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: const Text(
                'A',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: NZ.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Arjun Sharma',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'NETZ5021',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: NZ.chip,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded,
                            size: 13, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Net Z member',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NZ.base),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: NZ.base),
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
        ),
        child: Row(
          children: [
            _Stat(value: '12', label: 'Bookings'),
            _Divider(),
            _Stat(value: '7', label: 'Games'),
            _Divider(),
            _Stat(value: 'Intermediate', label: 'Level'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: NZ.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: NZ.sub),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: NZ.border);
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection();

  static const _items = [
    _MenuItem(
      icon: Icons.calendar_today_rounded,
      label: 'My bookings',
      sub: 'View upcoming and past court bookings',
    ),
    _MenuItem(
      icon: Icons.school_rounded,
      label: 'My academy',
      sub: 'Batches, attendance, fees and progress',
    ),
    _MenuItem(
      icon: Icons.group_rounded,
      label: 'My games',
      sub: 'Hosted and joined community games',
    ),
    _MenuItem(
      icon: Icons.emoji_events_rounded,
      label: 'Tournaments',
      sub: 'Rankings and match history',
    ),
    _MenuItem(
      icon: Icons.notifications_rounded,
      label: 'Notifications',
      sub: 'Alerts, reminders and updates',
    ),
    _MenuItem(
      icon: Icons.settings_rounded,
      label: 'Settings',
      sub: 'Account, privacy and preferences',
    ),
    _MenuItem(
      icon: Icons.help_rounded,
      label: 'Help & support',
      sub: 'FAQs, chat and contact us',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NZ.base),
      child: Container(
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
        ),
        child: Column(
          children: _items.asMap().entries.map((e) {
            final i = e.key;
            final item = e.value;
            return Column(
              children: [
                _MenuTile(item: item),
                if (i < _items.length - 1)
                  const Divider(
                    height: 1,
                    indent: NZ.base + 44,
                    color: NZ.divider,
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.sub,
  });

  final IconData icon;
  final String label;
  final String sub;
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.auth});
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NZ.base),
      child: GestureDetector(
        onTap: () => auth.logout(),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: NZ.base, vertical: NZ.md),
          decoration: BoxDecoration(
            color: NZ.bg,
            borderRadius: NZ.card,
            border: Border.all(color: const Color(0xFFFCA5A5)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout_rounded,
                    color: NZ.danger, size: 18),
              ),
              const SizedBox(width: NZ.md),
              const Expanded(
                child: Text(
                  'Sign out',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: NZ.danger,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: NZ.base, vertical: NZ.md),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: NZ.blueTint,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: NZ.blue, size: 18),
            ),
            const SizedBox(width: NZ.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: NZ.text,
                    ),
                  ),
                  Text(
                    item.sub,
                    style: const TextStyle(fontSize: 12, color: NZ.sub),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: NZ.sub),
          ],
        ),
      ),
    );
  }
}
