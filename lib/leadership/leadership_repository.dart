import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';

List<Map<String, dynamic>> _maps(Object? v) => [
      for (final x in (v as List?) ?? const [])
        (x as Map).cast<String, dynamic>()
    ];

/// A title's place in the platform's fixed categories (docs/leadership.md).
@immutable
class LeadershipCategory {
  const LeadershipCategory({
    required this.code,
    required this.label,
    required this.labelSw,
    this.scope = '',
  });

  final String code;
  final String label;
  final String labelSw;

  /// `local_church`, `above_church`, `cell_zone` or empty (any).
  final String scope;

  factory LeadershipCategory.fromJson(Map<String, dynamic> j) =>
      LeadershipCategory(
        code: j['code'] as String,
        label: j['label'] as String? ?? '',
        labelSw: j['label_sw'] as String? ?? j['label'] as String? ?? '',
        scope: j['scope'] as String? ?? '',
      );
}

/// Where a title's holder may come from at a unit.
enum TitleOrigins {
  /// This church's members only (pastors, elders, deacons, team leaders).
  church,

  /// Anyone in the organisation (levels above the church).
  domain,

  /// Anyone in the organisation, or an officer without an account.
  domainOrExternal;

  static TitleOrigins fromCode(String? c) => switch (c) {
        'domain' => domain,
        'domain_or_external' => domainOrExternal,
        _ => church,
      };
}

@immutable
class LeadershipTitle {
  const LeadershipTitle({
    required this.id,
    required this.title,
    this.titleSw,
    this.category,
    this.categoryLabel = '',
    this.scope = 'local_church',
    this.singular = false,
    this.churchOnly = false,
    this.origins = TitleOrigins.church,
    this.holders = 0,
    this.editable = false,
  });

  final String id;
  final String title;
  final String? titleSw;
  final String? category;
  final String categoryLabel;

  /// `local_church` or `above_church`.
  final String scope;

  /// One holder at a time.
  final bool singular;

  /// A church's own title.
  final bool churchOnly;
  final TitleOrigins origins;
  final int holders;
  final bool editable;

  factory LeadershipTitle.fromJson(Map<String, dynamic> j) => LeadershipTitle(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        titleSw: j['title_sw'] as String?,
        category: j['category'] as String?,
        categoryLabel: j['category_label'] as String? ?? '',
        scope: j['scope'] as String? ?? 'local_church',
        singular: j['singular'] == true,
        churchOnly: j['church_only'] == true,
        origins: TitleOrigins.fromCode(j['origins'] as String?),
        holders: (j['holders'] as num?)?.toInt() ?? 0,
        editable: j['editable'] == true,
      );
}

/// Someone holding a title at the unit now.
@immutable
class LeaderAssignment {
  const LeaderAssignment({
    required this.assignmentId,
    this.personId,
    required this.name,
    this.external = false,
    required this.titleId,
    required this.title,
    this.titleSw,
    this.since,
    this.fromChurch,
  });

  final String assignmentId;
  final String? personId;
  final String name;

  /// An officer without an account.
  final bool external;
  final String titleId;
  final String title;
  final String? titleSw;
  final DateTime? since;

  /// Their church, when it isn't this one.
  final String? fromChurch;

  factory LeaderAssignment.fromJson(Map<String, dynamic> j) => LeaderAssignment(
        assignmentId: j['assignment_id'] as String,
        personId: j['person_id'] as String?,
        name: j['name'] as String? ?? '',
        external: j['external'] == true,
        titleId: j['title_id'] as String,
        title: j['title'] as String? ?? '',
        titleSw: j['title_sw'] as String?,
        since: DateTime.tryParse(j['since'] as String? ?? ''),
        fromChurch: j['from_church'] as String?,
      );
}

/// A church's department, group or cell and its officers.
@immutable
class TeamOfficers {
  const TeamOfficers({
    required this.kind,
    required this.id,
    required this.name,
    this.leader,
    this.officers = const [],
  });

  /// `department`, `group` or `cell`.
  final String kind;
  final String id;
  final String name;

  /// (person id, name).
  final (String, String)? leader;

  /// (person id, name, role: vice / secretary / treasurer).
  final List<(String, String, String)> officers;

