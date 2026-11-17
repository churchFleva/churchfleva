import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '/app/config.dart';
import '/app/theme.dart';
import '/auth/auth_user.dart';
import '/routes/routes.dart';

export 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Drives router refreshes: the signed-in user and whether the launch
/// splash image is still showing.
class AppStateNotifier extends ChangeNotifier {
  AppStateNotifier._();

  static AppStateNotifier? _instance;
  static AppStateNotifier get instance => _instance ??= AppStateNotifier._();

  AuthUser? user;
  bool showSplashImage = true;

  bool get loading => user == null || showSplashImage;
  bool get loggedIn => user?.loggedIn ?? false;

  void update(AuthUser newUser) {
    // Only refresh routes when the signed-in user actually changes.
    final changed =
        user?.uid == null || newUser.uid == null || user?.uid != newUser.uid;
    user = newUser;
    if (changed) notifyListeners();
  }

  void stopShowingSplashImage() {
    showSplashImage = false;
    notifyListeners();
  }
}

GoRouter createRouter(AppStateNotifier appState) {
  Widget startPage() =>
      appState.loggedIn ? const HomeRoute() : const SplashRoute();

  GoRoute route(String name, String path, Widget Function() build) => GoRoute(
        name: name,
        path: path,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          name: state.name,
          child: _AppPage(appState: appState, child: build()),
        ),
      );

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: kDebugMode,
    refreshListenable: appState,
    navigatorKey: appNavigatorKey,
    errorBuilder: (context, state) => startPage(),
    routes: [
      route('_initialize', '/', startPage),
      route(HomeRoute.routeName, HomeRoute.routePath, () => const HomeRoute()),
      route(SplashRoute.routeName, SplashRoute.routePath,
          () => const SplashRoute()),
      route(
          PilotRoute.routeName, PilotRoute.routePath, () => const PilotRoute()),
      route(CompleteProfileRoute.routeName, CompleteProfileRoute.routePath,
          () => const CompleteProfileRoute()),
      route(AuthenticationRoute.routeName, AuthenticationRoute.routePath,
          () => const AuthenticationRoute()),
    ],
  );
}

/// Shows the launch image until auth has been restored, and keeps the iOS
/// status bar in step with the theme.
class _AppPage extends StatelessWidget {
  const _AppPage({required this.appState, required this.child});

  final AppStateNotifier appState;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    _syncStatusBarOnIOS(context);
    return ListenableBuilder(
      listenable: appState,
      child: child,
      builder: (context, child) => appState.loading
          ? Container(
              color: AppColors.of(context).primary,
              child: Image.asset(AppImages.splashLogo, fit: BoxFit.contain),
            )
          : child!,
    );
  }
}

// On iOS 16 and below the status bar does not follow the app's brightness.
// https://github.com/flutter/flutter/issues/41067
Brightness? _lastBrightness;
void _syncStatusBarOnIOS(BuildContext context) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
  final brightness = Theme.of(context).brightness;
  if (_lastBrightness == brightness) return;
  _lastBrightness = brightness;
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarBrightness: brightness,
      systemStatusBarContrastEnforced: true,
    ),
  );
}

extension NavigationExtensions on BuildContext {
  /// Pops the current page, or goes to the start page when there is nothing
  /// to pop.
  void safePop() => canPop() ? pop() : go('/');
}
