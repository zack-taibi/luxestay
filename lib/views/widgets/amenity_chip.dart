import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

/// AmenityChip — Display chip for hotel amenities
class AmenityChip extends StatelessWidget {
  final String label;
  final bool isHighlighted;

  const AmenityChip({
    super.key,
    required this.label,
    this.isHighlighted = false,
  });

  static IconData _getIcon(String amenity) {
    final lower = amenity.toLowerCase();
    if (lower.contains('wifi'))         return Icons.wifi;
    if (lower.contains('pool'))         return Icons.pool;
    if (lower.contains('gym'))          return Icons.fitness_center;
    if (lower.contains('spa'))          return Icons.spa;
    if (lower.contains('restaurant'))   return Icons.restaurant;
    if (lower.contains('bar'))          return Icons.local_bar;
    if (lower.contains('parking'))      return Icons.local_parking;
    if (lower.contains('pet'))          return Icons.pets;
    if (lower.contains('air'))         return Icons.ac_unit;
    if (lower.contains('room service')) return Icons.room_service;
    if (lower.contains('concierge'))    return Icons.support_agent;
    if (lower.contains('business'))     return Icons.business_center;
    if (lower.contains('kids'))         return Icons.child_care;
    if (lower.contains('laundry'))      return Icons.local_laundry_service;
    if (lower.contains('airport'))      return Icons.airport_shuttle;
    if (lower.contains('sea view') || lower.contains('view')) return Icons.landscape;
    if (lower.contains('balcony'))      return Icons.balcony;
    if (lower.contains('jacuzzi'))      return Icons.hot_tub;
    if (lower.contains('tennis'))       return Icons.sports_tennis;
    if (lower.contains('beach'))        return Icons.beach_access;
    if (lower.contains('ski'))          return Icons.downhill_skiing;
    if (lower.contains('yoga'))         return Icons.self_improvement;
    if (lower.contains('onsen'))        return Icons.hot_tub;
    if (lower.contains('sauna'))        return Icons.heat_pump;
    return Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppTheme.primary.withValues(alpha: 0.15)
            : AppTheme.surfaceHighest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: isHighlighted
            ? Border.all(color: AppTheme.primary.withValues(alpha: 0.4), width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(label),
            color: isHighlighted ? AppTheme.primary : AppTheme.onSurfaceVariant,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isHighlighted ? AppTheme.primaryLight : AppTheme.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