  factory TeamOfficers.fromJson(Map<String, dynamic> j) {
    final l = j['leader'];
    return TeamOfficers(
      kind: j['kind'] as String,
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      leader: l is Map
          ? (l['person_id'] as String, l['name'] as String? ?? '')
          : null,
      officers: [
        for (final o in _maps(j['officers']))
          (
            o['person_id'] as String,
            o['name'] as String? ?? '',
            o['role'] as String? ?? ''
          )
      ],
    );
  }
}

/// Everything the Leadership screen shows for one unit.
@immutable
class LeadershipOverview {
  const LeadershipOverview({
    required this.unitId,
    required this.unitName,
    required this.level,
    required this.domainId,
    this.organisation = '',
    this.churchId,
    this.canManageTitles = false,
    this.leaders = const [],
    this.titles = const [],
    this.history = const [],
    this.teams = const [],
    this.children = const [],
  });

  final String unitId;
  final String unitName;
  final String level;
  final String domainId;
  final String organisation;
  final String? churchId;
  final bool canManageTitles;
  final List<LeaderAssignment> leaders;

  /// Titles that may be given here.
  final List<LeadershipTitle> titles;

  /// Past terms: (name, title, since, until).
  final List<(String, String, DateTime?, DateTime?)> history;
  final List<TeamOfficers> teams;

  /// Units directly below: (id, name, level, is a church).
  final List<(String, String, String, bool)> children;

  bool get isChurch => churchId != null;

  factory LeadershipOverview.fromJson(Map<String, dynamic> j) {
    final u = (j['unit'] as Map).cast<String, dynamic>();
    return LeadershipOverview(
      unitId: u['id'] as String,
      unitName: u['name'] as String? ?? '',
      level: u['level'] as String? ?? '',
      domainId: u['domain_id'] as String,
      organisation: u['organisation'] as String? ?? '',
      churchId: u['church_id'] as String?,
      canManageTitles: j['can_manage_titles'] == true,
      leaders: [
        for (final l in _maps(j['leaders'])) LeaderAssignment.fromJson(l)
      ],
      titles: [for (final t in _maps(j['titles'])) LeadershipTitle.fromJson(t)],
      history: [
        for (final h in _maps(j['history']))
          (
            h['name'] as String? ?? '',
            h['title'] as String? ?? '',
            DateTime.tryParse(h['since'] as String? ?? ''),
            DateTime.tryParse(h['until'] as String? ?? ''),
          )
      ],
      teams: [for (final t in _maps(j['teams'])) TeamOfficers.fromJson(t)],
      children: [
        for (final c in _maps(j['children']))
          (
            c['id'] as String,
            c['name'] as String? ?? '',
            c['level'] as String? ?? '',
            c['is_church'] == true
          )
      ],
    );
  }
}

/// Someone who may be given a title.
@immutable
class LeaderCandidate {
  const LeaderCandidate({
    required this.personId,
    required this.name,
    this.church = '',
    this.sameChurch = true,
  });

  final String personId;
  final String name;
  final String church;
  final bool sameChurch;

  factory LeaderCandidate.fromJson(Map<String, dynamic> j) => LeaderCandidate(
        personId: j['person_id'] as String,
        name: j['name'] as String? ?? '',
        church: j['church'] as String? ?? '',
        sameChurch: j['same_church'] == true,
      );
}

/// An officer without an account.
@immutable
class ExternalOfficer {
  const ExternalOfficer({required this.name, this.phone = '', this.email = ''});

  final String name;
  final String phone;
  final String email;

  Map<String, dynamic> toJson() =>
      {'name': name, 'phone': phone, 'email': email};
}

/// What assigning did: assigned (possibly replacing someone), or the title
/// is held and [takenBy] must be confirmed before replacing.
@immutable
class AssignResult {
  const AssignResult({this.replaced, this.takenBy});

  final String? replaced;
  final String? takenBy;

  bool get needsConfirm => takenBy != null;
}

/// The organisation's titles, as the Titles screen lists them.
@immutable
class TitleList {
  const TitleList({this.canEditShared = false, this.titles = const []});

  final bool canEditShared;
  final List<LeadershipTitle> titles;

  factory TitleList.fromJson(Map<String, dynamic> j) => TitleList(
        canEditShared: j['can_edit_shared'] == true,
        titles: [
          for (final t in _maps(j['titles'])) LeadershipTitle.fromJson(t)
        ],
      );
}

