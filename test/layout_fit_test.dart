import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:church_f_leva/onboarding/screens/basic_profile_screen.dart';
import 'package:church_f_leva/onboarding/screens/find_church_screen.dart';
import 'package:church_f_leva/widgets/complete_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Screens must fit small phones: no "overflowed" layout errors at the
/// sizes of common small Android phones, in light and dark.
void main() {
  const sizes = [Size(360, 640), Size(320, 568)];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
  });

  // The full profile has a looping pulse, so pumpAndSettle never ends.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(WidgetTester tester, Size size, Widget child,
      {ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: child,
    ));
    await settle(tester);
  }

  for (final size in sizes) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('basic profile fits $label', (tester) async {
      await pump(tester, size, const BasicProfileScreen());
      expect(tester.takeException(), isNull);
    });

    testWidgets('find church fits $label', (tester) async {
      await pump(tester, size, const FindChurchScreen());
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('every complete-profile page fits $label (${mode.name})',
          (tester) async {
        await pump(
          tester,
          size,
          const CompleteProfile(
            initialFirstName: 'Neema',
            initialLastName: 'Mwakalinga',
            initialPreferredUsername: 'neema',
            initialGenderId: 'female',
            initialAgeGroupId: 'adult',
          ),
          mode: mode,
        );
        final seen = <String>[];
        for (var i = 0; i < 30; i++) {
          expect(tester.takeException(), isNull,
              reason: 'layout error after ${seen.join(' > ')}');
          // The first cell, on the one page that requires a choice.
          final cell = find.text('Morning Star');
          if (cell.evaluate().isNotEmpty) {
            await tester.tap(cell.first);
            await settle(tester);
          }
          final skip = find.text('Skip for now');
          final next = find.text('Continue');
          if (skip.evaluate().isNotEmpty) {
            await tester.tap(skip.first);
          } else if (next.evaluate().isNotEmpty) {
            await tester.tap(next.first);
          } else {
            break; // The review page: nothing further.
          }
          await settle(tester);
          seen.add('page ${i + 1}');
        }
        expect(seen.length, greaterThan(8), reason: 'walked ${seen.length}');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
