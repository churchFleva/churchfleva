import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/leadership/leadership_repository.dart';
import 'package:church_f_leva/leadership/leadership_screens.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Leadership management with sample data: the viewer runs KLPT
/// Bethelehemu Boko and KLPT.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleLeadershipRepository.shared.reset();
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
    GoRoute r(String name, String path, Widget w) =>
        GoRoute(name: name, path: path, builder: (_, __) => w);
    final router = GoRouter(initialLocation: start, routes: [
      r(LeadershipScreen.routeName, LeadershipScreen.routePath,
          const LeadershipScreen()),
      r(LeadershipTitlesScreen.routeName, LeadershipTitlesScreen.routePath,
          const LeadershipTitlesScreen()),
    ]);
    await t.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await settle(t);
  }

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('leadership screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        LeadershipScreen.routePath,
        '${LeadershipScreen.routePath}?domain=preview',
        '${LeadershipScreen.routePath}?unit=u-dar',
        '${LeadershipTitlesScreen.routePath}?domain=preview&church_unit=u-boko',
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets('add an elder from the church', (t) async {
    await show(t, LeadershipScreen.routePath);
    expect(find.text('Samson Mollel'), findsOneWidget);
    await tap(t, find.text('Add leader'));
    await tap(t, find.text('Elder'));
    // Elders come from this church: Daniel (Kinondoni) isn't offered.
    expect(find.text('Daniel Mushi'), findsNothing);
    await tap(t, find.text('Baraka Minja'));
    expect(find.text('Baraka Minja is now Elder.'), findsOneWidget);
    expect(find.text('Baraka Minja'), findsOneWidget);
  });

  testWidgets('a held single-holder title asks before replacing', (t) async {
    await show(t, LeadershipScreen.routePath);
    await tap(t, find.text('Add leader'));
    await tap(t, find.text('Senior Pastor'));
    await tap(t, find.text('Peter Swai'));
    expect(find.text('Replace Samson Mollel?'), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Replace'));
    expect(find.text('Peter Swai is now Senior Pastor.'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Samson Mollel'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Past leaders'), findsOneWidget);
    expect(find.text('Samson Mollel'), findsOneWidget); // now in the history
  });

  testWidgets('an officer without an account', (t) async {
    await show(t, LeadershipScreen.routePath);
    await tap(t, find.text('Add leader'));
    await tap(t, find.text('Church Secretary'));
    await tap(t, find.text('No account'));
    await t.enterText(find.byType(TextField).first, 'Mzee Juma Ally');
    await tap(t, find.text('Continue'));
    await tap(t, find.widgetWithText(FilledButton, 'Replace'));
    expect(
        find.text('Mzee Juma Ally is now Church Secretary.'), findsOneWidget);
    expect(find.textContaining('No account'), findsOneWidget);
  });

  testWidgets('end a term', (t) async {
    await show(t, LeadershipScreen.routePath);
    await tap(t, find.byTooltip('End term').first);
    expect(find.text("End Samson Mollel's term as Senior Pastor?"),
        findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'End term'));
    expect(find.text("Samson Mollel's term has ended."), findsOneWidget);
  });

  testWidgets('set a cell leader', (t) async {
    await show(t, LeadershipScreen.routePath);
    await t.scrollUntilVisible(find.text('Bethany'), 200,
        scrollable: find.byType(Scrollable).first);
    await tap(t, find.text('Bethany'));
    expect(find.text('Vice'), findsNothing); // a cell has a leader only
    await tap(t, find.text('Change'));
    await tap(t, find.text('Halima Juma'));
    expect(find.text('Halima Juma is now leader of Bethany.'), findsOneWidget);
  });

  testWidgets('an organisation admin goes down the tree', (t) async {
    await show(t, '${LeadershipScreen.routePath}?domain=preview');
    expect(find.text('Nobody yet.'), findsOneWidget);
    await tap(t, find.text('Dar es Salaam'));
    expect(find.text('Elias Kaaya'), findsOneWidget);
    expect(find.textContaining('Bishop'), findsWidgets);
  });

  testWidgets('add a title; the same name twice is refused', (t) async {
    await show(t, '${LeadershipTitlesScreen.routePath}?domain=preview');
    expect(find.text('Above the church'), findsOneWidget);
    await tap(t, find.text('Add title'));
    await t.enterText(find.byType(TextField).first, 'Youth Pastor');
    await tap(t, find.byType(DropdownButtonFormField<String>));
    await tap(t, find.text('Pastoral — positions').last);
    await tap(t, find.text('Save'));
    expect(find.text('Youth Pastor'), findsOneWidget);

    await tap(t, find.text('Add title'));
    await t.enterText(find.byType(TextField).first, 'elder');
    await tap(t, find.byType(DropdownButtonFormField<String>));
    await tap(t, find.text('Elders').last);
    await tap(t, find.text('Save'));
    expect(
        find.text('There is already a title with that name.'), findsOneWidget);
  });
}
