import 'package:supabase_flutter/supabase_flutter.dart';

/// The server copy of one account's weekly menu: a row of `weekly_menus`
/// (see supabase/migrations/20261212161240_weekly_menus.sql).
///
/// An interface so the sync can be tested without a server.
abstract class WeeklyMenuRemote {
  /// The stored menu and the server's version of it, or null when this
  /// account has never saved one.
  Future<({Map<String, dynamic> menu, String version})?> fetch(String userId);

  /// Stores [menu] for [userId], replacing what was there, and returns the
  /// server's new version.
  Future<String> push(String userId, Map<String, dynamic> menu);
}

class SupabaseWeeklyMenuRemote implements WeeklyMenuRemote {
  SupabaseWeeklyMenuRemote(this._client);

  final SupabaseClient _client;

  @override
  Future<({Map<String, dynamic> menu, String version})?> fetch(
    String userId,
  ) async {
    final row = await _client
        .from('weekly_menus')
        .select('menu, updated_at')
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) return null;
    return (
      menu: Map<String, dynamic>.from(row['menu'] as Map),
      version: row['updated_at'] as String,
    );
  }

  @override
  Future<String> push(String userId, Map<String, dynamic> menu) async {
    final row = await _client
        .from('weekly_menus')
        .upsert({'user_id': userId, 'menu': menu}, onConflict: 'user_id')
        .select('updated_at')
        .single();
    return row['updated_at'] as String;
  }
}
