import 'package:church_f_leva/app/router.dart';
import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/modules/church_modules_screen.dart';
import 'package:church_f_leva/modules/modules.dart';
import 'package:church_f_leva/modules/modules_repository.dart';
import 'package:church_f_leva/modules/organisation_modules_screen.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Church freedom (docs/modules.md) with sample data: KLPT has locked the
/// Forum; the test account is admin of the church and of KLPT.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleModulesRepository.shared.reset();
    Modules.current = const {};
  });

  Future<void> show(WidgetTester tester, String start,
      {Size size = const Size(360, 720)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: start, routes: [
      GoRoute(
          path: ChurchModulesScreen.routePath,
          name: ChurchModulesScreen.routeName,
          builder: (_, __) => const ChurchModulesScreen()),
      GoRoute(
          path: OrganisationModulesScreen.routePath,
          name: OrganisationModulesScreen.routeName,
          builder: (_, __) => const OrganisationModulesScreen()),
    ]);
    await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await tester.pumpAndSettle();
  }

  /// Scrolls the (lazily built) list until [f] exists, then taps it.
  Future<void> tap(WidgetTester tester, Finder f) async {
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(f, 200,
          scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
    // Let the sample data's short delays finish.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  test('unknown modules count as on; switched-off ones are hidden', () {
    Modules.current = {'forum': false, 'sermons': true};
    expect(Modules.isOn('forum'), isFalse);
    expect(Modules.isOn('sermons'), isTrue);
    expect(Modules.isOn('something_new'), isTrue);
    expect(Modules.hidden, {'forum'});
  });

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('church modules fit ${size.width.toInt()}px', (tester) async {
      await show(tester, ChurchModulesScreen.routePath, size: size);
      expect(find.text('What your church uses'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Ask to unlock'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });

    testWidgets('organisation modules fit ${size.width.toInt()}px',
        (tester) async {
      await show(tester, OrganisationModulesScreen.routePath, size: size);
      await tester.scrollUntilVisible(find.text('Logo and photo'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a church switches a module off, and Home is told',
      (tester) async {
    await show(tester, ChurchModulesScreen.routePath);
    await tester.scrollUntilVisible(find.text('Bible quiz'), 200,
        scrollable: find.byType(Scrollable).first);
    final quiz = find.ancestor(
        of: find.text('Bible quiz'), matching: find.byType(ModuleRowLayout));
    await tester.ensureVisible(quiz);
    await tester.tap(find.descendant(of: quiz, matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(Modules.isOn('quiz'), isFalse);
    expect(Modules.isOn('forum'), isFalse, reason: 'locked off by KLPT');
  });

  testWidgets('ask KLPT to unlock the Forum; KLPT unlocks it', (tester) async {
    await show(tester, ChurchModulesScreen.routePath);
    await tap(tester, find.text('Ask to unlock'));
    expect(find.text('Requested'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Waiting for'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Waiting for'), findsOneWidget);

    // As KLPT's admin, from the link at the top.
    await tester.scrollUntilVisible(
        find.textContaining('Settings for all'), -200,
        scrollable: find.byType(Scrollable).first);
    await tap(tester, find.textContaining('Settings for all'));
    expect(find.text('Unlock Forum for their church'), findsOneWidget);
    await tap(tester, find.text('Unlock'));
    expect(find.text('Unlock Forum for their church'), findsNothing);

    // The church's screen again: the Forum is now the church's to switch,
    // and on.
    await show(tester, ChurchModulesScreen.routePath);
    expect(find.text('Ask to unlock'), findsNothing);
    expect(Modules.isOn('forum'), isTrue);
  });

  testWidgets('KLPT turns the Quiz off for all churches', (tester) async {
    await show(tester, OrganisationModulesScreen.routePath);
    await tap(tester, find.text('Bible quiz'));
    await tap(tester, find.text('Off for all churches'));
    final row = find.ancestor(
        of: find.text('Bible quiz'), matching: find.byType(ModuleRowLayout));
    expect(
        find.descendant(
            of: row, matching: find.textContaining('Off for all churches')),
        findsOneWidget);
    // The sample's delay runs on real time, outside the test clock.
    final church = (await tester
        .runAsync(() => SampleModulesRepository.shared.church('c-boko')))!;
    final quiz = church.modules.firstWhere((m) => m.key == 'quiz');
    expect(quiz.enabled, isFalse);
    expect(quiz.control, ModuleControl.organisation);
  });

  testWidgets('ask for something new', (tester) async {
    await show(tester, ChurchModulesScreen.routePath);
    await tap(tester, find.text('Ask for something new'));
    await tester.enterText(find.byType(TextField).first, 'Choir rota');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Send'));
    await tester.scrollUntilVisible(find.text('Choir rota'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Choir rota'), findsOneWidget);
  });
}