/// A title being added or edited.
@immutable
class TitleDraft {
  const TitleDraft({
    this.id,
    required this.title,
    this.titleSw = '',
    required this.category,
    this.aboveChurch = false,
    this.singular = false,
  });

  final String? id;
  final String title;
  final String titleSw;
  final String category;
  final bool aboveChurch;
  final bool singular;
}

/// One person's term in a title or team role.
@immutable
class HistoryTerm {
  const HistoryTerm({
    this.personId,
    required this.name,
    this.since,
    this.until,
    this.current = false,
    this.note = '',
  });

  final String? personId;
  final String name;
  final DateTime? since;
  final DateTime? until;
  final bool current;

  /// Left when the term ended; managers only.
  final String note;

  factory HistoryTerm.fromJson(Map<String, dynamic> j) => HistoryTerm(
        personId: j['person_id'] as String?,
        name: j['name'] as String? ?? '',
        since: DateTime.tryParse(j['since'] as String? ?? ''),
        until: DateTime.tryParse(j['until'] as String? ?? ''),
        current: j['current'] == true,
        note: j['note'] as String? ?? '',
      );
}

/// Who held each title (a church or level) or role (a team), current
/// holders first (docs/leadership.md, "History").
@immutable
class LeadershipHistory {
  const LeadershipHistory({required this.name, this.groups = const []});

  final String name;

  /// (title, Swahili title, terms). For a team the title is its role code:
  /// leader, vice, secretary, treasurer.
  final List<(String, String, List<HistoryTerm>)> groups;

  factory LeadershipHistory.fromJson(Map<String, dynamic> j) =>
      LeadershipHistory(
        name: j['name'] as String? ?? '',
        groups: [
          for (final g in _maps(j['groups']))
            (
              g['title'] as String? ?? '',
              g['title_sw'] as String? ?? g['title'] as String? ?? '',
              [for (final h in _maps(g['holders'])) HistoryTerm.fromJson(h)],
            )
        ],
      );
}

/// Leadership management (docs/leadership.md).
abstract class LeadershipRepository {
  static LeadershipRepository get instance =>
      OnboardingRepository.instance.isSample
          ? SampleLeadershipRepository.shared
          : SupabaseLeadershipRepository();

  /// The unit to start at: an organisation's top ([domainId]), else the
  /// caller's church.
  Future<String> homeUnit({String? domainId});
  Future<LeadershipOverview> overview(String unitId);
  Future<List<LeaderCandidate>> candidates(String unitId, String titleId,
      {String? query});

  /// Gives [titleId] to [personId] or [external]. Without [replace], a held
  /// single-holder title comes back as [AssignResult.takenBy].
  Future<AssignResult> assign(String unitId, String titleId,
      {String? personId, ExternalOfficer? external, bool replace = false});
  Future<void> end(String assignmentId, {String? note});
  Future<List<LeadershipCategory>> categories();
  Future<TitleList> titles(String domainId, {String? churchUnitId});

  /// Saves a shared title ([domainId]) or a church's own ([churchUnitId]).
  Future<void> saveTitle(TitleDraft draft,
      {required String domainId, String? churchUnitId});
  Future<void> retireTitle(String titleId);

  /// [role]: leader, vice, secretary, treasurer, or none.
  Future<void> setTeamOfficer(
      String kind, String teamId, String personId, String role);

  /// A church's or level's history ([unitId]), or a team's ([teamKind] and
  /// [teamId]).
  Future<LeadershipHistory> history(
      {String? unitId, String? teamKind, String? teamId});
}

class SupabaseLeadershipRepository implements LeadershipRepository {
  final _db = SupabaseOnboardingRepository();

  Map<String, dynamic> _map(Object? r) => (r as Map).cast<String, dynamic>();

  @override
  Future<String> homeUnit({String? domainId}) async =>
      _map(await _db.rpc('leadership_home', {'p_domain': domainId}))['unit_id']
          as String;

  @override
  Future<LeadershipOverview> overview(String unitId) async =>
      LeadershipOverview.fromJson(
          _map(await _db.rpc('leadership_overview', {'p_unit': unitId})));

  @override
  Future<List<LeaderCandidate>> candidates(String unitId, String titleId,
          {String? query}) async =>
      [
        for (final c in _maps(await _db.rpc('leadership_candidates',
            {'p_unit': unitId, 'p_title': titleId, 'p_query': query})))
          LeaderCandidate.fromJson(c)
      ];

