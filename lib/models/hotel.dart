import 'dart:convert';

/// Hotel model representing a property in the app
class Hotel {
  final int? id;
  final String name;
  final String location;
  final String country;
  final int stars;
  final double pricePerNight;
  final List<String> images;
  final List<String> amenities;
  final double rating;
  final int reviewsCount;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  bool isFavorite;

  Hotel({
    this.id,
    required this.name,
    required this.location,
    required this.country,
    required this.stars,
    required this.pricePerNight,
    required this.images,
    required this.amenities,
    required this.rating,
    required this.reviewsCount,
    required this.description,
    required this.category,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.isFavorite = false,
  });

  /// Convert Hotel to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'location': location,
      'country': country,
      'stars': stars,
      'price_per_night': pricePerNight,
      'images': jsonEncode(images),
      'amenities': jsonEncode(amenities),
      'rating': rating,
      'reviews_count': reviewsCount,
      'description': description,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'is_favorite': isFavorite ? 1 : 0,
    };
  }

  /// Create Hotel from SQLite Map
  factory Hotel.fromMap(Map<String, dynamic> map) {
    return Hotel(
      id: map['id'] as int?,
      name: map['name'] as String,
      location: map['location'] as String,
      country: map['country'] as String? ?? '',
      stars: map['stars'] as int,
      pricePerNight: (map['price_per_night'] as num).toDouble(),
      images: List<String>.from(jsonDecode(map['images'] as String? ?? '[]')),
      amenities: List<String>.from(jsonDecode(map['amenities'] as String? ?? '[]')),
      rating: (map['rating'] as num).toDouble(),
      reviewsCount: map['reviews_count'] as int,
      description: map['description'] as String,
      category: map['category'] as String? ?? 'All',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }

  /// Create a copy with modified fields
  Hotel copyWith({
    int? id,
    String? name,
    String? location,
    String? country,
    int? stars,
    double? pricePerNight,
    List<String>? images,
    List<String>? amenities,
    double? rating,
    int? reviewsCount,
    String? description,
    String? category,
    double? latitude,
    double? longitude,
    bool? isFavorite,
  }) {
    return Hotel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      country: country ?? this.country,
      stars: stars ?? this.stars,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      images: images ?? this.images,
      amenities: amenities ?? this.amenities,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      description: description ?? this.description,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// First image URL shorthand
  String get thumbnailUrl => images.isNotEmpty ? images[0] : '';

  @override
  String toString() => 'Hotel(id: $id, name: $name, stars: $stars, price: $pricePerNight)';
}

