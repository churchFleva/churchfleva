import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/committees/committee_screens.dart';
import 'package:church_f_leva/committees/committees_repository.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Committees with sample data: Boko's finance committee, chaired by Grace,
/// with Agnes as secretary and Daudi a member; Baraka chaired it before.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleCommitteesRepository.shared.reset();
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
      r(CommitteesScreen.routeName, CommitteesScreen.routePath,
          const CommitteesScreen()),
      r(CommitteeScreen.routeName, CommitteeScreen.routePath,
          const CommitteeScreen()),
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

  const finance = '${CommitteeScreen.routePath}?id=cm-finance';

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('committee screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        '${CommitteesScreen.routePath}?unit=u-boko',
        finance
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets("a church's committees, and a new one", (t) async {
    await show(t, '${CommitteesScreen.routePath}?unit=u-boko');
    expect(find.text('Finance committee'), findsOneWidget);
    expect(find.text('Chair: Grace Anna Mollel · 3 members'), findsOneWidget);

    await tap(t, find.text('New committee'));
    await t.enterText(
        find.widgetWithText(TextField, 'Name'), 'Building committee');
    await tap(t, find.text('Save'));
    expect(find.text('No officers yet.'), findsOneWidget);
    expect(find.text('Building committee'), findsOneWidget);
  });

  testWidgets('a new chairman takes over, and the old one is history',
      (t) async {
    await show(t, finance);
    expect(find.text('Officers'), findsOneWidget);
    expect(find.text('Members (1)'), findsOneWidget);

    await tap(t, find.text('Appoint someone'));
    await tap(t, find.text('Peter Swai'));
    await tap(t, find.text('Chairman'));
    expect(find.text('Peter Swai is Chairman.'), findsOneWidget);
    expect(find.text('Grace Anna Mollel'), findsNothing);

    await tap(t, find.text('History (2)'));
    expect(find.text('Grace Anna Mollel · Chairman'), findsOneWidget);
    expect(find.text('Baraka Minja · Chairman'), findsOneWidget);
  });

  testWidgets('end a seat, then close the committee', (t) async {
    await show(t, finance);
    await tap(t, find.text('Daudi Swai'));
    await tap(t, find.text('End their seat'));
    expect(find.text("Daudi Swai's seat has ended."), findsOneWidget);
    expect(find.text('No members yet.'), findsOneWidget);

    await t.pump(const Duration(seconds: 5)); // the snackbar goes
    await settle(t);
    await tap(t, find.text('Close the committee'));
    await tap(t, find.text('Close').last);
    expect(find.text('No officers yet.'), findsOneWidget);
    expect(find.text('Appoint someone'), findsNothing);
    expect(find.text('Reopen'), findsOneWidget);
  });
}