  @override
  Future<AssignResult> assign(String unitId, String titleId,
      {String? personId,
      ExternalOfficer? external,
      bool replace = false}) async {
    try {
      final r = _map(await _db.rpc('assign_leader', {
        'p_unit': unitId,
        'p_title': titleId,
        'p_person': personId,
        'p_external': external?.toJson(),
        'p_replace': replace,
      }));
      return AssignResult(replaced: r['replaced'] as String?);
    } on OnboardingException catch (e) {
      if (e.code == 'title_taken') {
        final cause = e.cause;
        return AssignResult(
            takenBy: cause is PostgrestException
                ? (cause.details as String? ?? '')
                : '');
      }
      rethrow;
    }
  }

  @override
  Future<void> end(String assignmentId, {String? note}) => _db.rpc<dynamic>(
      'end_leadership', {'p_assignment': assignmentId, 'p_note': note});

  @override
  Future<List<LeadershipCategory>> categories() async => [
        for (final c in _maps(await _db.rpc('leadership_categories')))
          LeadershipCategory.fromJson(c)
      ];

  @override
  Future<TitleList> titles(String domainId, {String? churchUnitId}) async =>
      TitleList.fromJson(_map(await _db.rpc('leadership_titles_list',
          {'p_domain': domainId, 'p_church_unit': churchUnitId})));

  @override
  Future<void> saveTitle(TitleDraft d,
          {required String domainId, String? churchUnitId}) =>
      _db.rpc<dynamic>('save_leadership_title', {
        'p': {
          'id': d.id,
          'domain_id': domainId,
          'church_unit_id': churchUnitId,
          'title': d.title,
          'title_sw': d.titleSw,
          'category': d.category,
          'level_scope': d.aboveChurch ? 'above_church' : 'local_church',
          'singular': d.singular,
        }
      });

  @override
  Future<void> retireTitle(String titleId) =>
      _db.rpc<dynamic>('retire_leadership_title', {'p_title': titleId});

  @override
  Future<void> setTeamOfficer(
          String kind, String teamId, String personId, String role) =>
      _db.rpc<dynamic>('set_team_officer', {
        'p_kind': kind,
        'p_team': teamId,
        'p_person': personId,
        'p_role': role,
      });

  @override
  Future<LeadershipHistory> history(
          {String? unitId, String? teamKind, String? teamId}) async =>
      LeadershipHistory.fromJson(_map(unitId != null
          ? await _db.rpc('unit_leadership_history', {'p_unit': unitId})
          : await _db.rpc('team_leadership_history',
              {'p_kind': teamKind, 'p_team': teamId})));
}

/// Sample data for the design preview: the viewer runs KLPT Bethelehemu
/// Boko (and KLPT), as on the live sample.
class SampleLeadershipRepository implements LeadershipRepository {
  SampleLeadershipRepository._();

  static final shared = SampleLeadershipRepository._();
  static const _delay = Duration(milliseconds: 150);

  final Map<String, LeadershipOverview> _units = {};
  final List<LeadershipTitle> _titles = [];
  int _next = 0;

  static const _church = [
    LeadershipTitle(
        id: 't-sp',
        title: 'Senior Pastor',
        titleSw: 'Mchungaji Kiongozi',
        category: 'pastoral_position',
        categoryLabel: 'Pastoral — positions',
        singular: true),
    LeadershipTitle(
        id: 't-ap',
        title: 'Assistant Pastor',
        titleSw: 'Mchungaji Msaidizi',
        category: 'pastoral_position',
        categoryLabel: 'Pastoral — positions'),
    LeadershipTitle(
        id: 't-el',
        title: 'Elder',
        titleSw: 'Mzee wa Kanisa',
        category: 'elder',
        categoryLabel: 'Elders'),
    LeadershipTitle(
        id: 't-de',
        title: 'Deacon',
        titleSw: 'Shemasi',
        category: 'deacon',
        categoryLabel: 'Deacons'),
    LeadershipTitle(
        id: 't-cs',
        title: 'Church Secretary',
        titleSw: 'Katibu wa Kanisa',
        category: 'administrative',
        categoryLabel: 'Administrative officers',
        singular: true,
        origins: TitleOrigins.domainOrExternal),
  ];

