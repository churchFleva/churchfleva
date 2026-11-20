import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:church_f_leva/app/config.dart';
import 'package:church_f_leva/app/router.dart';
import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/shared/app_image.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppTheme', () {
    test('defaults to the system theme', () async {
      SharedPreferences.setMockInitialValues({});
      await AppTheme.initialize();
      expect(AppTheme.savedThemeMode, ThemeMode.system);
    });

    test('reads the preference saved by the FlutterFlow build', () async {
      SharedPreferences.setMockInitialValues({'__theme_mode__': true});
      await AppTheme.initialize();
      expect(AppTheme.savedThemeMode, ThemeMode.dark);
    });

    test('saves and clears the theme mode', () async {
      SharedPreferences.setMockInitialValues({});
      await AppTheme.initialize();
      await AppTheme.saveThemeMode(ThemeMode.light);
      expect(AppTheme.savedThemeMode, ThemeMode.light);
      await AppTheme.saveThemeMode(ThemeMode.system);
      expect(AppTheme.savedThemeMode, ThemeMode.system);
    });

    testWidgets('exposes the palette for the active brightness',
        (tester) async {
      late AppColors colors;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: Builder(builder: (context) {
          colors = AppColors.of(context);
          return const SizedBox();
        }),
      ));
      expect(colors.primary, AppColors.dark.primary);
    });
  });

  group('AppImage', () {
    test('tells bundled assets from URLs', () {
      expect(isAssetImage(AppImages.churchLogo), isTrue);
      expect(isAssetImage('https://example.com/logo.png'), isFalse);
      expect(appImageProvider(AppImages.churchLogo), isA<AssetImage>());
    });

    testWidgets('renders a bundled asset', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: AppImage(AppImages.churchLogo, width: 40, height: 40),
      ));
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, AppImages.churchLogo);
    });
  });

  test('keeps the route paths from the FlutterFlow build', () {
    final router = createRouter(AppStateNotifier.instance);
    final paths = router.configuration.routes
        .whereType<GoRoute>()
        .map((r) => r.path)
        .toSet();
    // New screens add routes; the FlutterFlow ones must all stay.
    expect(
        paths,
        containsAll(const {
          '/',
          '/homePage',
          '/onsplash',
          '/pilot',
          '/completeProfile',
          '/authentication',
        }));
    router.dispose();
  });
}
