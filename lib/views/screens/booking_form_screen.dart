import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../controllers/booking_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/hotel.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../utils/helpers.dart';

/// BookingFormScreen — Scrollable confirm reservation screen matching reservation.html
class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  Hotel? _hotel;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedStartDay;
  DateTime? _selectedEndDay;
  final RangeSelectionMode _rangeMode = RangeSelectionMode.toggledOn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hotel = ModalRoute.of(context)?.settings.arguments as Hotel?;
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final dayAfter = DateTime.now().add(const Duration(days: 3));
      final booking = context.read<BookingController>();

      if (booking.checkIn == null) {
        booking.setCheckIn(tomorrow);
        booking.setCheckOut(dayAfter);
        _selectedStartDay = tomorrow;
        _selectedEndDay = dayAfter;
      } else {
        _selectedStartDay = booking.checkIn;
        _selectedEndDay = booking.checkOut;
      }
      setState(() {});
    });
  }

  Future<void> _confirmBooking() async {
    final booking = context.read<BookingController>();
    final auth = context.read<AuthController>();
    if (auth.currentUser == null || _hotel == null) return;

    final success = await booking.createBooking(
      hotel: _hotel!,
      userId: auth.currentUser!.id!,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushReplacementNamed(AppConstants.routeBookingConfirm);
    } else if (booking.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(booking.error!),
          backgroundColor: AppTheme.secondaryContainer,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Confirm Reservation'),
        automaticallyImplyLeading: false,
        leadingWidth: 56,
        leading: canPop
            ? Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back, color: AppTheme.primary, size: 20),
                    ),
                  ),
                ),
              )
            : null,
      ),
      body: Consumer<BookingController>(
        builder: (context, booking, _) {
          if (_hotel == null) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hotel Summary Card
                    _buildHotelSummaryCard(_hotel!),
                    const SizedBox(height: 20),

                    // 2. Calendar Section
                    _buildCalendarSection(booking),
                    const SizedBox(height: 20),

                    // 3. Guests Section
                    _buildGuestsSection(booking),
                    const SizedBox(height: 20),

                    // 4. Room Type Selector
                    _buildRoomTypeSelector(booking),
                    const SizedBox(height: 20),

                    // 5. Price Summary Card
                    _buildPriceSummary(booking),
                    const SizedBox(height: 20),

                    // 6. Free Cancellation Info Tip
                    _buildCancellationTip(),
                  ],
                ),
              ),

              // Sticky Bottom bar for mobile confirm button
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomConfirmBar(booking),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHotelSummaryCard(Hotel hotel) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              hotel.thumbnailUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 80,
                height: 80,
                color: AppTheme.surfaceContainerHigh,
                child: const Icon(Icons.hotel, color: AppTheme.outline),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: AppTheme.gold, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${hotel.rating.toStringAsFixed(1)} (${hotel.reviewsCount} reviews)',
                      style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  hotel.name,
                  style: const TextStyle(
                    color: AppTheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${hotel.location}, ${hotel.country}',
                  style: const TextStyle(
                    color: AppTheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarSection(BookingController booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Dates',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 12),
          TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            rangeStartDay: _selectedStartDay,
            rangeEndDay: _selectedEndDay,
            rangeSelectionMode: _rangeMode,
            onRangeSelected: (start, end, focused) {
              setState(() {
                _selectedStartDay = start;
                _selectedEndDay = end;
                _focusedDay = focused;
              });
              if (start != null) booking.setCheckIn(start);
              if (end != null) booking.setCheckOut(end);
            },
            calendarStyle: CalendarStyle(
              rangeHighlightColor: AppTheme.primaryContainer.withValues(alpha: 0.2),
              rangeStartDecoration: const BoxDecoration(
                color: AppTheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              rangeEndDecoration: const BoxDecoration(
                color: AppTheme.secondary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppTheme.primaryContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppTheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              defaultTextStyle: const TextStyle(color: AppTheme.onSurface, fontSize: 13),
              weekendTextStyle: const TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 13),
              outsideTextStyle: const TextStyle(color: Color(0x338D90A0), fontSize: 13),
              disabledTextStyle: const TextStyle(color: Color(0x338D90A0), fontSize: 13),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(
                color: AppTheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
              leftChevronIcon: Icon(Icons.chevron_left, color: AppTheme.onSurface, size: 20),
              rightChevronIcon: Icon(Icons.chevron_right, color: AppTheme.onSurface, size: 20),
            ),
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 11),
              weekendStyle: TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 11),
            ),
          ),
          const SizedBox(height: 16),
          // Dates summary panel
          if (booking.hasValidDates)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CHECK-IN', style: TextStyle(fontSize: 10, color: AppTheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(Helpers.formatDate(booking.checkIn!), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 30, color: AppTheme.outlineVariant.withValues(alpha: 0.3)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CHECK-OUT', style: TextStyle(fontSize: 10, color: AppTheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(Helpers.formatDate(booking.checkOut!), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    children: [
                      const Icon(Icons.nights_stay, color: AppTheme.primary, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${booking.nights} Nights',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGuestsSection(BookingController booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Guests',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 12),
          _guestCounterRow(
            label: 'Adults',
            sublabel: 'Ages 13 or above',
            count: booking.adults,
            onDecrement: () => booking.setAdults(booking.adults - 1),
            onIncrement: () => booking.setAdults(booking.adults + 1),
            min: 1,
          ),
          const SizedBox(height: 12),
          _guestCounterRow(
            label: 'Children',
            sublabel: 'Ages 2-12',
            count: booking.children,
            onDecrement: () => booking.setChildren(booking.children - 1),
            onIncrement: () => booking.setChildren(booking.children + 1),
            min: 0,
          ),
        ],
      ),
    );
  }

  Widget _guestCounterRow({
    required String label,
    required String sublabel,
    required int count,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required int min,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
              Text(sublabel, style: const TextStyle(fontSize: 11, color: AppTheme.onSurfaceVariant)),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: count > min ? onDecrement : null,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: count > min ? AppTheme.outline : AppTheme.outlineVariant.withValues(alpha: 0.3)),
                  ),
                  child: Icon(Icons.remove, size: 16, color: count > min ? AppTheme.onSurface : AppTheme.outlineVariant.withValues(alpha: 0.3)),
                ),
              ),
              const SizedBox(width: 16),
              Text('$count', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.outline),
                  ),
                  child: const Icon(Icons.add, size: 16, color: AppTheme.onSurface),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomTypeSelector(BookingController booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Room Type',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 12),
          ...AppConstants.roomTypes.map((rt) {
            final isSelected = booking.selectedRoomType == rt['type'];
            final basePrice = _hotel?.pricePerNight ?? 0;
            final price = basePrice * (rt['multiplier'] as double);
            return GestureDetector(
              onTap: () => booking.setRoomType(
                rt['type'] as String,
                rt['multiplier'] as double,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryContainer.withValues(alpha: 0.1)
                      : AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(rt['icon'] as String, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rt['type'] as String,
                            style: const TextStyle(
                              color: AppTheme.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            (rt['multiplier'] as double) == 1.0
                                ? 'Base rate'
                                : '${((rt['multiplier'] as double) * 100 - 100).round()}% premium',
                            style: const TextStyle(color: AppTheme.onSurfaceVariant, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Helpers.formatPrice(price),
                      style: TextStyle(
                        color: isSelected ? AppTheme.primary : AppTheme.secondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPriceSummary(BookingController booking) {
    final basePrice = _hotel?.pricePerNight ?? 0.0;
    final nights = booking.hasValidDates ? booking.nights : 1;
    final roomPrice = basePrice * booking.roomMultiplier;
    final baseTotal = roomPrice * nights;

    final cleaningFee = 120.0;
    final serviceFee = (baseTotal * 0.1).roundToDouble();
    final taxes = (baseTotal * 0.06).roundToDouble();
    final total = baseTotal + cleaningFee + serviceFee + taxes;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Summary',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 16),
          _priceRow(
            label: '\$${roomPrice.round()} x $nights nights',
            value: Helpers.formatPrice(baseTotal),
          ),
          const SizedBox(height: 10),
          _priceRow(label: 'Cleaning fee', value: Helpers.formatPrice(cleaningFee)),
          const SizedBox(height: 10),
          _priceRow(label: 'StayEase service fee', value: Helpers.formatPrice(serviceFee)),
          const SizedBox(height: 10),
          _priceRow(label: 'Occupancy taxes & fees', value: Helpers.formatPrice(taxes)),
          const SizedBox(height: 12),
          Container(height: 1, color: AppTheme.outlineVariant.withValues(alpha: 0.15)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.onSurface),
              ),
              Text(
                Helpers.formatPrice(total),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow({required String label, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.onSurfaceVariant)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
      ],
    );
  }

  Widget _buildCancellationTip() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.gold.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.15)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info, color: AppTheme.gold, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free Cancellation',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
                ),
                SizedBox(height: 4),
                Text(
                  'Full refund for cancellations made within 48 hours of booking, if the check-in date is at least 14 days away.',
                  style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomConfirmBar(BookingController booking) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer.withValues(alpha: 0.95),
        border: const Border(
          top: BorderSide(color: AppTheme.outlineVariant, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: booking.isLoading ? null : _confirmBooking,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryContainer, // #96041D
                foregroundColor: AppTheme.secondary, // #FFB3B0
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: booking.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(AppTheme.secondary),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_outlined, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Confirm Reservation',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "You won't be charged yet. Payment due at concierge.",
            style: TextStyle(fontSize: 11, color: AppTheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