  static const _level = [
    LeadershipTitle(
        id: 't-bp',
        title: 'Bishop',
        titleSw: 'Askofu',
        category: 'oversight_episcopal',
        categoryLabel: 'Oversight / Episcopal',
        scope: 'above_church',
        singular: true,
        origins: TitleOrigins.domain),
    LeadershipTitle(
        id: 't-ps',
        title: 'Province Secretary',
        titleSw: 'Katibu wa Jimbo',
        category: 'administrative',
        categoryLabel: 'Administrative officers',
        scope: 'above_church',
        singular: true,
        origins: TitleOrigins.domainOrExternal),
  ];

  static LeaderAssignment _a(
          String id, String person, String name, LeadershipTitle t) =>
      LeaderAssignment(
          assignmentId: id,
          personId: person,
          name: name,
          titleId: t.id,
          title: t.title,
          titleSw: t.titleSw,
          since: DateTime(2025, 10, 16));

  void reset() {
    _next = 0;
    _titles
      ..clear()
      ..addAll([
        for (final t in [..._level, ..._church])
          LeadershipTitle(
              id: t.id,
              title: t.title,
              titleSw: t.titleSw,
              category: t.category,
              categoryLabel: t.categoryLabel,
              scope: t.scope,
              singular: t.singular,
              holders: 1,
              editable: true),
      ]);
    _units
      ..clear()
      ..['u-boko'] = LeadershipOverview(
        unitId: 'u-boko',
        unitName: 'KLPT Bethelehemu Boko',
        level: 'Church',
        domainId: 'preview',
        organisation: 'KLPT',
        churchId: 'c-boko',
        canManageTitles: true,
        leaders: [
          _a('a1', 'p-samson', 'Samson Mollel', _church[0]),
          _a('a2', 'p-ruth', 'Ruth Mbwambo', _church[1]),
          _a('a3', 'p-grace', 'Grace Anna Mollel', _church[2]),
          _a('a4', 'p-joseph', 'Joseph Mollel', _church[3]),
          _a('a5', 'p-agnes', 'Agnes Mushi', _church[4]),
        ],
        titles: _church,
        history: [
          (
            'Peter Massawe',
            'Senior Pastor',
            DateTime(2019, 1, 6),
            DateTime(2025, 10, 15)
          )
        ],
        teams: const [
          TeamOfficers(
              kind: 'cell',
              id: 'x-bethany',
              name: 'Bethany',
              leader: ('p-neema', 'Neema Kileo')),
          TeamOfficers(
              kind: 'department',
              id: 'd-worship',
              name: 'Worship & Music',
              leader: ('p-daudi', 'Daudi Swai'),
              officers: [('p-neema', 'Neema Kileo', 'secretary')]),
          TeamOfficers(kind: 'group', id: 'g-youth', name: 'Youth'),
        ],
      )
      ..['u-national'] = const LeadershipOverview(
        unitId: 'u-national',
        unitName: 'KLPT Tanzania',
        level: 'National',
        domainId: 'preview',
        organisation: 'KLPT',
        canManageTitles: true,
        titles: _level,
        children: [
          ('u-dar', 'Dar es Salaam', 'Province', false),
          ('u-pwani', 'Pwani', 'Province', false),
        ],
      )
      ..['u-dar'] = LeadershipOverview(
        unitId: 'u-dar',
        unitName: 'Dar es Salaam',
        level: 'Province',
        domainId: 'preview',
        organisation: 'KLPT',
        canManageTitles: true,
        leaders: [
          _a('a6', 'p-elias', 'Elias Kaaya', _level[0]),
          _a('a7', 'p-mary', 'Mary Lyimo', _level[1]),
        ],
        titles: _level,
        children: const [('u-boko', 'KLPT Bethelehemu Boko', 'Church', true)],
      );
  }

  LeadershipOverview _get(String id) {
    if (_units.isEmpty) reset();
    final u = _units[id];
    if (u == null) throw const OnboardingException('not_found');
    return u;
  }

