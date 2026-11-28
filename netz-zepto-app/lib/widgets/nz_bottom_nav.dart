import 'package:flutter/material.dart';
import '../theme/nz_theme.dart';

class NZBottomNav extends StatelessWidget {
  const NZBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: NZ.bg,
        border: Border(top: BorderSide(color: NZ.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              _tab(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
              _tab(1, Icons.location_on_rounded, Icons.location_on_outlined, 'Venues'),
              _tab(2, Icons.group_rounded, Icons.group_outlined, 'Games'),
              _tab(3, Icons.school_rounded, Icons.school_outlined, 'Academy'),
              _tab(4, Icons.person_rounded, Icons.person_outlined, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(
      int i, IconData activeIcon, IconData inactiveIcon, String label) {
    final selected = currentIndex == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(i),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? activeIcon : inactiveIcon,
              color: selected ? NZ.blue : NZ.sub,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? NZ.blue : NZ.sub,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
