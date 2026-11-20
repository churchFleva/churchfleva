import 'package:church_f_leva/app/edition.dart';
import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:church_f_leva/onboarding/screens/create_church_screen.dart';
import 'package:church_f_leva/onboarding/screens/find_church_screen.dart';
import 'package:church_f_leva/onboarding/vocabulary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Independent churches and ministries alongside denominations
/// (docs/org-structure.md), in the shared and the dedicated app.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
  });
  tearDown(() {
    AppEdition.overrideForPreview(EditionType.shared);
    Vocabulary.current = Vocabulary.defaults;
  });

  Future<void> show(WidgetTester tester, Widget child,
      {Size size = const Size(360, 720)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: child));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final f = find.text(text);
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  testWidgets('shared app: register an independent church with branches',
      (tester) async {
    await show(tester, const CreateChurchScreen());
    await tap(tester, 'I am the Senior Pastor');
    await tap(tester, 'Continue');
    expect(find.text('What are you registering?'), findsOneWidget);

    await tap(tester, 'An independent church');
    expect(find.text('How many locations?'), findsOneWidget);
    await tap(tester, 'Main church with branches');
    await tap(tester, 'Continue');

    // No denomination or province to pick for a new organisation.
    expect(find.text('Official church name *'), findsWidgets);
    expect(find.text('Denomination'), findsNothing);
    expect(find.textContaining('Province'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared app: a ministry asks for the ministry name',
      (tester) async {
    await show(tester, const CreateChurchScreen(), size: const Size(320, 640));
    await tap(tester, 'I am the Senior Pastor');
    await tap(tester, 'Continue');
    await tap(tester, 'A ministry');
    expect(find.text('How many locations?'), findsNothing);
    await tap(tester, 'Continue');
    expect(find.textContaining('Official ministry name'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared app: a church in a denomination still picks one',
      (tester) async {
    await show(tester, const CreateChurchScreen());
    await tap(tester, 'I am the Senior Pastor');
    await tap(tester, 'Continue');
    await tap(tester, 'Continue');
    expect(find.text('Denomination'), findsOneWidget);
    // Only denominations are offered, not independent churches.
    expect(find.text('KLPT'), findsWidgets);
    expect(find.text('VCC'), findsNothing);
  });

  testWidgets('shared app: Find church labels independent churches',
      (tester) async {
    await show(tester, const FindChurchScreen());
    await tester.scrollUntilVisible(
        find.text('Victory Christian Centre Mikocheni'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Independent'), findsWidgets);
  });

  testWidgets(
      'dedicated app for an independent church: its words, and its only '
      'church opens at once', (tester) async {
    AppEdition.overrideForPreview(EditionType.dedicated, domainId: 'vcc');
    await show(tester, const FindChurchScreen());
    await tester.pumpAndSettle();
    // The church sheet is open without a tap.
    expect(find.text('Victory Christian Centre Mikocheni'), findsWidgets);
    expect(find.byType(BottomSheet), findsOneWidget);
    // Its words: "Bishop" for the Senior Pastor.
    expect(Vocabulary.current[Term.seniorPastor].enOne, 'Bishop');
    expect(Vocabulary.current[Term.cell].enOne, 'Zone');
  });
}
