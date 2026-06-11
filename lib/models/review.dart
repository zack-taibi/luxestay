/// Review model representing a user review for a hotel
class Review {
  final int? id;
  final int hotelId;
  final int userId;
  final double rating;
  final String comment;
  final DateTime date;

  // Joined fields (populated from user JOIN)
  final String? userName;
  final String? userAvatar;

  Review({
    this.id,
    required this.hotelId,
    required this.userId,
    required this.rating,
    required this.comment,
    DateTime? date,
    this.userName,
    this.userAvatar,
  }) : date = date ?? DateTime.now();

  /// Convert to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'hotel_id': hotelId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
    };
  }

  /// Create from SQLite Map
  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as int?,
      hotelId: map['hotel_id'] as int,
      userId: map['user_id'] as int,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String,
      date: DateTime.parse(map['date'] as String),
      userName: map['user_name'] as String?,
      userAvatar: map['user_avatar'] as String?,
    );
  }

  Review copyWith({
    int? id,
    int? hotelId,
    int? userId,
    double? rating,
    String? comment,
    DateTime? date,
    String? userName,
    String? userAvatar,
  }) {
    return Review(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      date: date ?? this.date,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
    );
  }

  @override
  String toString() =>
      'Review(id: $id, hotel: $hotelId, user: $userId, rating: $rating)';
}

