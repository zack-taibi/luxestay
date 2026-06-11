import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

/// CategoryChip — Filter chip for hotel categories
class CategoryChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMd,
          vertical: AppTheme.spaceSm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.surfaceHighest,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: isSelected
              ? null
              : Border.all(color: AppTheme.outlineVariant, width: 1),
          boxShadow: isSelected ? AppTheme.elevatedShadow : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: AppTheme.spaceXs),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.onSurfaceVariant,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// StarFilterChip — Star rating filter chip
class StarFilterChip extends StatelessWidget {
  final int stars;
  final bool isSelected;
  final VoidCallback onTap;

  const StarFilterChip({
    super.key,
    required this.stars,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.surfaceHighest,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star,
              color: isSelected ? Colors.white : AppTheme.gold,
              size: 14,
            ),
            const SizedBox(width: 3),
            Text(
              '$stars',
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.onSurface,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

