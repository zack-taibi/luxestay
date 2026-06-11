import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/hotel_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/favorites_controller.dart';
import '../../models/hotel.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../widgets/hotel_card.dart';
import '../widgets/shimmer_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state.dart';

/// HotelListScreen — Filterable and sortable hotel list matching Stitch's hotel_results.html
class HotelListScreen extends StatefulWidget {
  const HotelListScreen({super.key});

  @override
  State<HotelListScreen> createState() => _HotelListScreenState();
}

class _HotelListScreenState extends State<HotelListScreen> {
  final _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      final query = args?['query'] as String? ?? '';
      if (query.isNotEmpty) {
        _searchController.text = query;
        context.read<HotelController>().updateSearch(query);
      } else {
        context.read<HotelController>().loadHotels();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(Hotel hotel) async {
    if (!mounted) return;
    final auth = context.read<AuthController>();
    if (auth.currentUser == null) return;
    final fav = context.read<FavoritesController>();
    final hotelCtrl = context.read<HotelController>();
    final newState = await fav.toggleFavorite(auth.currentUser!.id!, hotel);
    if (!mounted) return;
    hotelCtrl.updateHotelFavoriteStatus(hotel.id!, newState);
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final hotelCtrl = context.watch<HotelController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppTheme.background,
          elevation: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (canPop) ...[
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _searchController.text.isNotEmpty ? _searchController.text : 'Find Hotels',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Anytime • 2 Guests',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {}, // Search trigger
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.search,
                        color: AppTheme.primary,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Search Input Field ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppTheme.onSurface),
              onChanged: (val) => context.read<HotelController>().updateSearch(val),
              decoration: InputDecoration(
                hintText: 'Search by name, city, country...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.onSurfaceVariant),
                        onPressed: () {
                          _searchController.clear();
                          context.read<HotelController>().updateSearch('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // ── Filters & Sort Row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Filter Toggle Button
                  GestureDetector(
                    onTap: () => setState(() => _showFilters = !_showFilters),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _showFilters ? AppTheme.primaryContainer : AppTheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        border: Border.all(
                          color: _showFilters ? Colors.transparent : AppTheme.outlineVariant.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tune,
                            color: _showFilters ? Colors.white : AppTheme.onSurfaceVariant,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Filters',
                            style: TextStyle(
                              color: _showFilters ? Colors.white : AppTheme.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Sort Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      border: Border.all(
                        color: AppTheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: hotelCtrl.sortBy,
                        dropdownColor: AppTheme.surfaceContainerHigh,
                        style: const TextStyle(color: AppTheme.onSurface, fontSize: 13),
                        icon: const Icon(Icons.expand_more, color: AppTheme.onSurfaceVariant, size: 16),
                        items: AppConstants.sortOptions.map((opt) {
                          return DropdownMenuItem(value: opt, child: Text(opt));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) hotelCtrl.updateSortBy(val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Star Rating Display/Reset
                  GestureDetector(
                    onTap: () {
                      if (hotelCtrl.minStars > 1) {
                        hotelCtrl.updateStarFilter(1, 5);
                      } else {
                        hotelCtrl.updateStarFilter(4, 5);
                      }
                      hotelCtrl.applyFilters();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: hotelCtrl.minStars > 1 ? AppTheme.primaryContainer : AppTheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        border: Border.all(
                          color: hotelCtrl.minStars > 1 ? Colors.transparent : AppTheme.outlineVariant.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: AppTheme.gold, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            hotelCtrl.minStars > 1 ? '${hotelCtrl.minStars}+ Stars' : 'Star Rating',
                            style: TextStyle(
                              color: hotelCtrl.minStars > 1 ? Colors.white : AppTheme.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Expanded Filter Panel ──
          if (_showFilters)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: AppTheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Price Range',
                        style: TextStyle(
                          color: AppTheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '\$${hotelCtrl.priceRange.start.round()} – \$${hotelCtrl.priceRange.end.round()}',
                        style: const TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: hotelCtrl.priceRange,
                    min: 0,
                    max: 1000,
                    divisions: 20,
                    activeColor: AppTheme.primaryContainer,
                    inactiveColor: AppTheme.outlineVariant.withValues(alpha: 0.3),
                    onChanged: hotelCtrl.updatePriceRange,
                    onChangeEnd: (_) => hotelCtrl.applyFilters(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Minimum Rating',
                    style: TextStyle(
                      color: AppTheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (index) {
                      final stars = index + 1;
                      final isSelected = stars == hotelCtrl.minStars;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StarFilterChip(
                          stars: stars,
                          isSelected: isSelected,
                          onTap: () {
                            hotelCtrl.updateStarFilter(stars, 5);
                            hotelCtrl.applyFilters();
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            hotelCtrl.resetFilters();
                            setState(() => _showFilters = false);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.secondary,
                            side: const BorderSide(color: AppTheme.secondary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => _showFilters = false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryContainer,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                          ),
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // ── Properties Count Header ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${hotelCtrl.hotels.length} properties found',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
          ),

          // ── Hotel Results list ──
          Expanded(
            child: _buildHotelList(hotelCtrl),
          ),
        ],
      ),
    );
  }

  Widget _buildHotelList(HotelController hotelCtrl) {
    if (hotelCtrl.isLoading) return const ShimmerList(count: 5);

    if (hotelCtrl.hotels.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState.search(
            onReset: () {
              hotelCtrl.resetFilters();
              _searchController.clear();
              setState(() => _showFilters = false);
            },
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: hotelCtrl.hotels.length,
      itemBuilder: (context, index) {
        final h = hotelCtrl.hotels[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: HotelCard(
            hotel: h,
            onTap: () => Navigator.of(context).pushNamed(
              AppConstants.routeHotelDetail,
              arguments: h,
            ),
            onFavoriteTap: () => _toggleFavorite(h),
          ),
        );
      },
    );
  }
}
