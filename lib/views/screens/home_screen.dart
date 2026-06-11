import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../controllers/hotel_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/favorites_controller.dart';
import '../../models/hotel.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../utils/helpers.dart';
import '../widgets/hotel_card.dart';
import '../widgets/shimmer_card.dart';
import '../widgets/category_chip.dart';

/// HomeScreen — Main home screen styled exactly like the Stitch designs
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _carouselIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final hotel = context.read<HotelController>();
    final favorites = context.read<FavoritesController>();
    final auth = context.read<AuthController>();

    await Future.wait([
      hotel.loadFeaturedHotels(),
      hotel.loadHotels(),
    ]);

    if (!mounted) return;
    if (auth.currentUser?.id != null) {
      await favorites.loadFavoriteIds(auth.currentUser!.id!);
      if (!mounted) return;
      hotel.applyFavoriteIds(favorites.favoriteIds);
    }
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
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primary,
          backgroundColor: AppTheme.surfaceContainer,
          onRefresh: _loadData,
          child: CustomScrollView(
            slivers: [
              // 1. Stitch TopAppBar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.travel_explore,
                            color: AppTheme.primary,
                            size: 26,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'StayEase',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed(AppConstants.routeProfile),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerHigh,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.outlineVariant.withValues(alpha: 0.2),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              user != null ? Helpers.getInitials(user.name) : '?',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Stitch Hero Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user != null ? 'Hello, ${user.name.split(' ').first} 👋' : 'Welcome back 👋',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: const TextSpan(
                          text: 'Find your next ',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.onSurface,
                            height: 1.2,
                          ),
                          children: [
                            TextSpan(
                              text: 'extraordinary',
                              style: TextStyle(color: AppTheme.primary),
                            ),
                            TextSpan(text: ' stay'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Discover boutique hotels and luxury resorts curated for the modern traveler.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Stitch Search Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd), // 16px
                      border: Border.all(
                        color: AppTheme.outlineVariant.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Destination input placeholder/trigger
                        _buildSearchCardField(
                          label: 'Destination',
                          placeholder: 'Where are you going?',
                          icon: Icons.location_on_outlined,
                          onTap: () => Navigator.of(context).pushNamed(AppConstants.routeHotelList),
                        ),
                        const SizedBox(height: 12),
                        // Dates & Guests Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildSearchCardField(
                                label: 'Check-in / Out',
                                placeholder: 'Select dates',
                                icon: Icons.calendar_today_outlined,
                                onTap: () => Navigator.of(context).pushNamed(AppConstants.routeHotelList),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildSearchCardField(
                                label: 'Guests',
                                placeholder: '2 Guests, 1 Room',
                                icon: Icons.group_outlined,
                                onTap: () => Navigator.of(context).pushNamed(AppConstants.routeHotelList),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Search Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pushNamed(AppConstants.routeHotelList),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryContainer,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm), // 8px
                              ),
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Search Hotels',
                                  style: TextStyle(
                                    fontSize: 16,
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
              ),

              // 4. Categories Section
              SliverToBoxAdapter(
                child: Consumer<HotelController>(
                  builder: (context, hotel, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Text(
                            'Popular Categories',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 44,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: AppConstants.categories.length,
                            itemBuilder: (context, index) {
                              final cat = AppConstants.categories[index];
                              final isSelected = hotel.selectedCategory == cat['label'];
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: CategoryChip(
                                  label: cat['label']!,
                                  emoji: cat['emoji']!,
                                  isSelected: isSelected,
                                  onTap: () {
                                    hotel.updateCategory(cat['label']!);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // 5. Featured Hotels
              SliverToBoxAdapter(
                child: Consumer<HotelController>(
                  builder: (context, hotel, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Featured Hotels ⭐',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(context).pushNamed(AppConstants.routeHotelList),
                                child: const Text(
                                  'See All',
                                  style: TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hotel.isFeaturedLoading)
                          const ShimmerHorizontal()
                        else if (hotel.featuredHotels.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            child: Text(
                              'No featured hotels available',
                              style: TextStyle(color: AppTheme.onSurfaceVariant),
                            ),
                          )
                        else
                          _buildFeaturedCarousel(hotel.featuredHotels),
                      ],
                    );
                  },
                ),
              ),

              // 6. Recommended Section
              SliverToBoxAdapter(
                child: Consumer<HotelController>(
                  builder: (context, hotel, _) {
                    final displayHotels = hotel.hotels.take(3).toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                          child: Text(
                            'Recommended for You',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.onSurface,
                            ),
                          ),
                        ),
                        if (hotel.isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: ShimmerCard(),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: displayHotels.length,
                            itemBuilder: (context, index) {
                              final h = displayHotels[index];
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
                          ),
                      ],
                    );
                  },
                ),
              ),

              // 7. Stitch Promotional Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -10,
                          bottom: -20,
                          child: Icon(
                            Icons.loyalty,
                            size: 100,
                            color: AppTheme.onPrimary.withValues(alpha: 0.15),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Unlock 15% off your first luxury booking',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Join our rewards program today and get exclusive access to member-only rates.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.primaryContainer,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Join Now',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchCardField({
    required String label,
    required String placeholder,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.onSurfaceVariant, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    placeholder,
                    style: const TextStyle(
                      color: Color(0x88E1E2ED), // low opacity text
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedCarousel(List<Hotel> hotels) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: hotels.length,
          options: CarouselOptions(
            height: 240,
            viewportFraction: 0.82,
            enableInfiniteScroll: true,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayCurve: Curves.easeInOutCubic,
            onPageChanged: (index, _) => setState(() => _carouselIndex = index),
          ),
          itemBuilder: (context, index, realIndex) {
            final hotel = hotels[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _buildFeaturedCard(hotel),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(hotels.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _carouselIndex == index ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _carouselIndex == index ? AppTheme.primary : AppTheme.outlineVariant,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildFeaturedCard(Hotel hotel) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(
        AppConstants.routeHotelDetail,
        arguments: hotel,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: hotel.thumbnailUrl,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: const BoxDecoration(gradient: AppTheme.cardOverlay),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hotel.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${hotel.location}, ${hotel.country}',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.secondary,
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            Helpers.formatPrice(hotel.pricePerNight),
                            style: const TextStyle(
                              color: AppTheme.onSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Star rating badge
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: AppTheme.gold, size: 14),
                    const SizedBox(width: 3),
                    Text(
                      hotel.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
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
    );
  }
}