  LeadershipOverview _with(LeadershipOverview u,
          {List<LeaderAssignment>? leaders,
          List<(String, String, DateTime?, DateTime?)>? history,
          List<TeamOfficers>? teams}) =>
      LeadershipOverview(
        unitId: u.unitId,
        unitName: u.unitName,
        level: u.level,
        domainId: u.domainId,
        organisation: u.organisation,
        churchId: u.churchId,
        canManageTitles: u.canManageTitles,
        leaders: leaders ?? u.leaders,
        titles: u.titles,
        history: history ?? u.history,
        teams: teams ?? u.teams,
        children: u.children,
      );

  @override
  Future<String> homeUnit({String? domainId}) async {
    await Future<void>.delayed(_delay);
    return domainId == null ? 'u-boko' : 'u-national';
  }

  @override
  Future<LeadershipOverview> overview(String unitId) async {
    await Future<void>.delayed(_delay);
    return _get(unitId);
  }

  static const _people = [
    LeaderCandidate(
        personId: 'p-baraka',
        name: 'Baraka Minja',
        church: 'KLPT Bethelehemu Boko'),
    LeaderCandidate(
        personId: 'p-halima',
        name: 'Halima Juma',
        church: 'KLPT Bethelehemu Boko'),
    LeaderCandidate(
        personId: 'p-peter',
        name: 'Peter Swai',
        church: 'KLPT Bethelehemu Boko'),
    LeaderCandidate(
        personId: 'p-ruth',
        name: 'Ruth Mbwambo',
        church: 'KLPT Bethelehemu Boko'),
    LeaderCandidate(
        personId: 'p-daniel',
        name: 'Daniel Mushi',
        church: 'KLPT Kinondoni',
        sameChurch: false),
  ];

  @override
  Future<List<LeaderCandidate>> candidates(String unitId, String titleId,
      {String? query}) async {
    await Future<void>.delayed(_delay);
    final u = _get(unitId);
    final t = u.titles.firstWhere((t) => t.id == titleId);
    final q = (query ?? '').trim().toLowerCase();
    return [
      for (final p in _people)
        if ((t.origins != TitleOrigins.church || p.sameChurch) &&
            (q.isEmpty || p.name.toLowerCase().contains(q)))
          p
    ];
  }

  @override
  Future<AssignResult> assign(String unitId, String titleId,
      {String? personId,
      ExternalOfficer? external,
      bool replace = false}) async {
    await Future<void>.delayed(_delay);
    final u = _get(unitId);
    final t = u.titles.firstWhere((t) => t.id == titleId);
    final held = u.leaders.where((l) => l.titleId == titleId).toList();
    if (personId != null && held.any((l) => l.personId == personId)) {
      throw const OnboardingException('already_holds');
    }
    if (t.singular && held.isNotEmpty && !replace) {
      return AssignResult(takenBy: held.first.name);
    }
    final name = external?.name ??
        _people.firstWhere((p) => p.personId == personId).name;
    final replaced = t.singular && held.isNotEmpty ? held.first : null;
    _units[unitId] = _with(u, leaders: [
      for (final l in u.leaders)
        if (l != replaced) l,
      LeaderAssignment(
          assignmentId: 'n${_next++}',
          personId: personId,
          name: name,
          external: external != null,
          titleId: t.id,
          title: t.title,
          titleSw: t.titleSw,
          since: DateTime.now()),
    ], history: [
      if (replaced != null)
        (replaced.name, replaced.title, replaced.since, DateTime.now()),
      ...u.history,
    ]);
    return AssignResult(replaced: replaced?.name);
  }

  @override
  Future<void> end(String assignmentId, {String? note}) async {
    await Future<void>.delayed(_delay);
    for (final e in _units.entries.toList()) {
      final a = e.value.leaders
          .where((l) => l.assignmentId == assignmentId)
          .firstOrNull;
      if (a == null) continue;
      _units[e.key] = _with(e.value, leaders: [
        for (final l in e.value.leaders)
          if (l != a) l
      ], history: [
        (a.name, a.title, a.since, DateTime.now()),
        ...e.value.history
      ]);
    }
  }

