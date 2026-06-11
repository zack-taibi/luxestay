import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

/// EmptyState — Illustrative empty state widget for various contexts
class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  /// Favorites empty state
  factory EmptyState.favorites({VoidCallback? onExplore}) {
    return EmptyState(
      emoji: '🏨',
      title: 'No Favorites Yet',
      subtitle: 'Save hotels you love by tapping the heart icon. They\'ll appear here for easy access.',
      actionLabel: 'Explore Hotels',
      onAction: onExplore,
    );
  }

  /// Bookings empty state
  factory EmptyState.bookings({VoidCallback? onSearch}) {
    return EmptyState(
      emoji: '📅',
      title: 'No Bookings Yet',
      subtitle: 'Your upcoming reservations will appear here. Time to plan your next getaway!',
      actionLabel: 'Find a Hotel',
      onAction: onSearch,
    );
  }

  /// Search empty state
  factory EmptyState.search({VoidCallback? onReset}) {
    return EmptyState(
      emoji: '🔍',
      title: 'No Hotels Found',
      subtitle: 'Try adjusting your search criteria or filters to discover more options.',
      actionLabel: 'Reset Filters',
      onAction: onReset,
    );
  }

  /// Past bookings empty state
  factory EmptyState.pastBookings() {
    return const EmptyState(
      emoji: '🌟',
      title: 'No Past Stays',
      subtitle: 'Your completed stays will be shown here. We hope to see you soon!',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji illustration
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 56),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            // Title
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            // Subtitle
            Text(
              subtitle,
              style: const TextStyle(
                color: AppTheme.onSurfaceVariant,
                fontSize: 15,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppTheme.spaceLg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

