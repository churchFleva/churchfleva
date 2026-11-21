import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/directory/directory_screens.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The social profile (docs/profile.md) with sample data.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
  });

  Future<void> settle(WidgetTester t) async {
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
  }

  Future<void> show(WidgetTester t, String id, {Size size = const Size(360, 720)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(initialLocation: '${DirectoryPersonScreen.routePath}?id=$id', routes: [
      GoRoute(
          name: DirectoryPersonScreen.routeName,
          path: DirectoryPersonScreen.routePath,
          builder: (_, __) => const DirectoryPersonScreen()),
    ]);
    await t.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> scrollTo(WidgetTester t, Finder f) =>
      t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

  Future<void> openTab(WidgetTester t, String tab) async {
    await t.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await t.pumpAndSettle();
    // On small screens the tabs sit below the header: scroll until built.
    for (var i = 0; i < 10 && find.text(tab).evaluate().isEmpty; i++) {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -150));
      await t.pumpAndSettle();
    }
    await t.tap(find.text(tab).first); // the tab comes before any heading of the same name
    await settle(t);
  }

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('profiles fit ${size.width.toInt()}px, every tab', (t) async {
      for (final id in ['p-grace', 'p-gideon', 'p-peter', 'p-anna']) {
        await show(t, id, size: size);
        for (final tab in ['Leadership', 'Church', 'About']) {
          await openTab(t, tab);
          expect(t.takeException(), isNull, reason: '$id $tab');
        }
      }
    });
  }

  testWidgets('header: who they are, their roles, and counts', (t) async {
    await show(t, 'p-grace');
    expect(find.text('Grace Anna Mollel'), findsWidgets);
    expect(find.text('KLPT Bethelehemu Boko'), findsOneWidget);
    expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
    expect(find.textContaining('Mother of three'), findsOneWidget);
    expect(find.text('Elder · KLPT Bethelehemu Boko'), findsOneWidget);
    expect(find.text('Roles'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
  });

  testWidgets('about: what they shared on their profile form', (t) async {
    await show(t, 'p-grace');
    await scrollTo(t, find.text('Widowed'));
    await scrollTo(t, find.text('Nurse at Mwananyamala Hospital'));
    await scrollTo(t, find.text('Diploma, Nursing · Muhimbili College of Health · 2012'));
    await scrollTo(t, find.text('Spiritual gifts'));
    await scrollTo(t, find.text('Counselling'));
    await scrollTo(t, find.text('Gardening'));
  });

  testWidgets('leadership: roles grouped by level', (t) async {
    await show(t, 'p-gideon');
    await openTab(t, 'Leadership');
    expect(find.text('National'), findsOneWidget);
    expect(find.text('Presiding Bishop'), findsOneWidget);

    await show(t, 'p-grace');
    await openTab(t, 'Leadership');
    expect(find.text('Church'), findsWidgets); // the tab and the level
    expect(find.text('Elder'), findsOneWidget);
    await scrollTo(t, find.text('Evangelism'));
  });

  testWidgets('your own profile: edit it and choose who sees what', (t) async {
    await show(t, 'p-anna');
    expect(find.text('(you)'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Who sees my details'), findsOneWidget);
    expect(find.text('Call'), findsNothing);
  });
}
