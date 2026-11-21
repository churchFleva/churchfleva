import 'package:flutter/foundation.dart';

import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';

List<Map<String, dynamic>> _maps(Object? v) => [
      for (final x in (v as List?) ?? const [])
        (x as Map).cast<String, dynamic>()
    ];

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// A committee in a unit's list.
@immutable
class CommitteeSummary {
  const CommitteeSummary({
    required this.id,
    required this.name,
    this.type = 'general',
    this.description = '',
    this.isActive = true,
    this.chair,
    this.members = 0,
  });

  final String id;
  final String name;
  final String type;
  final String description;
  final bool isActive;
  final String? chair;
  final int members;

  factory CommitteeSummary.fromJson(Map<String, dynamic> j) => CommitteeSummary(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? 'general',
        description: j['description'] as String? ?? '',
        isActive: j['is_active'] != false,
        chair: j['chair'] as String?,
        members: (j['members'] as num?)?.toInt() ?? 0,
      );
}

/// A unit's committees (`unit_committees`).
@immutable
class UnitCommittees {
  const UnitCommittees(
      {required this.unitId,
      this.unit = '',
      this.canManage = false,
      this.committees = const []});

  final String unitId;
  final String unit;
  final bool canManage;
  final List<CommitteeSummary> committees;

  factory UnitCommittees.fromJson(Map<String, dynamic> j) => UnitCommittees(
        unitId: j['unit_id'] as String,
        unit: j['unit'] as String? ?? '',
        canManage: j['can_manage'] == true,
        committees: [
          for (final c in _maps(j['committees'])) CommitteeSummary.fromJson(c)
        ],
      );
}

/// A title a seat can carry: Chairman, Secretary, Member…
@immutable
class CommitteeTitle {
  const CommitteeTitle(
      {required this.id,
      required this.name,
      this.nameSw = '',
      this.category = 'custom'});

  final String id;
  final String name;
  final String nameSw;

  /// chairman, vice_chairman, secretary, treasurer, or custom (Member):
  /// officers have one holder at a time.
  final String category;

  bool get isOfficer => category != 'custom';

  factory CommitteeTitle.fromJson(Map<String, dynamic> j) => CommitteeTitle(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        nameSw: j['name_sw'] as String? ?? '',
        category: j['category'] as String? ?? 'custom',
      );
}

/// Someone's seat, current or past.
@immutable
class CommitteeSeat {
  const CommitteeSeat({
    this.seatId,
    this.personId,
    required this.name,
    required this.title,
    this.titleSw = '',
    this.category = 'custom',
    this.since,
    this.until,
  });

  final String? seatId;
  final String? personId;
  final String name;
  final String title;
  final String titleSw;
  final String category;
  final DateTime? since;
  final DateTime? until;

  factory CommitteeSeat.fromJson(Map<String, dynamic> j) => CommitteeSeat(
        seatId: j['seat_id'] as String?,
        personId: j['person_id'] as String?,
        name: j['name'] as String? ?? '',
        title: j['title'] as String? ?? '',
        titleSw: j['title_sw'] as String? ?? '',
        category: j['category'] as String? ?? 'custom',
        since: _date(j['since'] ?? j['from']),
        until: _date(j['to']),
      );
}

/// One committee (`committee`).
@immutable
class Committee {
  const Committee({
    required this.id,
    required this.name,
    this.type = 'general',
    this.description = '',
    this.isActive = true,
    required this.unitId,
    this.unit = '',
    this.churchId,
    this.canManage = false,
    this.titles = const [],
    this.seats = const [],
    this.history = const [],
  });

  final String id;
  final String name;
  final String type;
  final String description;
  final bool isActive;
  final String unitId;
  final String unit;
  final String? churchId;
  final bool canManage;
  final List<CommitteeTitle> titles;
  final List<CommitteeSeat> seats;
  final List<CommitteeSeat> history;

  factory Committee.fromJson(Map<String, dynamic> j) => Committee(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? 'general',
        description: j['description'] as String? ?? '',
        isActive: j['is_active'] != false,
        unitId: j['unit_id'] as String,
        unit: j['unit'] as String? ?? '',
        churchId: j['church_id'] as String?,
        canManage: j['can_manage'] == true,
        titles: [
          for (final t in _maps(j['titles'])) CommitteeTitle.fromJson(t)
        ],
        seats: [for (final s in _maps(j['seats'])) CommitteeSeat.fromJson(s)],
        history: [
          for (final s in _maps(j['history'])) CommitteeSeat.fromJson(s)
        ],
      );
}

/// Committees at any unit (docs/committees.md).
abstract class CommitteesRepository {
  static CommitteesRepository get instance =>
      OnboardingRepository.instance.isSample
          ? SampleCommitteesRepository.shared
          : SupabaseCommitteesRepository();

  Future<UnitCommittees> unitCommittees(String unitId);
  Future<Committee> committee(String id);

  /// Creates (no [id]) or edits a committee. Returns its id.
  Future<String> save(String unitId,
      {String? id,
      required String name,
      String type = 'general',
      String description = ''});

