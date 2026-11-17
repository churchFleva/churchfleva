/// Build-time configuration.
///
/// Values can be overridden per build with `--dart-define`, for example:
///
///     flutter run --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///                 --dart-define=SUPABASE_ANON_KEY=...
///
/// The defaults point at the production Supabase project. The anon key is a
/// public client key (access is enforced by row level security), so it is
/// safe to ship in the app.
abstract final class AppConfig {
  static const String appName = 'churchFLeva';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://edlxxgmatjwanoilwtvh.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVkbHh4Z21hdGp3YW5vaWx3dHZoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkxMzkxNjcsImV4cCI6MjA5NDcxNTE2N30.mHZMS4BnYJH4a0AxAfvqIVAIU1yqZcoHbpjhOnIci-0',
  );
}

/// Images bundled with the app (see `assets/images/`).
abstract final class AppImages {
  static const String splashLogo = 'assets/images/splash_logo.jpeg';
  static const String churchLogo = 'assets/images/church_logo.png';
  static const String googleLogo = 'assets/images/google_logo.png';
  static const String defaultAvatar = 'assets/images/default_avatar.jpeg';
}
