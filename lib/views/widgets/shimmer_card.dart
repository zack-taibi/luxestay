import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/app_theme.dart';

/// ShimmerCard — Loading placeholder matching hotel card dimensions
class ShimmerCard extends StatelessWidget {
  final bool isHorizontal;

  const ShimmerCard({super.key, this.isHorizontal = false});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.surfaceHigh,
      highlightColor: AppTheme.surfaceHighest,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            AspectRatio(
              aspectRatio: isHorizontal ? 4 / 3 : 16 / 9,
              child: Container(color: AppTheme.surfaceHigh),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title placeholder
                  Container(
                    height: 16,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  // Subtitle placeholder
                  Container(
                    height: 12,
                    width: 140,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  // Rating and price row
                  Row(
                    children: [
                      Container(
                        height: 12,
                        width: 100,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceHigh,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 18,
                        width: 60,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceHigh,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ShimmerList — Vertical list of shimmer cards
class ShimmerList extends StatelessWidget {
  final int count;

  const ShimmerList({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: count,
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: AppTheme.spaceMd),
        child: ShimmerCard(),
      ),
    );
  }
}

/// ShimmerHorizontal — Row of horizontal shimmer cards for featured section
class ShimmerHorizontal extends StatelessWidget {
  final int count;
  final double cardWidth;

  const ShimmerHorizontal({
    super.key,
    this.count = 3,
    this.cardWidth = 250,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: AppTheme.spaceMd),
          child: SizedBox(
            width: cardWidth,
            child: const ShimmerCard(isHorizontal: true),
          ),
        ),
      ),
    );
  }
}