  /// People who may be given a seat: (person id, name, church).
  Future<List<(String, String, String)>> candidates(String committeeId,
      {String? query});
  Future<void> setSeat(String committeeId, String personId, String titleId);
  Future<void> endSeat(String seatId);
  Future<void> setActive(String committeeId, bool active);
}

class SupabaseCommitteesRepository implements CommitteesRepository {
  final _db = SupabaseOnboardingRepository();

  Map<String, dynamic> _map(Object? r) => (r as Map).cast<String, dynamic>();

  @override
  Future<UnitCommittees> unitCommittees(String unitId) async =>
      UnitCommittees.fromJson(
          _map(await _db.rpc('unit_committees', {'p_unit': unitId})));

  @override
  Future<Committee> committee(String id) async =>
      Committee.fromJson(_map(await _db.rpc('committee', {'p_committee': id})));

  @override
  Future<String> save(String unitId,
          {String? id,
          required String name,
          String type = 'general',
          String description = ''}) async =>
      await _db.rpc<dynamic>('save_committee', {
        'p_unit': unitId,
        'p': {
          if (id != null) 'id': id,
          'name': name,
          'type': type,
          'description': description
        },
      }) as String;

  @override
  Future<List<(String, String, String)>> candidates(String committeeId,
          {String? query}) async =>
      [
        for (final c in _maps(await _db.rpc('committee_candidates',
            {'p_committee': committeeId, 'p_query': query})))
          (
            c['person_id'] as String,
            c['name'] as String? ?? '',
            c['church'] as String? ?? ''
          )
      ];

  @override
  Future<void> setSeat(String committeeId, String personId, String titleId) =>
      _db.rpc<dynamic>('set_committee_seat', {
        'p_committee': committeeId,
        'p_person': personId,
        'p_title': titleId
      });

  @override
  Future<void> endSeat(String seatId) =>
      _db.rpc<dynamic>('end_committee_seat', {'p_seat': seatId});

  @override
  Future<void> setActive(String committeeId, bool active) => _db.rpc<dynamic>(
      'set_committee_active', {'p_committee': committeeId, 'p_active': active});
}

/// Sample: Boko has a finance committee chaired by Grace; the viewer runs
/// the church.
class SampleCommitteesRepository implements CommitteesRepository {
  SampleCommitteesRepository._() {
    reset();
  }

  static final shared = SampleCommitteesRepository._();
  static const _delay = Duration(milliseconds: 120);

  static const _titles = [
    CommitteeTitle(
        id: 't-chair',
        name: 'Chairman',
        nameSw: 'Mwenyekiti',
        category: 'chairman'),
    CommitteeTitle(
        id: 't-vice',
        name: 'Vice chairman',
        nameSw: 'Makamu mwenyekiti',
        category: 'vice_chairman'),
    CommitteeTitle(
        id: 't-sec',
        name: 'Secretary',
        nameSw: 'Katibu',
        category: 'secretary'),
    CommitteeTitle(
        id: 't-treas',
        name: 'Treasurer',
        nameSw: 'Mweka hazina',
        category: 'treasurer'),
    CommitteeTitle(id: 't-member', name: 'Member', nameSw: 'Mjumbe'),
  ];

  static const _people = [
    ('p-grace', 'Grace Anna Mollel', 'KLPT Bethelehemu Boko'),
    ('p-daudi', 'Daudi Swai', 'KLPT Bethelehemu Boko'),
    ('p-agnes', 'Agnes Mushi', 'KLPT Bethelehemu Boko'),
    ('p-baraka', 'Baraka Minja', 'KLPT Bethelehemu Boko'),
    ('p-peter', 'Peter Swai', 'KLPT Bethelehemu Boko'),
  ];

  // committee id → (unit, name, type, description, active)
  final Map<String, (String, String, String, String, bool)> _committees = {};

  // seat id → (committee, person, title, since, until)
  final Map<String, (String, String, String, DateTime, DateTime?)> _seats = {};
  int _next = 0;

  void reset() {
    _next = 0;
    _committees
      ..clear()
      ..['cm-finance'] = (
        'u-boko',
        'Finance committee',
        'finance',
        'Budgets, offerings and spending.',
        true
      );
    _seats
      ..clear()
      ..['s1'] =
          ('cm-finance', 'p-grace', 't-chair', DateTime(2025, 1, 12), null)
      ..['s2'] = ('cm-finance', 'p-agnes', 't-sec', DateTime(2025, 1, 12), null)
      ..['s3'] =
          ('cm-finance', 'p-daudi', 't-member', DateTime(2025, 1, 12), null)
      ..['s0'] = (
        'cm-finance',
        'p-baraka',
        't-chair',
        DateTime(2022, 1, 9),
        DateTime(2025, 1, 12)
      );
  }

  String _name(String person) => _people
      .firstWhere((p) => p.$1 == person, orElse: () => (person, person, ''))
      .$2;
  CommitteeTitle _title(String id) => _titles.firstWhere((t) => t.id == id);

