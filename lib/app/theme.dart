import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's colour palette, available from any widget through
/// `AppColors.of(context)`. Light and dark variants are registered on the
/// [ThemeData] built by [AppTheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.alternate,
    required this.primaryText,
    required this.secondaryText,
    required this.primaryBackground,
    required this.secondaryBackground,
    required this.accent1,
    required this.accent2,
    required this.accent3,
    required this.accent4,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.semantic,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color alternate;
  final Color primaryText;
  final Color secondaryText;
  final Color primaryBackground;
  final Color secondaryBackground;
  final Color accent1;
  final Color accent2;
  final Color accent3;
  final Color accent4;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color semantic;

  static const light = AppColors(
    primary: Color(0xFF094859),
    secondary: Color(0xFF0A841F),
    tertiary: Color(0xFF5C858E),
    alternate: Color(0xFFE0E3E7),
    primaryText: Color(0xFF14181B),
    secondaryText: Color(0xFF57636C),
    primaryBackground: Color(0xFFF1F4F8),
    secondaryBackground: Color(0xFFFFFFFF),
    accent1: Color(0x4C4B39EF),
    accent2: Color(0x4D39D2C0),
    accent3: Color(0x4DEE8B60),
    accent4: Color(0xCCFFFFFF),
    success: Color(0xFF249689),
    warning: Color(0xFFA57E0E),
    error: Color(0xFFFF5963),
    info: Color(0xFFFFFFFF),
    semantic: Color(0xFF73E84F),
  );

  static const dark = AppColors(
    primary: Color(0xFF0B6B85),
    secondary: Color(0xFF0A841F),
    tertiary: Color(0xFF5C858E),
    alternate: Color(0xFF262D34),
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFF95A1AC),
    primaryBackground: Color(0xFF1D2428),
    secondaryBackground: Color(0xFF14181B),
    accent1: Color(0x4C4B39EF),
    accent2: Color(0x4D39D2C0),
    accent3: Color(0x4DEE8B60),
    accent4: Color(0xB2262D34),
    success: Color(0xFF249689),
    warning: Color(0xFFDDBB54),
    error: Color(0xFFFF5963),
    info: Color(0xFFFFFFFF),
    semantic: Color(0xFF73E84F),
  );

  /// The palette for the current theme. Falls back to the light or dark
  /// palette by brightness if a theme was built without the extension.
  static AppColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AppColors copyWith({
    Color? primary,
    Color? secondary,
    Color? tertiary,
    Color? alternate,
    Color? primaryText,
    Color? secondaryText,
    Color? primaryBackground,
    Color? secondaryBackground,
    Color? accent1,
    Color? accent2,
    Color? accent3,
    Color? accent4,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? semantic,
  }) =>
      AppColors(
        primary: primary ?? this.primary,
        secondary: secondary ?? this.secondary,
        tertiary: tertiary ?? this.tertiary,
        alternate: alternate ?? this.alternate,
        primaryText: primaryText ?? this.primaryText,
        secondaryText: secondaryText ?? this.secondaryText,
        primaryBackground: primaryBackground ?? this.primaryBackground,
        secondaryBackground: secondaryBackground ?? this.secondaryBackground,
        accent1: accent1 ?? this.accent1,
        accent2: accent2 ?? this.accent2,
        accent3: accent3 ?? this.accent3,
        accent4: accent4 ?? this.accent4,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        error: error ?? this.error,
        info: info ?? this.info,
        semantic: semantic ?? this.semantic,
      );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: l(primary, other.primary),
      secondary: l(secondary, other.secondary),
      tertiary: l(tertiary, other.tertiary),
      alternate: l(alternate, other.alternate),
      primaryText: l(primaryText, other.primaryText),
      secondaryText: l(secondaryText, other.secondaryText),
      primaryBackground: l(primaryBackground, other.primaryBackground),
      secondaryBackground: l(secondaryBackground, other.secondaryBackground),
      accent1: l(accent1, other.accent1),
      accent2: l(accent2, other.accent2),
      accent3: l(accent3, other.accent3),
      accent4: l(accent4, other.accent4),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      info: l(info, other.info),
      semantic: l(semantic, other.semantic),
    );
  }
}

/// Builds the app's [ThemeData] and remembers the user's light/dark and
/// language choices. With no saved theme the app follows the phone.
abstract final class AppTheme {
  // Storage key kept from the previous release so existing installs keep
  // their saved preference.
  static const _themeModeKey = '__theme_mode__';
  static const _languageKey = 'app_language';

  static SharedPreferences? _prefs;

  static Future<void> initialize() async =>
      _prefs = await SharedPreferences.getInstance();

  static ThemeMode get savedThemeMode {
    final darkMode = _prefs?.getBool(_themeModeKey);
    return darkMode == null
        ? ThemeMode.system
        : darkMode
            ? ThemeMode.dark
            : ThemeMode.light;
  }

  /// 'en' or 'sw', or null before the user has chosen.
  static String? get savedLanguage => _prefs?.getString(_languageKey);

  static Future<void> saveLanguage(String languageCode) async =>
      _prefs?.setString(_languageKey, languageCode);

  static Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = _prefs;
    if (prefs == null) return;
    if (mode == ThemeMode.system) {
      await prefs.remove(_themeModeKey);
    } else {
      await prefs.setBool(_themeModeKey, mode == ThemeMode.dark);
    }
  }

  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    useMaterial3: false,
    extensions: const [AppColors.light],
  );

  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: false,
    extensions: const [AppColors.dark],
  );
}
