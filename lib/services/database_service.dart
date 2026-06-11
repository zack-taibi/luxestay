import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/hotel.dart';
import '../models/booking.dart';
import '../models/user.dart';
import '../models/review.dart';
import '../utils/app_constants.dart';

/// DatabaseService — Handles all SQLite operations via sqflite
/// Manages hotels, bookings, users, reviews, and favorites tables
class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // ─── Initialization ────────────────────────────────────────────────────────

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stayease.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Seed demo user if not exists
      await _seedDemoUser(db);
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        avatar TEXT DEFAULT '',
        phone TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    // Hotels table
    await db.execute('''
      CREATE TABLE hotels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        country TEXT DEFAULT '',
        stars INTEGER NOT NULL,
        price_per_night REAL NOT NULL,
        images TEXT NOT NULL,
        amenities TEXT NOT NULL,
        rating REAL NOT NULL,
        reviews_count INTEGER NOT NULL,
        description TEXT NOT NULL,
        category TEXT DEFAULT 'All',
        latitude REAL DEFAULT 0.0,
        longitude REAL DEFAULT 0.0,
        is_favorite INTEGER DEFAULT 0
      )
    ''');

    // Favorites table (user ↔ hotel many-to-many)
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        hotel_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
        UNIQUE(user_id, hotel_id)
      )
    ''');

    // Bookings table
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hotel_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        check_in TEXT NOT NULL,
        check_out TEXT NOT NULL,
        adults INTEGER NOT NULL,
        children INTEGER DEFAULT 0,
        room_type TEXT NOT NULL,
        price_per_night REAL NOT NULL,
        total_price REAL NOT NULL,
        status TEXT NOT NULL,
        booking_reference TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Reviews table
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hotel_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        rating REAL NOT NULL,
        comment TEXT NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Seed data
    await _seedHotels(db);
    await _seedReviews(db);
    await _seedDemoUser(db);
  }

  // ─── Seed Data ────────────────────────────────────────────────────────────

  Future<void> _seedHotels(Database db) async {
    final hotels = _getSeedHotels();
    for (final hotel in hotels) {
      await db.insert('hotels', hotel.toMap());
    }
  }

  Future<void> _seedDemoUser(Database db) async {
    // Insert demo user (skip if already exists)
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: ['demo@stayease.com'],
    );
    if (existing.isEmpty) {
      await db.insert('users', {
        'name': 'Demo User',
        'email': 'demo@stayease.com',
        'password': 'demo123',
        'avatar': '',
        'phone': '+1 555 0100',
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> _seedReviews(Database db) async {
    final reviews = [
      {'hotel_id': 1, 'user_id': 0, 'rating': 5.0, 'comment': 'Absolutely stunning property. The views are breathtaking and the staff was impeccable.', 'date': '2024-11-15T10:30:00.000Z'},
      {'hotel_id': 1, 'user_id': 0, 'rating': 4.5, 'comment': 'Loved every moment. The spa facilities are world-class and the food was delicious.', 'date': '2024-10-20T14:00:00.000Z'},
      {'hotel_id': 2, 'user_id': 0, 'rating': 4.0, 'comment': 'Great location right on the beach. The rooms were clean and modern.', 'date': '2024-09-05T09:00:00.000Z'},
      {'hotel_id': 3, 'user_id': 0, 'rating': 4.8, 'comment': 'The rooftop pool and city views are incredible. Perfect for a romantic getaway.', 'date': '2024-12-01T16:00:00.000Z'},
    ];
    for (final review in reviews) {
      await db.insert('reviews', review);
    }
  }

  List<Hotel> _getSeedHotels() {
    const imgs = AppConstants.sampleHotelImages;
    return [
      Hotel(
        name: 'The Royal Azure Palace',
        location: 'Santorini',
        country: 'Greece',
        stars: 5,
        pricePerNight: 450.0,
        images: imgs[0],
        amenities: ['Free WiFi', 'Swimming Pool', 'Spa', 'Restaurant', 'Bar', 'Sea View', 'Balcony', 'Gym', 'Concierge', 'Room Service'],
        rating: 4.9,
        reviewsCount: 312,
        description: 'Perched on the cliffs of Santorini, The Royal Azure Palace offers an unparalleled luxury experience with stunning caldera views. Each suite is individually designed with traditional Cycladic architecture, private plunge pools, and world-class amenities. Our Michelin-starred restaurant serves exquisite Mediterranean cuisine, while the infinity pool seems to merge seamlessly with the Aegean Sea.',
        category: 'Luxury',
        latitude: 36.4618,
        longitude: 25.3753,
      ),
      Hotel(
        name: 'Maldives Pearl Resort & Spa',
        location: 'Maafushi',
        country: 'Maldives',
        stars: 5,
        pricePerNight: 680.0,
        images: imgs[1],
        amenities: ['Free WiFi', 'Swimming Pool', 'Spa', 'Restaurant', 'Bar', 'Jacuzzi', 'Airport Shuttle', 'Water Sports', 'Diving Center', 'Beach Access'],
        rating: 4.8,
        reviewsCount: 246,
        description: 'Nestled in the heart of the Indian Ocean, Maldives Pearl Resort features overwater bungalows with glass-floor panels revealing the crystal-clear lagoon beneath. Wake up to the sound of gentle waves and snorkel directly from your private deck. The resort\'s coral reef is one of the most vibrant in the Maldives, teeming with marine life.',
        category: 'Beach',
        latitude: 3.9362,
        longitude: 73.5340,
      ),
      Hotel(
        name: 'Urban Skyline Boutique Hotel',
        location: 'New York City',
        country: 'United States',
        stars: 4,
        pricePerNight: 320.0,
        images: imgs[2],
        amenities: ['Free WiFi', 'Gym', 'Restaurant', 'Bar', 'Concierge', 'Business Center', 'Room Service', 'Laundry', 'Air Conditioning'],
        rating: 4.6,
        reviewsCount: 891,
        description: 'Located in the heart of Manhattan, Urban Skyline Boutique Hotel offers spectacular views of the New York City skyline from its rooftop terrace. The hotel seamlessly blends modern design with urban luxury, featuring rooms with floor-to-ceiling windows, curated art collections, and a celebrated rooftop bar.',
        category: 'City',
        latitude: 40.7128,
        longitude: -74.0060,
      ),
      Hotel(
        name: 'Alpine Chalet Luxury Lodge',
        location: 'Zermatt',
        country: 'Switzerland',
        stars: 5,
        pricePerNight: 580.0,
        images: imgs[3],
        amenities: ['Free WiFi', 'Spa', 'Restaurant', 'Bar', 'Ski-in/Ski-out', 'Fireplace', 'Sauna', 'Gym', 'Heated Pool', 'Balcony'],
        rating: 4.9,
        reviewsCount: 178,
        description: 'At the foot of the Matterhorn, Alpine Chalet Luxury Lodge offers an exclusive mountain sanctuary. Traditional Swiss chalet architecture meets contemporary Alpine luxury, with panoramic views of snow-capped peaks from every window. The celebrated wellness spa features authentic Alpine treatments, while the gourmet restaurant showcases the finest Swiss cuisine.',
        category: 'Mountain',
        latitude: 46.0207,
        longitude: 7.7491,
      ),
      Hotel(
        name: 'Bali Serenity Eco Resort',
        location: 'Ubud',
        country: 'Indonesia',
        stars: 4,
        pricePerNight: 195.0,
        images: imgs[4],
        amenities: ['Free WiFi', 'Swimming Pool', 'Spa', 'Restaurant', 'Yoga Studio', 'Meditation Center', 'Cooking Classes', 'Garden', 'Bicycle Rental'],
        rating: 4.7,
        reviewsCount: 534,
        description: 'Surrounded by verdant rice terraces and lush jungle, Bali Serenity Eco Resort is a haven of tranquility in the cultural heart of Bali. Infinity pools overlooking the jungle canopy, private villa pools, and an exceptional spa offering traditional Balinese treatments make this an ideal retreat for wellness seekers.',
        category: 'Spa',
        latitude: -8.5069,
        longitude: 115.2625,
      ),
      Hotel(
        name: 'Parisian Grand Hôtel Lumière',
        location: 'Paris',
        country: 'France',
        stars: 5,
        pricePerNight: 520.0,
        images: imgs[5],
        amenities: ['Free WiFi', 'Restaurant', 'Bar', 'Spa', 'Gym', 'Concierge', 'Room Service', 'Valet Parking', 'Business Center', 'Laundry'],
        rating: 4.8,
        reviewsCount: 1247,
        description: 'An iconic landmark of Parisian elegance, Grand Hôtel Lumière has welcomed royalty, artists, and luminaries for over a century. The hotel\'s Haussmann-era façade conceals breathtakingly opulent interiors adorned with gilded moldings, crystal chandeliers, and silk drapes. Its rooftop terrace offers unobstructed views of the Eiffel Tower.',
        category: 'Historic',
        latitude: 48.8566,
        longitude: 2.3522,
      ),
      Hotel(
        name: 'Dubai Marina Pinnacle Hotel',
        location: 'Dubai Marina',
        country: 'UAE',
        stars: 5,
        pricePerNight: 750.0,
        images: imgs[6],
        amenities: ['Free WiFi', 'Swimming Pool', 'Spa', 'Multiple Restaurants', 'Bar', 'Beach Access', 'Water Sports', 'Kids Club', 'Gym', 'Private Beach'],
        rating: 4.7,
        reviewsCount: 423,
        description: 'Rising 85 floors above Dubai Marina, Dubai Marina Pinnacle Hotel redefines urban luxury. The infinity pool on level 72 offers staggering views of the Arabian Gulf, while the private beach provides a serene escape. Six world-class restaurants, an underwater-themed aquarium bar, and a sky-high wellness spa complete this extraordinary destination.',
        category: 'Luxury',
        latitude: 25.0805,
        longitude: 55.1403,
      ),
      Hotel(
        name: 'Tokyo Zen Garden Inn',
        location: 'Shinjuku',
        country: 'Japan',
        stars: 4,
        pricePerNight: 280.0,
        images: imgs[7],
        amenities: ['Free WiFi', 'Restaurant', 'Bar', 'Onsen', 'Gym', 'Concierge', 'Business Center', 'Laundry', 'Air Conditioning'],
        rating: 4.6,
        reviewsCount: 689,
        description: 'In the heart of Shinjuku, Tokyo Zen Garden Inn beautifully blends traditional Japanese hospitality with modern convenience. The rooftop onsen offers views of Mount Fuji on clear days, while the minimalist rooms feature tatami flooring, shoji screens, and futon bedding. The in-house kaiseki restaurant serves meticulously crafted seasonal menus.',
        category: 'City',
        latitude: 35.6938,
        longitude: 139.7034,
      ),
      Hotel(
        name: 'Mediterranean Cove Retreat',
        location: 'Amalfi Coast',
        country: 'Italy',
        stars: 4,
        pricePerNight: 395.0,
        images: imgs[8],
        amenities: ['Free WiFi', 'Swimming Pool', 'Restaurant', 'Bar', 'Sea View', 'Terrace', 'Boat Tours', 'Cooking Classes', 'Spa'],
        rating: 4.8,
        reviewsCount: 356,
        description: 'Carved into the dramatic cliffs of the Amalfi Coast, Mediterranean Cove Retreat is a breathtaking hideaway accessible only by private boat or cliff-side elevator. Ancient stone architecture has been lovingly transformed into luxurious suites, each with a private terrace overlooking the cobalt-blue Tyrrhenian Sea.',
        category: 'Beach',
        latitude: 40.6343,
        longitude: 14.6026,
      ),
      Hotel(
        name: 'Amazon Treehouse Lodge',
        location: 'Manaus',
        country: 'Brazil',
        stars: 3,
        pricePerNight: 145.0,
        images: imgs[9],
        amenities: ['Free WiFi', 'Restaurant', 'Bar', 'Guided Tours', 'Wildlife Watching', 'Kayaking', 'Swimming', 'Hammocks'],
        rating: 4.5,
        reviewsCount: 213,
        description: 'Deep in the heart of the Amazon rainforest, Amazon Treehouse Lodge offers a truly extraordinary and eco-conscious experience. Sleep high in the forest canopy in beautifully crafted wooden treehouses, wake to the symphony of the jungle, and explore the world\'s most biodiverse ecosystem with expert naturalist guides.',
        category: 'Budget',
        latitude: -3.1190,
        longitude: -60.0217,
      ),
    ];
  }

  // ─── User CRUD ────────────────────────────────────────────────────────────

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return maps.isEmpty ? null : User.fromMap(maps.first);
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : User.fromMap(maps.first);
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ─── Hotel CRUD ───────────────────────────────────────────────────────────

  Future<List<Hotel>> getAllHotels() async {
    final db = await database;
    final maps = await db.query('hotels', orderBy: 'rating DESC');
    return maps.map((m) => Hotel.fromMap(m)).toList();
  }

  Future<Hotel?> getHotelById(int id) async {
    final db = await database;
    final maps = await db.query(
      'hotels',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Hotel.fromMap(maps.first);
  }

  Future<List<Hotel>> searchHotels({
    String? query,
    String? category,
    int? minStars,
    int? maxStars,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
  }) async {
    final db = await database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (query != null && query.isNotEmpty) {
      conditions.add('(name LIKE ? OR location LIKE ? OR country LIKE ?)');
      final q = '%$query%';
      args.addAll([q, q, q]);
    }
    if (category != null && category != 'All') {
      conditions.add('category = ?');
      args.add(category);
    }
    if (minStars != null) {
      conditions.add('stars >= ?');
      args.add(minStars);
    }
    if (maxStars != null) {
      conditions.add('stars <= ?');
      args.add(maxStars);
    }
    if (minPrice != null) {
      conditions.add('price_per_night >= ?');
      args.add(minPrice);
    }
    if (maxPrice != null) {
      conditions.add('price_per_night <= ?');
      args.add(maxPrice);
    }

    final where = conditions.isEmpty ? null : conditions.join(' AND ');
    String orderBy;
    switch (sortBy) {
      case 'Price: Low to High':  orderBy = 'price_per_night ASC'; break;
      case 'Price: High to Low':  orderBy = 'price_per_night DESC'; break;
      case 'Rating: Highest':     orderBy = 'rating DESC'; break;
      case 'Most Popular':        orderBy = 'reviews_count DESC'; break;
      default:                    orderBy = 'rating DESC';
    }

    final maps = await db.query(
      'hotels',
      where: where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: orderBy,
    );
    return maps.map((m) => Hotel.fromMap(m)).toList();
  }

  Future<List<Hotel>> getFeaturedHotels({int limit = 5}) async {
    final db = await database;
    final maps = await db.query(
      'hotels',
      where: 'stars >= 4',
      orderBy: 'rating DESC',
      limit: limit,
    );
    return maps.map((m) => Hotel.fromMap(m)).toList();
  }

  // ─── Favorites ─────────────────────────────────────────────────────────────

  Future<void> addFavorite(int userId, int hotelId) async {
    final db = await database;
    await db.insert(
      'favorites',
      {
        'user_id': userId,
        'hotel_id': hotelId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(int userId, int hotelId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'user_id = ? AND hotel_id = ?',
      whereArgs: [userId, hotelId],
    );
  }

  Future<bool> isFavorite(int userId, int hotelId) async {
    final db = await database;
    final maps = await db.query(
      'favorites',
      where: 'user_id = ? AND hotel_id = ?',
      whereArgs: [userId, hotelId],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  Future<List<Hotel>> getFavoriteHotels(int userId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT h.* FROM hotels h
      INNER JOIN favorites f ON h.id = f.hotel_id
      WHERE f.user_id = ?
      ORDER BY f.created_at DESC
    ''', [userId]);
    return maps.map((m) {
      final hotel = Hotel.fromMap(m);
      return hotel.copyWith(isFavorite: true);
    }).toList();
  }

  Future<Set<int>> getFavoriteHotelIds(int userId) async {
    final db = await database;
    final maps = await db.query(
      'favorites',
      columns: ['hotel_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return maps.map((m) => m['hotel_id'] as int).toSet();
  }

  // ─── Bookings CRUD ────────────────────────────────────────────────────────

  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return await db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getBookingsByUser(int userId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT b.*,
             h.name AS hotel_name,
             h.images AS hotel_image,
             h.location AS hotel_location
      FROM bookings b
      INNER JOIN hotels h ON b.hotel_id = h.id
      WHERE b.user_id = ?
      ORDER BY b.created_at DESC
    ''', [userId]);

    return maps.map((m) {
      // Parse hotel_image from JSON array and extract first URL
      String? imageUrl;
      final rawImage = m['hotel_image'] as String?;
      if (rawImage != null) {
        try {
          final imgs = List<String>.from(jsonDecode(rawImage));
          imageUrl = imgs.isNotEmpty ? imgs[0] : null;
        } catch (_) {
          imageUrl = rawImage;
        }
      }
      final map = Map<String, dynamic>.from(m);
      map['hotel_image'] = imageUrl;
      return Booking.fromMap(map);
    }).toList();
  }

  Future<int> updateBookingStatus(int bookingId, String status) async {
    final db = await database;
    return await db.update(
      'bookings',
      {'status': status},
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }

  Future<int> cancelBooking(int bookingId) async {
    return await updateBookingStatus(bookingId, 'Cancelled');
  }

  Future<Map<String, int>> getBookingStats(int userId) async {
    final db = await database;
    final all = await db.query(
      'bookings',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final stats = <String, int>{
      'total': all.length,
      'upcoming': 0,
      'past': 0,
      'cancelled': 0,
    };
    for (final b in all) {
      final status = b['status'] as String;
      final checkOut = DateTime.parse(b['check_out'] as String);
      if (status == 'Cancelled') {
        stats['cancelled'] = (stats['cancelled'] ?? 0) + 1;
      } else if (checkOut.isBefore(DateTime.now())) {
        stats['past'] = (stats['past'] ?? 0) + 1;
      } else {
        stats['upcoming'] = (stats['upcoming'] ?? 0) + 1;
      }
    }
    return stats;
  }

  // ─── Reviews ──────────────────────────────────────────────────────────────

  Future<List<Review>> getReviewsByHotel(int hotelId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT r.*,
             u.name AS user_name,
             u.avatar AS user_avatar
      FROM reviews r
      LEFT JOIN users u ON r.user_id = u.id
      WHERE r.hotel_id = ?
      ORDER BY r.date DESC
    ''', [hotelId]);
    return maps.map((m) => Review.fromMap(m)).toList();
  }

  Future<int> insertReview(Review review) async {
    final db = await database;
    return await db.insert('reviews', review.toMap());
  }

  // ─── Utility ──────────────────────────────────────────────────────────────

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

