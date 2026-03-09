import 'package:supabase_flutter/supabase_flutter.dart';

/// Singleton wrapper around the Supabase client.
///
/// Provides convenient access to the Supabase client instance and shortcuts
/// for commonly used sub-clients (auth, database).
class SupabaseService {
  SupabaseService._();

  static final SupabaseService _instance = SupabaseService._();

  /// Returns the singleton instance.
  static SupabaseService get instance => _instance;

  /// The underlying Supabase client.
  SupabaseClient get client => Supabase.instance.client;

  /// Shortcut to the GoTrue auth client.
  GoTrueClient get auth => client.auth;

  /// Shortcut to query the `tasks` table.
  SupabaseQueryBuilder get tasksTable => client.from('tasks');

  /// Returns the currently authenticated user, or `null`.
  User? get currentUser => auth.currentUser;

  /// Whether a user is currently signed in.
  bool get isAuthenticated => currentUser != null;
}
