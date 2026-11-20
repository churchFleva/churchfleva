import 'package:church_f_leva/onboarding/vocabulary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs [check] with a real BuildContext in English or Kiswahili.
Future<void> inLanguage(
  WidgetTester tester,
  String code,
  void Function(BuildContext context) check,
) async {
  await tester.pumpWidget(MaterialApp(
    locale: Locale(code),
    supportedLocales: const [Locale('en'), Locale('sw')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Builder(builder: (context) {
      check(context);
      return const SizedBox();
    }),
  ));
}

void main() {
  tearDown(() => Vocabulary.current = Vocabulary.defaults);

  testWidgets('defaults: cell, Senior Pastor, and agreeing Kiswahili',
      (tester) async {
    const v = Vocabulary.defaults;
    await inLanguage(tester, 'en', (c) {
      expect(v.one(c, Term.cell), 'Cell');
      expect(v.your(c, Term.cell), 'Your cell');
      expect(v.aOrAn(c, Term.cell), 'a cell');
      expect(v.inSentence(c, Term.seniorPastor), 'Senior Pastor');
    });
    await inLanguage(tester, 'sw', (c) {
      expect(v.your(c, Term.cell), 'Seli yako');
      expect(v.your(c, Term.group), 'Kikundi chako');
    });
  });

  testWidgets("an organisation's own words replace the defaults",
      (tester) async {
    final v = Vocabulary.fromJson({
      'cell': {'en_one': 'Zone', 'sw_one': 'Kanda'},
      'senior_pastor': {
        'en_one': 'Bishop',
        'sw_one': 'Askofu',
        'sw_your': 'Askofu wako',
      },
      'group': {'en_one': 'Home group', 'sw_one': 'Jumuiya'},
      'nonsense': {'en_one': 'Ignored'},
    });
    await inLanguage(tester, 'en', (c) {
      expect(v.one(c, Term.cell), 'Zone');
      expect(v.many(c, Term.cell), 'Zones');
      expect(v.your(c, Term.cell), 'Your zone');
      expect(v.aOrAn(c, Term.cell), 'a zone');
      expect(v.one(c, Term.seniorPastor), 'Bishop');
      // Untouched terms keep the defaults.
      expect(v.one(c, Term.department), 'Department');
    });
    await inLanguage(tester, 'sw', (c) {
      expect(v.one(c, Term.cell), 'Kanda');
      // No "your" form given: the common "yako" agreement.
      expect(v.your(c, Term.cell), 'Kanda yako');
      expect(v.many(c, Term.group), 'Jumuiya');
      expect(v.your(c, Term.seniorPastor), 'Askofu wako');
    });
  });

  testWidgets('English article follows the word', (tester) async {
    final v = Vocabulary.fromJson({
      'group': {'en_one': 'Outreach team'},
    });
    await inLanguage(tester, 'en', (c) {
      expect(v.aOrAn(c, Term.group), 'an outreach team');
    });
  });

  test('empty or missing words fall back to the defaults', () {
    final v = Vocabulary.fromJson({
      'cell': {'en_one': '  '},
    });
    expect(v[Term.cell].enOne, 'Cell');
    expect(identical(Vocabulary.fromJson(null), Vocabulary.defaults), isTrue);
  });
}
