import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/members/household_screens.dart';
import 'package:church_f_leva/members/members_repository.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Households with sample data: the viewer runs KLPT Bethelehemu Boko, where
/// the Mollel family has Grace as its head and three children.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleMembersRepository.shared.reset();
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
      r(HouseholdsScreen.routeName, HouseholdsScreen.routePath,
          const HouseholdsScreen()),
      r(HouseholdScreen.routeName, HouseholdScreen.routePath,
          const HouseholdScreen()),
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

  const mollel = '${HouseholdScreen.routePath}?id=f-mollel';

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('household screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        '${HouseholdsScreen.routePath}?church=c-boko',
        mollel
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets('the register: search by anyone in a household, and start one',
      (t) async {
    await show(t, '${HouseholdsScreen.routePath}?church=c-boko');
    expect(find.text('Mollel family'), findsOneWidget);
    expect(
        find.text('Head: Grace Anna Mollel · 4 people · Boko'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'zawadi');
    await settle(t);
    expect(find.text('Mollel family'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'nobody');
    await settle(t);
    expect(find.text('No household matches.'), findsOneWidget);

    await t.enterText(find.byType(TextField), '');
    await settle(t);
    await tap(t, find.text('New household'));
    await t.enterText(
        find.widgetWithText(TextField, 'Family name'), 'Swai family');
    await tap(t, find.text('Save'));
    expect(find.text('No one in this household yet.'), findsOneWidget);
  });

  testWidgets('a relative who is not a member, then a new head', (t) async {
    await show(t, mollel);
    expect(find.text('Head · Member'), findsOneWidget);

    await tap(t, find.text('Add a relative'));
    await t.enterText(
        find.widgetWithText(TextField, 'Full name'), 'Esther Mollel');
    await t.enterText(
        find.widgetWithText(TextField, 'Phone (optional)'), '+255700000778');
    await tap(t, find.text('Son').last);
    await tap(t, find.text('Mother').last);
    await tap(t, find.text('Add').last);
    expect(find.text('Esther Mollel is in Mollel family.'), findsOneWidget);
    expect(find.text('Mother · Not a member · +255700000778'), findsOneWidget);

    await tap(t, find.text('Joseph Mollel'));
    await tap(t, find.text('Make head of the household'));
    expect(find.text('Joseph Mollel is the head now.'), findsOneWidget);
    expect(find.text('Head · Member'), findsOneWidget);
    expect(find.text('Other · Member'), findsOneWidget); // Grace, before
  });

  testWidgets('add a member, take someone out, close it', (t) async {
    await show(t, mollel);
    await tap(t, find.text('Add a member'));
    await tap(t, find.text('Baraka Minja'));
    await tap(t, find.text('Grandchild'));
    expect(find.text('Baraka Minja is in Mollel family.'), findsOneWidget);
    expect(find.text('Grandchild · Member'), findsOneWidget);

    await tap(t, find.text('Frank Mollel'));
    await tap(t, find.text('Take out of the household'));
    expect(find.text('Frank Mollel'), findsNothing);

    await t.pump(const Duration(seconds: 5)); // the snackbar goes
    await settle(t);
    await tap(t, find.text('Close the household'));
    await tap(t, find.text('Close').last);
    final left = await t
        .runAsync(() => SampleMembersRepository.shared.households('c-boko'));
    expect(left, isEmpty);
  });
}
