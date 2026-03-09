import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';

/// Handles all authentication operations via Supabase GoTrue.
///
/// Wraps Supabase auth calls with clean error handling so that callers
/// receive descriptive error messages instead of raw exceptions.
class AuthService {
  AuthService._();

  static final AuthService _instance = AuthService._();
  static AuthService get instance => _instance;

  final _auth = SupabaseService.instance.auth;

  /// The currently signed-in user, or `null`.
  User? get currentUser => _auth.currentUser;

  /// Registers a new user with [email] and [password].
  ///
  /// Returns `null` on success, or an error message string on failure.
  Future<String?> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      await _auth.signUp(
        email: email,
        password: password,
        data: fullName != null ? {'full_name': fullName} : null,
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Signs in a user with [email] and [password].
  ///
  /// Returns `null` on success, or an error message string on failure.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
