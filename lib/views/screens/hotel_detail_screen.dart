import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../controllers/hotel_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/favorites_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../models/hotel.dart';
import '../../models/review.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../utils/helpers.dart';

/// HotelDetailScreen — Premium hotel details matching hotel_detail.html
class HotelDetailScreen extends StatefulWidget {
  const HotelDetailScreen({super.key});

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  int _galleryIndex = 0;
  bool _descriptionExpanded = false;
  Hotel? _hotel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hotel = ModalRoute.of(context)?.settings.arguments as Hotel?;
      if (_hotel?.id != null) {
        context.read<HotelController>().loadHotelDetail(_hotel!.id!);
      }
    });
  }

  Future<void> _toggleFavorite() async {
    if (_hotel == null || !mounted) return;
    final auth = context.read<AuthController>();
    if (auth.currentUser == null) return;
    final fav = context.read<FavoritesController>();
    final hotelCtrl = context.read<HotelController>();
    final newState = await fav.toggleFavorite(auth.currentUser!.id!, _hotel!);
    if (!mounted) return;
    hotelCtrl.updateHotelFavoriteStatus(_hotel!.id!, newState);
  }

  void _bookNow() {
    if (_hotel == null) return;
    context.read<BookingController>().resetForm();
    Navigator.of(context).pushNamed(
      AppConstants.routeBookingForm,
      arguments: _hotel,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HotelController>(
      builder: (context, hotelCtrl, _) {
        final hotel = hotelCtrl.selectedHotel ?? _hotel;
        if (hotel == null) {
          return const Scaffold(
            backgroundColor: AppTheme.background,
            body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
          );
        }

        final isFavorite = context.watch<FavoritesController>().isFavorite(hotel.id ?? -1);

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // 1. Hero Gallery Image Slider
                  _buildSliverGallery(hotel, isFavorite),

                  // 2. Details Floating Container
                  SliverToBoxAdapter(
                    child: Transform.translate(
                      offset: const Offset(0, -24),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            // Main Info Card
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceContainer, // #1D1F27
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd), // 16px
                                border: Border.all(
                                  color: AppTheme.outlineVariant.withValues(alpha: 0.2),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: _buildHotelHeader(hotel),
                            ),
                            const SizedBox(height: 24),

                            // Description & Amenities
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildDescription(hotel),
                                      const SizedBox(height: 24),
                                      _buildAmenities(hotel),
                                      const SizedBox(height: 24),
                                      _buildReviews(hotelCtrl.reviews),
                                      const SizedBox(height: 24),
                                      _buildMapPreview(hotel),
                                      const SizedBox(height: 120), // Spacing for sticky bottom bar
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // 3. Sticky Book Now footer bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBookingBar(hotel),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSliverGallery(Hotel hotel, bool isFavorite) {
    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      backgroundColor: AppTheme.background,
      leadingWidth: 56,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Center(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
        ),
      ),
      actions: [
        GestureDetector(
          onTap: () {}, // Share action
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.share, color: Colors.white, size: 18),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _toggleFavorite,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppTheme.secondary : Colors.white,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            CarouselSlider.builder(
              itemCount: hotel.images.length,
              options: CarouselOptions(
                height: 380,
                viewportFraction: 1.0,
                onPageChanged: (index, _) => setState(() => _galleryIndex = index),
              ),
              itemBuilder: (context, index, _) => CachedNetworkImage(
                imageUrl: hotel.images[index],
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => Container(color: AppTheme.surfaceContainerHigh),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.surfaceContainerHigh,
                  child: const Icon(Icons.hotel, color: AppTheme.outline, size: 48),
                ),
              ),
            ),
            // Black overlay at bottom
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(gradient: AppTheme.cardOverlay),
              ),
            ),
            // Dots Indicator
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(hotel.images.length, (i) {
                  final isCurrent = _galleryIndex == i;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isCurrent ? 24 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isCurrent ? Colors.white : Colors.white.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
            // Slide Counter Badge
            Positioned(
              bottom: 40,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Text(
                  '${_galleryIndex + 1} / ${hotel.images.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotelHeader(Hotel hotel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Star reviews header
        Row(
          children: [
            Row(
              children: List.generate(
                hotel.stars,
                (_) => const Icon(Icons.star, color: AppTheme.gold, size: 16),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${hotel.rating.toStringAsFixed(1)} (${hotel.reviewsCount} reviews)',
              style: const TextStyle(
                color: AppTheme.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Title
        Text(
          hotel.name,
          style: const TextStyle(
            color: AppTheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        // Location address row
        Row(
          children: [
            const Icon(Icons.location_on, color: AppTheme.primary, size: 16),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${hotel.location}, ${hotel.country}',
                style: const TextStyle(
                  color: AppTheme.onSurfaceVariant,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            // Map icon badge
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.map,
                color: AppTheme.primary,
                size: 18,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescription(Hotel hotel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            color: AppTheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _descriptionExpanded
              ? hotel.description
              : Helpers.truncate(hotel.description, 180),
          style: const TextStyle(
            color: AppTheme.onSurfaceVariant,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _descriptionExpanded = !_descriptionExpanded),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _descriptionExpanded ? 'Read less' : 'Read more',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                _descriptionExpanded ? Icons.expand_less : Icons.expand_more,
                color: AppTheme.primary,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmenities(Hotel hotel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Amenities (${hotel.amenities.length})',
              style: const TextStyle(
                color: AppTheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'View all',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: hotel.amenities.take(4).length,
          itemBuilder: (context, index) {
            final a = hotel.amenities[index];
            IconData icon = Icons.check_circle_outline;
            if (a.toLowerCase().contains('wifi')) icon = Icons.wifi;
            if (a.toLowerCase().contains('pool')) icon = Icons.pool;
            if (a.toLowerCase().contains('gym')) icon = Icons.fitness_center;
            if (a.toLowerCase().contains('spa')) icon = Icons.spa;
            if (a.toLowerCase().contains('restaurant')) icon = Icons.restaurant;
            if (a.toLowerCase().contains('bar')) icon = Icons.local_bar;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.outlineVariant.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: AppTheme.primary, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      a,
                      style: const TextStyle(
                        color: AppTheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviews(List<Review> reviews) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Reviews',
              style: TextStyle(
                color: AppTheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (reviews.isNotEmpty)
              Text(
                '${reviews.length} reviews',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (reviews.isEmpty)
          const Text(
            'No reviews yet. Be the first to review!',
            style: TextStyle(color: AppTheme.onSurfaceVariant),
          )
        else ...[
          // Show the first review matching Marcus Thorne style
          _buildReviewCard(reviews.first),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.onSurface,
                side: const BorderSide(color: AppTheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
              ),
              child: Text(
                'Read ${reviews.length} Reviews',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReviewCard(Review review) {
    final initials = review.userName != null ? Helpers.getInitials(review.userName!) : '?';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName ?? 'Anonymous',
                      style: const TextStyle(
                        color: AppTheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Stayed: ${Helpers.formatDateMonthYear(review.date)}',
                      style: const TextStyle(
                        color: AppTheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: AppTheme.gold, size: 14),
                  const SizedBox(width: 2),
                  Text(
                    review.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: AppTheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '"${review.comment}"',
            style: const TextStyle(
              color: AppTheme.onSurfaceVariant,
              fontSize: 13,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreview(Hotel hotel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location',
          style: TextStyle(
            color: AppTheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.3)),
            ),
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: 'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=600', // Mock map image
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainer.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.5)),
                    ),
                    child: const Text(
                      'Open Map',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      hotel.location.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingBar(Hotel hotel) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer.withValues(alpha: 0.95), // #1D1F27
        border: const Border(
          top: BorderSide(color: AppTheme.outlineVariant, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Total price',
                style: TextStyle(
                  color: AppTheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    Helpers.formatPrice(hotel.pricePerNight),
                    style: const TextStyle(
                      color: AppTheme.onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Text(
                    '/ night',
                    style: TextStyle(
                      color: AppTheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _bookNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryContainer, // #2563EB
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Book Now',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
