import 'package:intl/intl.dart';

/// Helpers — Formatting and utility functions
class Helpers {
  Helpers._();

  /// Format currency
  static String formatPrice(double price) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    return formatter.format(price);
  }

  /// Format date as "Mon, Jan 15"
  static String formatDate(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  /// Format date as "Jan 15, 2024"
  static String formatDateFull(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  /// Format date as "Jan 15"
  static String formatDateMonth(DateTime date) {
    return DateFormat('MMM d').format(date);
  }

  /// Format date as "May 2023"
  static String formatDateMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  /// Format date for storage (ISO 8601)
  static String formatDateISO(DateTime date) {
    return date.toIso8601String();
  }

  /// Parse ISO date string
  static DateTime parseDate(String dateString) {
    return DateTime.parse(dateString);
  }

  /// Number of nights between two dates
  static int nightsBetween(DateTime checkIn, DateTime checkOut) {
    return checkOut.difference(checkIn).inDays;
  }

  /// Calculate total price
  static double calculateTotalPrice(
    double pricePerNight,
    DateTime checkIn,
    DateTime checkOut, {
    double roomMultiplier = 1.0,
    double taxRate = 0.12,
  }) {
    final nights = nightsBetween(checkIn, checkOut);
    final basePrice = pricePerNight * roomMultiplier * nights;
    final taxes = basePrice * taxRate;
    return basePrice + taxes;
  }

  /// Get star rating string
  static String getStarString(int stars) {
    return '⭐' * stars;
  }

  /// Get initials from name
  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isEmpty ? '?' : name[0].toUpperCase();
  }

  /// Get booking status color
  static int getStatusColor(String status) {
    switch (status) {
      case 'Confirmed':  return 0xFF4CAF50;
      case 'Pending':    return 0xFFFF9800;
      case 'Cancelled':  return 0xFFFF5A5F;
      case 'Completed':  return 0xFF2563EB;
      default:           return 0xFF8D90A0;
    }
  }

  /// Truncate text
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Format guest count
  static String formatGuests(int adults, int children) {
    final guestText = adults == 1 ? '1 Adult' : '$adults Adults';
    if (children == 0) return guestText;
    final childText = children == 1 ? '1 Child' : '$children Children';
    return '$guestText, $childText';
  }

  /// Generate unique booking ID
  static String generateBookingId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'SE${timestamp.toString().substring(7)}';
  }
}

