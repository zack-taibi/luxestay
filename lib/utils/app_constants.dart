/// AppConstants — Route names, categories, amenities, and seed data config
class AppConstants {
  AppConstants._();

  // ─── App Info ─────────────────────────────────────────────────────────────
  static const String appName = 'StayEase';
  static const String appTagline = 'Your Premium Hotel Partner';
  static const String appVersion = '1.0.0';

  // ─── Routes ───────────────────────────────────────────────────────────────
  static const String routeSplash          = '/';
  static const String routeAuth            = '/auth';
  static const String routeHome            = '/home';
  static const String routeHotelList       = '/hotels';
  static const String routeHotelDetail     = '/hotel-detail';
  static const String routeBookingForm     = '/booking-form';
  static const String routeBookingConfirm  = '/booking-confirm';
  static const String routeMyBookings      = '/my-bookings';
  static const String routeFavorites       = '/favorites';
  static const String routeProfile         = '/profile';

  // ─── SharedPreferences Keys ───────────────────────────────────────────────
  static const String keyIsLoggedIn   = 'is_logged_in';
  static const String keyCurrentUser  = 'current_user_id';
  static const String keyIsFirstLaunch = 'is_first_launch';

  // ─── Categories ───────────────────────────────────────────────────────────
  static const List<Map<String, String>> categories = [
    {'label': 'All',      'emoji': '🌍'},
    {'label': 'Beach',    'emoji': '🏖️'},
    {'label': 'City',     'emoji': '🏙️'},
    {'label': 'Mountain', 'emoji': '⛰️'},
    {'label': 'Luxury',   'emoji': '💎'},
    {'label': 'Budget',   'emoji': '💰'},
    {'label': 'Family',   'emoji': '👨‍👩‍👧'},
    {'label': 'Spa',      'emoji': '🧖'},
    {'label': 'Historic', 'emoji': '🏰'},
  ];

  // ─── Amenities ────────────────────────────────────────────────────────────
  static const List<String> amenities = [
    'Free WiFi', 'Swimming Pool', 'Gym', 'Spa', 'Restaurant',
    'Bar', 'Parking', 'Pet Friendly', 'Air Conditioning', 'Room Service',
    'Concierge', 'Business Center', 'Kids Club', 'Laundry', 'Airport Shuttle',
    'Non-Smoking', 'Sea View', 'Balcony', 'Jacuzzi', 'Tennis Court',
  ];

  // ─── Room Types ───────────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> roomTypes = [
    {'type': 'Standard',  'multiplier': 1.0,   'icon': '🛏️'},
    {'type': 'Deluxe',    'multiplier': 1.5,   'icon': '🛏️✨'},
    {'type': 'Suite',     'multiplier': 2.5,   'icon': '👑'},
    {'type': 'Junior Suite', 'multiplier': 2.0, 'icon': '🏰'},
    {'type': 'Penthouse', 'multiplier': 4.0,   'icon': '🌟'},
  ];

  // ─── Booking Status ───────────────────────────────────────────────────────
  static const String statusConfirmed  = 'Confirmed';
  static const String statusPending    = 'Pending';
  static const String statusCancelled  = 'Cancelled';
  static const String statusCompleted  = 'Completed';

  // ─── Sort Options ─────────────────────────────────────────────────────────
  static const List<String> sortOptions = [
    'Price: Low to High',
    'Price: High to Low',
    'Rating: Highest',
    'Most Popular',
    'Newest',
  ];

  // ─── Sample Hotel Images (Unsplash) ───────────────────────────────────────
  static const List<List<String>> sampleHotelImages = [
    [
      'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800',
      'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800',
      'https://images.unsplash.com/photo-1560347876-aeef00ee58a1?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800',
      'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800',
      'https://images.unsplash.com/photo-1549294413-26f195200c16?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800',
      'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1496417263034-38ec4f0b665a?w=800',
      'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800',
      'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1455587734955-081b22074882?w=800',
      'https://images.unsplash.com/photo-1537742122301-399f37da4b93?w=800',
      'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1549638441-b787d2e11f14?w=800',
      'https://images.unsplash.com/photo-1486325212027-8081e485255e?w=800',
      'https://images.unsplash.com/photo-1530521954074-e64f6810b32d?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1560449752-3fd4bdbe5a0a?w=800',
      'https://images.unsplash.com/photo-1592229505726-ca121723b8ef?w=800',
      'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1498503182468-3b51cbb6cb24?w=800',
      'https://images.unsplash.com/photo-1519974719765-e6559eac2575?w=800',
      'https://images.unsplash.com/photo-1525439514076-62760783ad6b?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1467987506553-8f3916508521?w=800',
      'https://images.unsplash.com/photo-1516912481808-3406841bd33c?w=800',
      'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
    ],
    [
      'https://images.unsplash.com/photo-1522798514-97ceb8c4f1c8?w=800',
      'https://images.unsplash.com/photo-1470753937643-efeb931202a9?w=800',
      'https://images.unsplash.com/photo-1461763037898-54e11a1e7e64?w=800',
    ],
  ];

  // ─── Avatar placeholder ───────────────────────────────────────────────────
  static const String defaultAvatar = 'https://api.dicebear.com/7.x/avataaars/png?seed=stayease';
}

