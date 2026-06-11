import 'package:flutter/foundation.dart';
import '../models/hotel.dart';
import '../services/database_service.dart';

/// FavoritesController — Manages the user's favorite hotels
class FavoritesController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Hotel> _favorites = [];
  Set<int> _favoriteIds = {};
  bool _isLoading = false;
  String? _error;

  List<Hotel> get favorites => _favorites;
  Set<int> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasFavorites => _favorites.isNotEmpty;

  bool isFavorite(int hotelId) => _favoriteIds.contains(hotelId);

  // ─── Load favorites ────────────────────────────────────────────────────────

  Future<void> loadFavorites(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favorites = await _db.getFavoriteHotels(userId);
      _favoriteIds = _favorites.map((h) => h.id!).toSet();
    } catch (e) {
      _error = 'Failed to load favorites.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavoriteIds(int userId) async {
    try {
      _favoriteIds = await _db.getFavoriteHotelIds(userId);
      notifyListeners();
    } catch (e) {
      // Silently fail — not critical
    }
  }

  // ─── Toggle favorite ───────────────────────────────────────────────────────

  Future<bool> toggleFavorite(int userId, Hotel hotel) async {
    final hotelId = hotel.id!;
    final wasF = isFavorite(hotelId);

    // Optimistic update
    if (wasF) {
      _favoriteIds.remove(hotelId);
      _favorites.removeWhere((h) => h.id == hotelId);
    } else {
      _favoriteIds.add(hotelId);
      _favorites.insert(0, hotel.copyWith(isFavorite: true));
    }
    notifyListeners();

    // Persist
    try {
      if (wasF) {
        await _db.removeFavorite(userId, hotelId);
      } else {
        await _db.addFavorite(userId, hotelId);
      }
      return !wasF;
    } catch (e) {
      // Rollback on error
      if (wasF) {
        _favoriteIds.add(hotelId);
        _favorites.insert(0, hotel.copyWith(isFavorite: true));
      } else {
        _favoriteIds.remove(hotelId);
        _favorites.removeWhere((h) => h.id == hotelId);
      }
      notifyListeners();
      return wasF;
    }
  }

  // ─── Remove directly (from favorites screen) ───────────────────────────────

  Future<void> removeFavorite(int userId, int hotelId) async {
    _favoriteIds.remove(hotelId);
    _favorites.removeWhere((h) => h.id == hotelId);
    notifyListeners();

    try {
      await _db.removeFavorite(userId, hotelId);
    } catch (e) {
      // Re-fetch to correct state
      await loadFavorites(userId);
    }
  }
}