  @override
  Future<List<LeadershipCategory>> categories() async {
    await Future<void>.delayed(_delay);
    return const [
      LeadershipCategory(
          code: 'oversight_episcopal',
          label: 'Oversight / Episcopal',
          labelSw: 'Uangalizi',
          scope: 'above_church'),
      LeadershipCategory(
          code: 'pastoral_position',
          label: 'Pastoral — positions',
          labelSw: 'Uchungaji',
          scope: 'local_church'),
      LeadershipCategory(
          code: 'elder',
          label: 'Elders',
          labelSw: 'Wazee',
          scope: 'local_church'),
      LeadershipCategory(
          code: 'deacon',
          label: 'Deacons',
          labelSw: 'Mashemasi',
          scope: 'local_church'),
      LeadershipCategory(
          code: 'administrative',
          label: 'Administrative officers',
          labelSw: 'Maafisa'),
    ];
  }

  @override
  Future<TitleList> titles(String domainId, {String? churchUnitId}) async {
    await Future<void>.delayed(_delay);
    if (_titles.isEmpty) reset();
    return TitleList(canEditShared: true, titles: List.of(_titles));
  }

  @override
  Future<void> saveTitle(TitleDraft d,
      {required String domainId, String? churchUnitId}) async {
    await Future<void>.delayed(_delay);
    if (_titles.any((t) =>
        t.id != d.id &&
        t.title.toLowerCase() == d.title.trim().toLowerCase())) {
      throw const OnboardingException('title_exists');
    }
    final t = LeadershipTitle(
      id: d.id ?? 't-new${_next++}',
      title: d.title.trim(),
      titleSw: d.titleSw.isEmpty ? null : d.titleSw,
      category: d.category,
      scope: d.aboveChurch ? 'above_church' : 'local_church',
      singular: d.singular,
      churchOnly: churchUnitId != null,
      editable: true,
    );
    final i = _titles.indexWhere((x) => x.id == d.id);
    i < 0 ? _titles.add(t) : _titles[i] = t;
  }

  @override
  Future<void> retireTitle(String titleId) async {
    await Future<void>.delayed(_delay);
    final t = _titles.firstWhere((t) => t.id == titleId);
    if (t.holders > 0) throw const OnboardingException('title_in_use');
    _titles.remove(t);
  }

  @override
  Future<void> setTeamOfficer(
      String kind, String teamId, String personId, String role) async {
    await Future<void>.delayed(_delay);
    final u = _get('u-boko');
    final name =
        _people.where((p) => p.personId == personId).firstOrNull?.name ??
            'Member';
    _units['u-boko'] = _with(u, teams: [
      for (final t in u.teams)
        if (t.id != teamId)
          t
        else
          TeamOfficers(
            kind: t.kind,
            id: t.id,
            name: t.name,
            leader: role == 'leader'
                ? (personId, name)
                : (role == 'none' && t.leader?.$1 == personId
                    ? null
                    : t.leader),
            officers: [
              for (final o in t.officers)
                if (o.$1 != personId) o,
              if (role != 'leader' && role != 'none') (personId, name, role),
            ],
          ),
    ]);
  }

  @override
  Future<LeadershipHistory> history(
      {String? unitId, String? teamKind, String? teamId}) async {
    await Future<void>.delayed(_delay);
    if (unitId != null) {
      final u = _get(unitId);
      return LeadershipHistory(name: u.unitName, groups: [
        for (final t in u.titles)
          if (u.leaders.any((l) => l.titleId == t.id) ||
              u.history.any((h) => h.$2 == t.title))
            (
              t.title,
              t.titleSw ?? t.title,
              [
                for (final l in u.leaders.where((l) => l.titleId == t.id))
                  HistoryTerm(
                      personId: l.personId,
                      name: l.name,
                      since: l.since,
                      current: true),
                for (final h in u.history.where((h) => h.$2 == t.title))
                  HistoryTerm(
                      name: h.$1, since: h.$3, until: h.$4, note: 'Retired'),
              ]
            ),
      ]);
    }
    return LeadershipHistory(name: 'Worship & Music', groups: [
      (
        'leader',
        'leader',
        [
          HistoryTerm(
              personId: 'p-daudi',
              name: 'Daudi Swai',
              since: DateTime(2024, 1, 7),
              current: true),
          HistoryTerm(
              personId: 'p-joseph',
              name: 'Joseph Mollel',
              since: DateTime(2020, 2, 2),
              until: DateTime(2024, 1, 6)),
        ]
      ),
      (
        'secretary',
        'secretary',
        [
          HistoryTerm(
              personId: 'p-neema',
              name: 'Neema Kileo',
              since: DateTime(2024, 1, 7),
              current: true),
        ]
      ),
    ]);
  }
}
