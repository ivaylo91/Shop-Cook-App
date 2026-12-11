/// Supabase project config, read at build time from `.env` (git-ignored).
///
/// Pass it to every run and build:
///
///     flutter run --dart-define-from-file=.env
///     flutter build appbundle --release --dart-define-from-file=.env
///
/// `.env.example` lists the keys. The anon/publishable key is safe to ship in
/// the client — it only grants access allowed by the project's RLS policies
/// and the `search-recipes` Edge Function, which reads its real secrets
/// (YouTube / web search API keys) server-side.
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Stops at startup with a message saying what is missing, rather than
  /// letting Supabase fail later with an unhelpful error from an empty URL.
  static void ensureConfigured() {
    if (url.isEmpty || publishableKey.isEmpty) {
      throw StateError(
        'Supabase is not configured. Build with '
        '--dart-define-from-file=.env (see .env.example).',
      );
    }
  }
}
