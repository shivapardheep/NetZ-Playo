import 'package:flutter/material.dart';
import '../theme/nz_theme.dart';

class CategoryChips extends StatefulWidget {
  const CategoryChips({super.key, this.categories});

  final List<String>? categories;

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  int _selected = 0;

  static const _defaults = [
    'All',
    'Courts',
    'Coaching',
    'Games',
    'Tournaments',
  ];

  @override
  Widget build(BuildContext context) {
    final cats = widget.categories ?? _defaults;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: NZ.base),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: NZ.sm),
        itemBuilder: (_, i) => _Chip(
          label: cats[i],
          selected: _selected == i,
          onTap: () => setState(() => _selected = i),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? NZ.blue : NZ.surface,
          borderRadius: NZ.chip,
          border: Border.all(
            color: selected ? NZ.blue : NZ.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : NZ.sub,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
