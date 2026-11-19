import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/auth/auth_user.dart';

const supportedLocales = [Locale('en'), Locale('sw')];

class ChurchFlevaApp extends StatefulWidget {
  const ChurchFlevaApp({super.key});

  static ChurchFlevaAppState of(BuildContext context) =>
      context.findAncestorStateOfType<ChurchFlevaAppState>()!;

  @override
  State<ChurchFlevaApp> createState() => ChurchFlevaAppState();
}

class ChurchFlevaAppState extends State<ChurchFlevaApp> {
  // Null until the user chooses, so the phone's language (English or
  // Kiswahili) is used.
  Locale? _locale =
      AppTheme.savedLanguage == null ? null : Locale(AppTheme.savedLanguage!);
  ThemeMode _themeMode = AppTheme.savedThemeMode;

  late final AppStateNotifier _appState = AppStateNotifier.instance;
  late final GoRouter _router = createRouter(_appState);
  StreamSubscription<AuthUser>? _authSubscription;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _authSubscription = authUserStream().listen(_appState.update);
    _splashTimer = Timer(
      const Duration(milliseconds: 1000),
      _appState.stopShowingSplashImage,
    );
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _splashTimer?.cancel();
    super.dispose();
  }

  void setLocale(String languageCode) {
    if (!mounted) return;
    setState(() => _locale = Locale(languageCode));
    AppTheme.saveLanguage(languageCode);
  }

  void setThemeMode(ThemeMode mode) {
    if (!mounted) return;
    setState(() => _themeMode = mode);
    AppTheme.saveThemeMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: _locale,
      supportedLocales: supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      routerConfig: _router,
    );
  }
}

/// Switches the app language ('en' or 'sw').
void setAppLanguage(BuildContext context, String languageCode) =>
    ChurchFlevaApp.of(context).setLocale(languageCode);

/// Switches between light, dark and system theme, and remembers the choice.
void setDarkModeSetting(BuildContext context, ThemeMode themeMode) =>
    ChurchFlevaApp.of(context).setThemeMode(themeMode);
