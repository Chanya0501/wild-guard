/// Supabase project credentials.
///
/// Override at build time (recommended for open repos):
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://asaeywzurvhawmytnzzj.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFzYWV5d3p1cnZoYXdteXRuenpqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzEzMTY4NzUsImV4cCI6MjA4Njg5Mjg3NX0.KlysgtDncWRs5XF2_7TL-DIWyRvqXTqzSSkPHBW_YBI',
  );

  /// Deep link for email confirm, magic link, and password recovery (PKCE).
  /// Add this exact URL under Supabase Dashboard → Authentication → URL Configuration → Redirect URLs.
  static const String authRedirectUri = String.fromEnvironment(
    'AUTH_REDIRECT_URI',
    defaultValue: 'wildguard://auth/callback',
  );
}
