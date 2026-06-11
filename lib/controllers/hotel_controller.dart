import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show RangeValues;
import '../models/hotel.dart';
import '../models/review.dart';
import '../services/database_service.dart';

/// HotelController — Manages hotel list, search, filter, and detail state
class HotelController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Hotel> _hotels = [];
  List<Hotel> _featuredHotels = [];
  List<Review> _reviews = [];
  Hotel? _selectedHotel;

  bool _isLoading = false;
  bool _isFeaturedLoading = false;
  String? _error;

  // ─── Filter state ──────────────────────────────────────────────────────────
  String _searchQuery = '';
  String _selectedCategory = 'All';
  RangeValues _priceRange = const RangeValues(0, 1000);
  int _minStars = 1;
  int _maxStars = 5;
  String _sortBy = 'Rating: Highest';

  // ─── Getters ───────────────────────────────────────────────────────────────
  List<Hotel> get hotels => _hotels;
  List<Hotel> get featuredHotels => _featuredHotels;
  List<Review> get reviews => _reviews;
  Hotel? get selectedHotel => _selectedHotel;
  bool get isLoading => _isLoading;
  bool get isFeaturedLoading => _isFeaturedLoading;
  String? get error => _error;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  RangeValues get priceRange => _priceRange;
  int get minStars => _minStars;
  int get maxStars => _maxStars;
  String get sortBy => _sortBy;

  // ─── Load Hotels ───────────────────────────────────────────────────────────

  Future<void> loadHotels() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _hotels = await _db.searchHotels(
        query: _searchQuery.isEmpty ? null : _searchQuery,
        category: _selectedCategory,
        minStars: _minStars,
        maxStars: _maxStars,
        minPrice: _priceRange.start,
        maxPrice: _priceRange.end > 999 ? null : _priceRange.end,
        sortBy: _sortBy,
      );
    } catch (e) {
      _error = 'Failed to load hotels. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFeaturedHotels() async {
    _isFeaturedLoading = true;
    notifyListeners();
    try {
      _featuredHotels = await _db.getFeaturedHotels(limit: 6);
    } catch (e) {
      _featuredHotels = [];
    } finally {
      _isFeaturedLoading = false;
      notifyListeners();
    }
  }

  // ─── Hotel Detail ──────────────────────────────────────────────────────────

  Future<void> loadHotelDetail(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _selectedHotel = await _db.getHotelById(hotelId);
      _reviews = await _db.getReviewsByHotel(hotelId);
    } catch (e) {
      _error = 'Failed to load hotel details.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Favorite Toggle ───────────────────────────────────────────────────────

  void updateHotelFavoriteStatus(int hotelId, bool isFavorite) {
    // Update in hotel list
    for (int i = 0; i < _hotels.length; i++) {
      if (_hotels[i].id == hotelId) {
        _hotels[i] = _hotels[i].copyWith(isFavorite: isFavorite);
        break;
      }
    }
    // Update in featured list
    for (int i = 0; i < _featuredHotels.length; i++) {
      if (_featuredHotels[i].id == hotelId) {
        _featuredHotels[i] = _featuredHotels[i].copyWith(isFavorite: isFavorite);
        break;
      }
    }
    // Update selected hotel
    if (_selectedHotel?.id == hotelId) {
      _selectedHotel = _selectedHotel!.copyWith(isFavorite: isFavorite);
    }
    notifyListeners();
  }

  // ─── Search & Filter ───────────────────────────────────────────────────────

  void updateSearch(String query) {
    _searchQuery = query;
    loadHotels();
  }

  void updateCategory(String category) {
    _selectedCategory = category;
    loadHotels();
  }

  void updatePriceRange(RangeValues range) {
    _priceRange = range;
    notifyListeners();
  }

  void updateStarFilter(int min, int max) {
    _minStars = min;
    _maxStars = max;
    notifyListeners();
  }

  void updateSortBy(String sort) {
    _sortBy = sort;
    loadHotels();
  }

  void applyFilters() {
    loadHotels();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _priceRange = const RangeValues(0, 1000);
    _minStars = 1;
    _maxStars = 5;
    _sortBy = 'Rating: Highest';
    loadHotels();
  }

  void clearSelectedHotel() {
    _selectedHotel = null;
    _reviews = [];
  }

  // ─── Mark favorites from a set of IDs ─────────────────────────────────────

  void applyFavoriteIds(Set<int> favoriteIds) {
    _hotels = _hotels.map((h) {
      return h.copyWith(isFavorite: favoriteIds.contains(h.id));
    }).toList();
    _featuredHotels = _featuredHotels.map((h) {
      return h.copyWith(isFavorite: favoriteIds.contains(h.id));
    }).toList();
    notifyListeners();
  }
}

