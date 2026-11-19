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
  /// Map tiles for church maps and pickers. OpenStreetMap's own servers
  /// are fine for development only; production should use a tile provider
  /// (MapTiler, Stadia, Mapbox) with its key in this URL:
  ///     --dart-define=MAP_TILE_URL=https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=...
  static const String mapTileUrl = String.fromEnvironment(
    'MAP_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );

  /// Sent with tile requests, as OpenStreetMap's tile policy requires.
  static const String mapUserAgent = 'com.churchfleva.app';

  /// Place search and address lookup (lib/onboarding/place_search.dart).
  /// The public Photon server is for development; production should point
  /// at a self-hosted Photon or swap in a paid provider.
  static const String placeSearchUrl = String.fromEnvironment(
    'PLACE_SEARCH_URL',
    defaultValue: 'https://photon.komoot.io',
  );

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
