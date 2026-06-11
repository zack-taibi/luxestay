import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/database_service.dart';

/// ProfileController — Manages user profile state and updates
class ProfileController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  User? _user;
  bool _isLoading = false;
  bool _isEditing = false;
  String? _error;
  String? _successMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isEditing => _isEditing;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // ─── Load profile ──────────────────────────────────────────────────────────

  void loadUser(User user) {
    _user = user;
    notifyListeners();
  }

  Future<void> refreshUser(int userId) async {
    try {
      final user = await _db.getUserById(userId);
      if (user != null) {
        _user = user;
        notifyListeners();
      }
    } catch (_) {}
  }

  // ─── Edit mode ─────────────────────────────────────────────────────────────

  void startEditing() {
    _isEditing = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  void cancelEditing() {
    _isEditing = false;
    _error = null;
    notifyListeners();
  }

  // ─── Update profile ────────────────────────────────────────────────────────

  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    if (_user == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = _user!.copyWith(
        name: name.trim(),
        phone: phone.trim(),
      );
      await _db.updateUser(updated);
      _user = updated;
      _isEditing = false;
      _successMessage = 'Profile updated successfully!';
      notifyListeners();

      // Clear success after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        _successMessage = null;
        notifyListeners();
      });
      return true;
    } catch (e) {
      _error = 'Failed to update profile. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}

