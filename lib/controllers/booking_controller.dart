import 'package:flutter/foundation.dart';
import '../models/booking.dart';
import '../models/hotel.dart';
import '../services/database_service.dart';
import '../utils/helpers.dart';
import '../utils/app_constants.dart';

/// BookingController — Manages booking creation, state, and history
class BookingController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Booking> _allBookings = [];
  Booking? _lastCreatedBooking;
  bool _isLoading = false;
  String? _error;

  // ─── Booking form state ────────────────────────────────────────────────────
  DateTime? _checkIn;
  DateTime? _checkOut;
  int _adults = 2;
  int _children = 0;
  String _selectedRoomType = 'Standard';
  double _roomMultiplier = 1.0;

  // ─── Getters ───────────────────────────────────────────────────────────────
  List<Booking> get allBookings => _allBookings;
  List<Booking> get upcomingBookings =>
      _allBookings.where((b) => b.isUpcoming && b.status != AppConstants.statusCancelled).toList();
  List<Booking> get pastBookings =>
      _allBookings.where((b) => b.isPast || b.status == AppConstants.statusCancelled).toList();

  Booking? get lastCreatedBooking => _lastCreatedBooking;

  void setLastCreatedBooking(Booking booking) {
    _lastCreatedBooking = booking;
    notifyListeners();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  DateTime? get checkIn => _checkIn;
  DateTime? get checkOut => _checkOut;
  int get adults => _adults;
  int get children => _children;
  String get selectedRoomType => _selectedRoomType;
  double get roomMultiplier => _roomMultiplier;

  bool get hasValidDates => _checkIn != null && _checkOut != null && _checkOut!.isAfter(_checkIn!);
  int get nights => hasValidDates ? Helpers.nightsBetween(_checkIn!, _checkOut!) : 0;

  double getTotalPrice(double pricePerNight) {
    if (!hasValidDates) return 0;
    return Helpers.calculateTotalPrice(
      pricePerNight,
      _checkIn!,
      _checkOut!,
      roomMultiplier: _roomMultiplier,
    );
  }

  // ─── Load bookings ─────────────────────────────────────────────────────────

  Future<void> loadBookings(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allBookings = await _db.getBookingsByUser(userId);
    } catch (e) {
      _error = 'Failed to load bookings. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Create booking ────────────────────────────────────────────────────────

  Future<bool> createBooking({
    required Hotel hotel,
    required int userId,
  }) async {
    if (!hasValidDates) {
      _error = 'Please select check-in and check-out dates.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final totalPrice = getTotalPrice(hotel.pricePerNight);
      final booking = Booking(
        hotelId: hotel.id!,
        userId: userId,
        checkIn: _checkIn!,
        checkOut: _checkOut!,
        adults: _adults,
        children: _children,
        roomType: _selectedRoomType,
        pricePerNight: hotel.pricePerNight * _roomMultiplier,
        totalPrice: totalPrice,
        status: AppConstants.statusConfirmed,
        bookingReference: Helpers.generateBookingId(),
        hotelName: hotel.name,
        hotelImage: hotel.thumbnailUrl,
        hotelLocation: hotel.location,
      );

      final id = await _db.insertBooking(booking);
      _lastCreatedBooking = booking.copyWith(
        id: id,
        hotelName: hotel.name,
        hotelImage: hotel.thumbnailUrl,
        hotelLocation: hotel.location,
      );
      return true;
    } catch (e) {
      _error = 'Booking failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Cancel booking ────────────────────────────────────────────────────────

  Future<bool> cancelBooking(int bookingId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.cancelBooking(bookingId);
      // Update local state
      _allBookings = _allBookings.map((b) {
        if (b.id == bookingId) {
          return b.copyWith(status: AppConstants.statusCancelled);
        }
        return b;
      }).toList();
      return true;
    } catch (e) {
      _error = 'Failed to cancel booking.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Booking form setters ─────────────────────────────────────────────────

  void setCheckIn(DateTime date) {
    _checkIn = date;
    // Auto-advance checkout to next day if needed
    if (_checkOut == null || !_checkOut!.isAfter(date)) {
      _checkOut = date.add(const Duration(days: 1));
    }
    notifyListeners();
  }

  void setCheckOut(DateTime date) {
    _checkOut = date;
    notifyListeners();
  }

  void setAdults(int count) {
    _adults = count.clamp(1, 10);
    notifyListeners();
  }

  void setChildren(int count) {
    _children = count.clamp(0, 10);
    notifyListeners();
  }

  void setRoomType(String type, double multiplier) {
    _selectedRoomType = type;
    _roomMultiplier = multiplier;
    notifyListeners();
  }

  void resetForm() {
    _checkIn = null;
    _checkOut = null;
    _adults = 2;
    _children = 0;
    _selectedRoomType = 'Standard';
    _roomMultiplier = 1.0;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ─── Stats ─────────────────────────────────────────────────────────────────

  Future<Map<String, int>> getStats(int userId) async {
    return await _db.getBookingStats(userId);
  }
}

