import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../services/local_storage_service.dart';

/// AuthController — Handles authentication state and logic
class AuthController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final LocalStorageService _storage = LocalStorageService.instance;

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  // ─── Initialize — restore session ─────────────────────────────────────────

  Future<bool> initSession() async {
    final loggedIn = await _storage.isLoggedIn();
    if (!loggedIn) return false;

    final userId = await _storage.getCurrentUserId();
    if (userId == null) return false;

    final user = await _db.getUserById(userId);
    if (user == null) {
      await _storage.clearSession();
      return false;
    }

    _currentUser = user;
    notifyListeners();
    return true;
  }

  // ─── Login ─────────────────────────────────────────────────────────────────

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _db.getUserByEmail(email.trim().toLowerCase());

      if (user == null) {
        _error = 'No account found with this email. Please register first.';
        return false;
      }

      if (user.password != password) {
        _error = 'Incorrect password. Please try again.';
        return false;
      }

      _currentUser = user;
      await _storage.setLoggedIn(true);
      await _storage.setCurrentUserId(user.id!);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'An error occurred. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Register ──────────────────────────────────────────────────────────────

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    _setLoading(true);
    _error = null;

    try {
      // Check if email already exists
      final existing = await _db.getUserByEmail(email.trim().toLowerCase());
      if (existing != null) {
        _error = 'An account with this email already exists. Please log in.';
        return false;
      }

      final newUser = User(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: password,
        phone: phone.trim(),
        avatar: '',
      );

      final id = await _db.insertUser(newUser);
      _currentUser = newUser.copyWith(id: id);

      await _storage.setLoggedIn(true);
      await _storage.setCurrentUserId(id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Registration failed. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _storage.clearSession();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // ─── Update Profile ────────────────────────────────────────────────────────

  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    if (_currentUser == null) return false;
    _setLoading(true);

    try {
      final updated = _currentUser!.copyWith(
        name: name.trim(),
        phone: phone.trim(),
      );
      await _db.updateUser(updated);
      _currentUser = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update profile.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Private Helpers ───────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

