import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:church_f_leva/structure/structure_repository.dart';
import 'package:church_f_leva/structure/structure_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The tree with sample data: KLPT has National, five provinces and churches;
/// the viewer runs the organisation.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleStructureRepository.shared.reset();
  });

  Future<void> settle(WidgetTester t) async {
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
  }

  Future<void> show(WidgetTester t, String start,
      {Size size = const Size(360, 720)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(initialLocation: start, routes: [
      GoRoute(
          name: StructureScreen.routeName,
          path: StructureScreen.routePath,
          builder: (_, __) => const StructureScreen()),
    ]);
    await t.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(f, 200,
          scrollable: find.byType(Scrollable).first);
    }
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await settle(t);
  }

  const top = '${StructureScreen.routePath}?domain=preview&name=KLPT';
  const dar = '${StructureScreen.routePath}?domain=preview&unit=u-dar';

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('structure screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        top,
        '${StructureScreen.routePath}?domain=preview&unit=u-national',
        dar,
        '${StructureScreen.routePath}?domain=preview&unit=u-boko'
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets('rename a level, then open the top unit', (t) async {
    await show(t, top);
    expect(find.text('KLPT structure'), findsOneWidget);
    await tap(t, find.text('Province'));
    await t.enterText(
        find.widgetWithText(TextField, 'Name in English'), 'Diocese');
    await t.enterText(
        find.widgetWithText(TextField, 'Name in Swahili'), 'Dayosisi');
    await tap(t, find.text('Save'));
    expect(find.text('Every Province is now called Diocese.'), findsOneWidget);

    await tap(t, find.text('KLPT Tanzania'));
    expect(find.text('Diocese'), findsOneWidget); // the heading of what's below
    expect(find.text('Dar es Salaam'), findsOneWidget);
    expect(find.text('3 churches'), findsOneWidget);
  });

  testWidgets('add a province, and close it while empty', (t) async {
    await show(
        t, '${StructureScreen.routePath}?domain=preview&unit=u-national');
    await tap(t, find.text('Add a Province'));
    await t.enterText(find.widgetWithText(TextField, 'Name'), 'Tanga');
    await tap(t, find.text('Save'));
    expect(find.text('Tanga is added.'), findsOneWidget);

    await tap(t, find.byTooltip('Manage Tanga'));
    await tap(t, find.text('Close'));
    expect(find.text('Tanga is closed.'), findsOneWidget);
    expect(find.text('0 churches · Closed'), findsOneWidget);

    // Dar es Salaam has churches: it stays open.
    await tap(t, find.byTooltip('Manage Dar es Salaam'));
    await tap(t, find.text('Close'));
    expect(find.text('Move or close what is below it first.'), findsOneWidget);
  });

  testWidgets('move a church to another province', (t) async {
    await show(t, dar);
    expect(
        find.text(
            'Churches join through a church request. Move them here between units.'),
        findsOneWidget);
    await tap(t, find.byTooltip('Manage KLPT Mbezi Beach'));
    await tap(t, find.text('Move').last); // in the sheet
    await tap(t, find.text('Pwani'));
    expect(find.text('KLPT Mbezi Beach is now under Pwani.'), findsOneWidget);
    expect(find.text('KLPT Mbezi Beach'), findsNothing);
  });

  testWidgets("a church's own page moves it too", (t) async {
    await show(t, '${StructureScreen.routePath}?domain=preview&unit=u-boko');
    expect(find.text('KLPT Tanzania'), findsOneWidget); // the path
    await tap(t, find.text('Move'));
    await tap(t, find.text('Morogoro'));
    expect(find.text('KLPT Bethelehemu Boko is now under Morogoro.'),
        findsOneWidget);
  });
}
