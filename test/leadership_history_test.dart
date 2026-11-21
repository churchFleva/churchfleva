import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/directory/directory_screens.dart';
import 'package:church_f_leva/leadership/leadership_history_screen.dart';
import 'package:church_f_leva/leadership/leadership_repository.dart';
import 'package:church_f_leva/leadership/leadership_screens.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Leadership history with sample data.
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

  Future<void> show(WidgetTester t, String start, {Size size = const Size(360, 720)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    GoRoute r(String name, String path, Widget w) => GoRoute(name: name, path: path, builder: (_, __) => w);
    final router = GoRouter(initialLocation: start, routes: [
      r(LeadershipHistoryScreen.routeName, LeadershipHistoryScreen.routePath, const LeadershipHistoryScreen()),
      r(LeadershipScreen.routeName, LeadershipScreen.routePath, const LeadershipScreen()),
      r(DirectoryPersonScreen.routeName, DirectoryPersonScreen.routePath, const DirectoryPersonScreen()),
    ]);
    await t.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
    }
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await settle(t);
  }

  const church = '${LeadershipHistoryScreen.routePath}?unit=u-boko';
  const team = '${LeadershipHistoryScreen.routePath}?kind=department&team=d-worship';

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('history fits ${size.width.toInt()}px', (t) async {
      for (final path in [church, team]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets("a church's titles: who holds them now, and before", (t) async {
    await show(t, church);
    expect(find.text('Senior Pastor'), findsOneWidget);
    expect(find.text('Samson Mollel'), findsOneWidget);
    expect(find.textContaining('– now'), findsWidgets);
    expect(find.text('Peter Massawe'), findsOneWidget);
    expect(find.text('6 Jan 2019 – 15 Oct 2025'), findsOneWidget);
    expect(find.text('Retired'), findsOneWidget);
  });

  testWidgets("a team's leaders and officers over time", (t) async {
    await show(t, team);
    expect(find.text('Leader'), findsOneWidget);
    expect(find.text('Daudi Swai'), findsOneWidget);
    expect(find.text('Joseph Mollel'), findsOneWidget);
    expect(find.text('2 Feb 2020 – 6 Jan 2024'), findsOneWidget);
    expect(find.text('Secretary'), findsOneWidget);
  });

  testWidgets('from the Leadership screen, see the full history', (t) async {
    await show(t, LeadershipScreen.routePath);
    await tap(t, find.text('See the full history'));
    expect(find.text('Leadership history'), findsOneWidget);
    expect(find.text('Peter Massawe'), findsOneWidget);
  });

  testWidgets("a person's past roles", (t) async {
    await show(t, '${DirectoryPersonScreen.routePath}?id=p-grace');
    await tap(t, find.text('Leadership'));
    await t.scrollUntilVisible(find.text('Past roles'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Deacon · KLPT Bethelehemu Boko'), findsOneWidget);
  });
}
