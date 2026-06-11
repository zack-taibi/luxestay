/// Booking model representing a hotel reservation
class Booking {
  final int? id;
  final int hotelId;
  final int userId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final String roomType;
  final double pricePerNight;
  final double totalPrice;
  final String status;
  final String bookingReference;
  final DateTime createdAt;

  // Joined fields (not stored in DB, populated by JOIN)
  final String? hotelName;
  final String? hotelImage;
  final String? hotelLocation;

  Booking({
    this.id,
    required this.hotelId,
    required this.userId,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    this.children = 0,
    required this.roomType,
    required this.pricePerNight,
    required this.totalPrice,
    required this.status,
    required this.bookingReference,
    DateTime? createdAt,
    this.hotelName,
    this.hotelImage,
    this.hotelLocation,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Total guests
  int get totalGuests => adults + children;

  /// Number of nights
  int get nights => checkOut.difference(checkIn).inDays;

  /// Is upcoming (check-in is in the future)
  bool get isUpcoming => checkIn.isAfter(DateTime.now());

  /// Is past (check-out has passed)
  bool get isPast => checkOut.isBefore(DateTime.now());

  /// Convert to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'hotel_id': hotelId,
      'user_id': userId,
      'check_in': checkIn.toIso8601String(),
      'check_out': checkOut.toIso8601String(),
      'adults': adults,
      'children': children,
      'room_type': roomType,
      'price_per_night': pricePerNight,
      'total_price': totalPrice,
      'status': status,
      'booking_reference': bookingReference,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create from SQLite Map
  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as int?,
      hotelId: map['hotel_id'] as int,
      userId: map['user_id'] as int,
      checkIn: DateTime.parse(map['check_in'] as String),
      checkOut: DateTime.parse(map['check_out'] as String),
      adults: map['adults'] as int,
      children: map['children'] as int? ?? 0,
      roomType: map['room_type'] as String,
      pricePerNight: (map['price_per_night'] as num).toDouble(),
      totalPrice: (map['total_price'] as num).toDouble(),
      status: map['status'] as String,
      bookingReference: map['booking_reference'] as String,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      hotelName: map['hotel_name'] as String?,
      hotelImage: map['hotel_image'] as String?,
      hotelLocation: map['hotel_location'] as String?,
    );
  }

  Booking copyWith({
    int? id,
    int? hotelId,
    int? userId,
    DateTime? checkIn,
    DateTime? checkOut,
    int? adults,
    int? children,
    String? roomType,
    double? pricePerNight,
    double? totalPrice,
    String? status,
    String? bookingReference,
    DateTime? createdAt,
    String? hotelName,
    String? hotelImage,
    String? hotelLocation,
  }) {
    return Booking(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      userId: userId ?? this.userId,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      adults: adults ?? this.adults,
      children: children ?? this.children,
      roomType: roomType ?? this.roomType,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      bookingReference: bookingReference ?? this.bookingReference,
      createdAt: createdAt ?? this.createdAt,
      hotelName: hotelName ?? this.hotelName,
      hotelImage: hotelImage ?? this.hotelImage,
      hotelLocation: hotelLocation ?? this.hotelLocation,
    );
  }

  @override
  String toString() =>
      'Booking(id: $id, ref: $bookingReference, hotel: $hotelId, status: $status)';
}

