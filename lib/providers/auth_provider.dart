import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_service.dart';
import '../services/supabase_service.dart';

/// Manages authentication state across the app.
///
/// Listens to Supabase auth state changes and exposes reactive auth status
/// so that widgets can rebuild when the user logs in or out.
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _listenToAuthChanges();
  }

  final AuthService _authService = AuthService.instance;

  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;
  User? _user;

  // ── Getters ───────────────────────────────────────────────────────────────

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  User? get user => _user;

  /// Display name extracted from user metadata, falling back to email.
  String get displayName {
    final meta = _user?.userMetadata;
    return meta?['full_name'] as String? ??
        _user?.email?.split('@').first ??
        'User';
  }

  // ── Auth State Listener ───────────────────────────────────────────────────

  void _listenToAuthChanges() {
    _user = SupabaseService.instance.currentUser;
    _isAuthenticated = _user != null;

    SupabaseService.instance.auth.onAuthStateChange.listen((data) {
      _user = data.session?.user;
      _isAuthenticated = _user != null;
      notifyListeners();
    });
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  /// Attempts to sign up with [email], [password], and optional [fullName].
  Future<bool> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final error = await _authService.signUp(
      email: email,
      password: password,
      fullName: fullName,
    );

    _setLoading(false);

    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }

    // Force sign out immediately so the user must log in manually,
    // as requested by the user flow requirements.
    await _authService.signOut();

    return true;
  }

  /// Attempts to sign in with [email] and [password].
  Future<bool> signIn({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;

    final error = await _authService.signIn(email: email, password: password);

    _setLoading(false);

    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    return true;
  }

  /// Signs the user out and clears state.
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _isAuthenticated = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clears the current error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
