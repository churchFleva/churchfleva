import 'package:flutter/widgets.dart';

import 'l10n.dart';

/// Words that differ between organisations: one church's "cell" is another's
/// "zone" or "jumuiya", one's "Senior Pastor" another's "Bishop". Screens
/// never write these words directly; they ask the [Vocabulary] in use
/// (docs/org-structure.md, "Each organisation's own words").
enum Term {
  church('church'),
  branch('branch'),
  cell('cell'),
  group('group'),
  department('department'),
  member('member'),
  seniorPastor('senior_pastor');

  const Term(this.code);

  /// The key in `org_terms.term`.
  final String code;
}

/// One term in English and Kiswahili. [swYour] is the Kiswahili "your …"
/// form, because "your" agrees with the noun: seli yako, kikundi chako.
@immutable
class TermWords {
  const TermWords({
    required this.enOne,
    String? enMany,
    String? swOne,
    String? swMany,
    String? swYour,
  })  : enMany = enMany ?? '${enOne}s',
        swOne = swOne ?? enOne,
        swMany = swMany ?? swOne ?? enOne,
        swYour = swYour ?? '${swOne ?? enOne} yako';

  final String enOne;
  final String enMany;
  final String swOne;
  final String swMany;
  final String swYour;

  /// Reads a server row (`fn_terms`). Missing forms fall back sensibly, but
  /// never to a different organisation's word.
  factory TermWords.fromJson(Map<String, dynamic> j) => TermWords(
        enOne: j['en_one'] as String,
        enMany: j['en_many'] as String?,
        swOne: j['sw_one'] as String?,
        swMany: j['sw_many'] as String?,
        swYour: j['sw_your'] as String?,
      );
}

/// The words in use: the app's defaults, overridden by the organisation and
/// then by the church.
@immutable
class Vocabulary {
  const Vocabulary._(this._words);

  final Map<Term, TermWords> _words;

  static const defaults = Vocabulary._({
    Term.church: TermWords(
        enOne: 'Church',
        enMany: 'Churches',
        swOne: 'Kanisa',
        swMany: 'Makanisa',
        swYour: 'Kanisa lako'),
    Term.branch: TermWords(
        enOne: 'Branch',
        enMany: 'Branches',
        swOne: 'Tawi',
        swMany: 'Matawi',
        swYour: 'Tawi lako'),
    Term.cell: TermWords(
        enOne: 'Cell',
        enMany: 'Cells',
        swOne: 'Seli',
        swMany: 'Seli',
        swYour: 'Seli yako'),
    Term.group: TermWords(
        enOne: 'Fellowship group',
        enMany: 'Fellowship groups',
        swOne: 'Kikundi',
        swMany: 'Vikundi',
        swYour: 'Kikundi chako'),
    Term.department: TermWords(
        enOne: 'Department',
        enMany: 'Departments',
        swOne: 'Idara',
        swMany: 'Idara',
        swYour: 'Idara yako'),
    Term.member: TermWords(
        enOne: 'Member',
        enMany: 'Members',
        swOne: 'Mshirika',
        swMany: 'Washirika',
        swYour: 'Mshirika wako'),
    Term.seniorPastor: TermWords(
        enOne: 'Senior Pastor',
        enMany: 'Senior Pastors',
        swOne: 'Mchungaji Kiongozi',
        swMany: 'Wachungaji Viongozi',
        swYour: 'Mchungaji Kiongozi wako'),
  });

  /// The vocabulary of the member's church, or of the organisation a
  /// dedicated build belongs to. Defaults until one is known.
  static Vocabulary current = defaults;

  /// Defaults overridden by the server's words (`fn_terms`: the
  /// organisation's, then the church's).
  factory Vocabulary.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return defaults;
    final words = Map<Term, TermWords>.of(defaults._words);
    for (final term in Term.values) {
      final row = json[term.code];
      if (row is Map && (row['en_one'] as String?)?.trim().isNotEmpty == true) {
        words[term] = TermWords.fromJson(row.cast<String, dynamic>());
      }
    }
    return Vocabulary._(words);
  }

  TermWords operator [](Term term) => _words[term]!;

  /// "Cell" / "Seli".
  String one(BuildContext context, Term term) =>
      isSwahili(context) ? this[term].swOne : this[term].enOne;

  /// "Cells" / "Seli".
  String many(BuildContext context, Term term) =>
      isSwahili(context) ? this[term].swMany : this[term].enMany;

  /// "Your cell" / "Seli yako".
  String your(BuildContext context, Term term) => isSwahili(context)
      ? this[term].swYour
      : 'Your ${_lower(this[term].enOne)}';

  /// Lower case for use inside a sentence ("join a cell"). Words that are
  /// titles keep their capitals ("the Senior Pastor", "the Bishop").
  String inSentence(BuildContext context, Term term, {bool plural = false}) {
    final word = plural ? many(context, term) : one(context, term);
    return term == Term.seniorPastor ? word : _lower(word);
  }

  /// "a cell", "an elder group": English needs the article to agree.
  String aOrAn(BuildContext context, Term term) {
    final word = inSentence(context, term);
    if (isSwahili(context)) return word;
    return '${'aeiou'.contains(word[0].toLowerCase()) ? 'an' : 'a'} $word';
  }

  static String _lower(String word) =>
      word.isEmpty ? word : word[0].toLowerCase() + word.substring(1);
}

/// Shorthand for the vocabulary in use.
Vocabulary get vocab => Vocabulary.current;
