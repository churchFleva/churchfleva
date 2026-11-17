# churchFLeva

Church community app built with Flutter and Supabase, for Android, iOS and web.

The app started in FlutterFlow and has been migrated to a plain Flutter
codebase. It no longer depends on FlutterFlow tooling, packages or hosting;
edit the code here directly.

Product and engineering documentation (features, org structure, roles, app
flow, billing, architecture, roadmap) lives in [docs/](docs/README.md).

## Getting started

Requires the Flutter **stable** channel (Dart 3).

```bash
flutter pub get
flutter run
```

By default the app talks to the production Supabase project. To point it at
another project, pass both values at build time:

```bash
flutter run --dart-define=SUPABASE_URL=https://<project>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

## Checks

```bash
flutter analyze
flutter test
```

## Project layout

| Path | What lives there |
| --- | --- |
| `lib/main.dart` | Startup: Supabase, saved theme, saved auth session. |
| `lib/app/` | App shell (`app.dart`), routing (`router.dart`), theme and colours (`theme.dart`), build config and bundled image paths (`config.dart`). |
| `lib/routes/` | One screen per route. Each wires a feature widget to navigation and app settings. |
| `lib/widgets/` | Feature widgets: splash/onboarding, authentication, complete profile, home. |
| `lib/auth/` | Persisted auth session (`AuthManager`) and the current-user stream. |
| `lib/backend/` | Supabase setup and shared enums. |
| `lib/shared/` | Small shared helpers, such as `AppImage` (bundled asset or network URL). |
| `assets/images/` | Bundled images: logos, launcher icons, default avatar. |

Routes and their paths:

| Route | Path |
| --- | --- |
| `SplashRoute` | `/onsplash` |
| `HomeRoute` | `/homePage` |
| `AuthenticationRoute` | `/authentication` |
| `CompleteProfileRoute` | `/completeProfile` |
| `PilotRoute` | `/pilot` |

`/` opens the home page when a session is stored, and the splash otherwise.

Colours come from `AppColors.of(context)`, which has light and dark palettes.

## App icons and splash

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Settings live in `pubspec.yaml` (`flutter_launcher_icons`) and
`flutter_native_splash.yaml`.