  CommitteeSeat _seat(String id) {
    final s = _seats[id]!;
    final t = _title(s.$3);
    return CommitteeSeat(
      seatId: id,
      personId: s.$2,
      name: _name(s.$2),
      title: t.name,
      titleSw: t.nameSw,
      category: t.category,
      since: s.$4,
      until: s.$5,
    );
  }

  @override
  Future<UnitCommittees> unitCommittees(String unitId) async {
    await Future<void>.delayed(_delay);
    return UnitCommittees(
      unitId: unitId,
      unit: unitId == 'u-boko' ? 'KLPT Bethelehemu Boko' : 'KLPT Tanzania',
      canManage: true,
      committees: [
        for (final e in _committees.entries)
          if (e.value.$1 == unitId)
            CommitteeSummary(
              id: e.key,
              name: e.value.$2,
              type: e.value.$3,
              description: e.value.$4,
              isActive: e.value.$5,
              chair: [
                for (final s in _seats.entries)
                  if (s.value.$1 == e.key &&
                      s.value.$5 == null &&
                      s.value.$3 == 't-chair')
                    _name(s.value.$2)
              ].firstOrNull,
              members: _seats.values
                  .where((s) => s.$1 == e.key && s.$5 == null)
                  .length,
            ),
      ],
    );
  }

  @override
  Future<Committee> committee(String id) async {
    await Future<void>.delayed(_delay);
    final c = _committees[id];
    if (c == null) throw const OnboardingException('not_found');
    int order(CommitteeSeat s) => _titles
        .indexWhere((t) => t.category == s.category && t.name == s.title);
    final current = [
      for (final e in _seats.entries)
        if (e.value.$1 == id && e.value.$5 == null) _seat(e.key)
    ]..sort((a, b) => order(a) != order(b)
        ? order(a).compareTo(order(b))
        : a.name.compareTo(b.name));
    final past = [
      for (final e in _seats.entries)
        if (e.value.$1 == id && e.value.$5 != null) _seat(e.key)
    ]..sort((a, b) => b.until!.compareTo(a.until!));
    return Committee(
      id: id,
      name: c.$2,
      type: c.$3,
      description: c.$4,
      isActive: c.$5,
      unitId: c.$1,
      unit: c.$1 == 'u-boko' ? 'KLPT Bethelehemu Boko' : 'KLPT Tanzania',
      churchId: c.$1 == 'u-boko' ? 'c-boko' : null,
      canManage: true,
      titles: _titles,
      seats: current,
      history: past,
    );
  }

  @override
  Future<String> save(String unitId,
      {String? id,
      required String name,
      String type = 'general',
      String description = ''}) async {
    await Future<void>.delayed(_delay);
    if (_committees.entries.any((e) =>
        e.key != id &&
        e.value.$1 == unitId &&
        e.value.$2.toLowerCase() == name.toLowerCase())) {
      throw const OnboardingException('name_taken');
    }
    final key = id ?? 'cm-new${_next++}';
    final active = _committees[key]?.$5 ?? true;
    _committees[key] = (unitId, name, type, description, active);
    return key;
  }

  @override
  Future<List<(String, String, String)>> candidates(String committeeId,
      {String? query}) async {
    await Future<void>.delayed(_delay);
    final q = (query ?? '').trim().toLowerCase();
    final seated = {
      for (final s in _seats.values)
        if (s.$1 == committeeId && s.$5 == null) s.$2
    };
    return [
      for (final p in _people)
        if (!seated.contains(p.$1) &&
            (q.isEmpty || p.$2.toLowerCase().contains(q)))
          p
    ];
  }

  @override
  Future<void> setSeat(
      String committeeId, String personId, String titleId) async {
    await Future<void>.delayed(_delay);
    if (!_committees[committeeId]!.$5)
      throw const OnboardingException('committee_closed');
    final officer = _title(titleId).isOfficer;
    final now = DateTime.now();
    for (final e in _seats.entries.toList()) {
      final s = e.value;
      if (s.$1 == committeeId &&
          s.$5 == null &&
          (s.$2 == personId || (officer && s.$3 == titleId))) {
        _seats[e.key] = (s.$1, s.$2, s.$3, s.$4, now);
      }
    }
    _seats['s-new${_next++}'] = (committeeId, personId, titleId, now, null);
  }

  @override
  Future<void> endSeat(String seatId) async {
    await Future<void>.delayed(_delay);
    final s = _seats[seatId]!;
    _seats[seatId] = (s.$1, s.$2, s.$3, s.$4, DateTime.now());
  }

  @override
  Future<void> setActive(String committeeId, bool active) async {
    await Future<void>.delayed(_delay);
    final c = _committees[committeeId]!;
    _committees[committeeId] = (c.$1, c.$2, c.$3, c.$4, active);
    if (!active) {
      for (final e in _seats.entries.toList()) {
        if (e.value.$1 == committeeId && e.value.$5 == null)
          await endSeat(e.key);
      }
    }
  }
}
