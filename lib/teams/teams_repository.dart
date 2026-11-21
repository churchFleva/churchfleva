import 'package:flutter/foundation.dart';

import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';

List<Map<String, dynamic>> _maps(Object? v) => [
      for (final x in (v as List?) ?? const [])
        (x as Map).cast<String, dynamic>()
    ];

/// The three kinds of team (docs/teams.md).
enum TeamKind {
  department,
  group,
  cell;

  static TeamKind fromCode(String? c) => switch (c) {
        'group' => group,
        'cell' => cell,
        _ => department,
      };
}

/// A team in a unit's list.
@immutable
class TeamSummary {
  const TeamSummary({
    required this.kind,
    required this.id,
    required this.name,
    this.nameSw,
    this.ministry,
    this.leader,
    this.members = 0,
    this.selfJoin = false,
    this.approval = true,
    this.mine = false,
    this.requested = false,
  });

  final TeamKind kind;
  final String id;
  final String name;
  final String? nameSw;
  final String? ministry;
  final String? leader;
  final int members;
  final bool selfJoin;
  final bool approval;
  final bool mine;
  final bool requested;

  factory TeamSummary.fromJson(Map<String, dynamic> j) => TeamSummary(
        kind: TeamKind.fromCode(j['kind'] as String?),
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        nameSw: j['name_sw'] as String?,
        ministry: j['ministry'] as String?,
        leader: j['leader'] as String?,
        members: (j['members'] as num?)?.toInt() ?? 0,
        selfJoin: j['self_join'] == true,
        approval: j['approval'] != false,
        mine: j['mine'] == true,
        requested: j['requested'] == true,
      );
}

/// A unit's teams (`unit_teams`).
@immutable
class UnitTeams {
  const UnitTeams({
    required this.unitId,
    required this.unitName,
    this.level = '',
    required this.domainId,
    this.churchId,
    this.canCreate = false,
    this.canJoin = false,
    this.teams = const [],
  });

  final String unitId;
  final String unitName;
  final String level;
  final String domainId;
  final String? churchId;
  final bool canCreate;

  /// The caller belongs to this part of the tree.
  final bool canJoin;
  final List<TeamSummary> teams;

  bool get isChurch => churchId != null;

  factory UnitTeams.fromJson(Map<String, dynamic> j) {
    final u = (j['unit'] as Map).cast<String, dynamic>();
    return UnitTeams(
      unitId: u['id'] as String,
      unitName: u['name'] as String? ?? '',
      level: u['level'] as String? ?? '',
      domainId: u['domain_id'] as String,
      churchId: u['church_id'] as String?,
      canCreate: j['can_create'] == true,
      canJoin: j['can_join'] == true,
      teams: [for (final t in _maps(j['teams'])) TeamSummary.fromJson(t)],
    );
  }
}

/// One team (`team_detail`).
@immutable
class TeamDetail {
  const TeamDetail({
    required this.kind,
    required this.id,
    required this.name,
    this.nameSw,
    this.description = '',
    this.schedule = '',
    this.place = '',
    required this.unitId,
    this.unitName = '',
    this.level = '',
    this.selfJoin = false,
    this.approval = true,
    this.selfLeave = true,
    this.ministryId,
    this.ministryName,
    this.above,
    this.below = 0,
    this.leader,
    this.officers = const [],
    this.memberCount = 0,
    this.members,
    this.requests,
    this.canManage = false,
    this.canJoin = false,
    this.canLeave = false,
    this.mine = false,
    this.requested = false,
    this.churchId,
    this.zone,
  });

  /// Cells: their church, and their zone: (id, name, leader).
  final String? churchId;
  final (String, String, String?)? zone;

  final TeamKind kind;
  final String id;
  final String name;
  final String? nameSw;
  final String description;
  final String schedule;

  /// Members and managers only.
  final String place;
  final String unitId;
  final String unitName;
  final String level;
  final bool selfJoin;
  final bool approval;
  final bool selfLeave;
  final String? ministryId;
  final String? ministryName;

  /// The same ministry's team at the nearest level above:
  /// (kind, id, name, unit).
  final (TeamKind, String, String, String)? above;

  /// How many of the same ministry's teams are below.
  final int below;

  /// (person id, name).
  final (String, String)? leader;

  /// (person id, name, role).
  final List<(String, String, String)> officers;
  final int memberCount;

  /// Members and managers only: (person id, name, role, is me).
  final List<(String, String, String, bool)>? members;

  /// Managers only: (request id, person id, name, church).
  final List<(String, String, String, String)>? requests;
  final bool canManage;
  final bool canJoin;
  final bool canLeave;
  final bool mine;
  final bool requested;

  factory TeamDetail.fromJson(Map<String, dynamic> j) {
    final unit = (j['unit'] as Map).cast<String, dynamic>();
    final m = j['ministry'];
    final above = m is Map ? m['above'] : null;
    final l = j['leader'];
    return TeamDetail(
      kind: TeamKind.fromCode(j['kind'] as String?),
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      nameSw: j['name_sw'] as String?,
      description: j['description'] as String? ?? '',
      schedule: j['schedule'] as String? ?? '',
      place: j['place'] as String? ?? '',
      unitId: unit['id'] as String,
      unitName: unit['name'] as String? ?? '',
      level: unit['level'] as String? ?? '',
      selfJoin: j['self_join'] == true,
      approval: j['approval'] != false,
      selfLeave: j['self_leave'] != false,
      ministryId: m is Map ? m['id'] as String? : null,
      ministryName: m is Map ? m['name'] as String? : null,
      above: above is Map
          ? (
              TeamKind.fromCode(above['kind'] as String?),
              above['id'] as String,
              above['name'] as String? ?? '',
              above['unit'] as String? ?? ''
            )
          : null,
      below: m is Map ? (m['below'] as num?)?.toInt() ?? 0 : 0,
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
      memberCount: (j['member_count'] as num?)?.toInt() ?? 0,
      members: j['members'] is List
          ? [
              for (final x in _maps(j['members']))
                (
                  x['person_id'] as String,
                  x['name'] as String? ?? '',
                  x['role'] as String? ?? 'member',
                  x['is_me'] == true
                )
            ]
          : null,
      requests: j['requests'] is List
          ? [
              for (final x in _maps(j['requests']))
                (
                  x['id'] as String,
                  x['person_id'] as String,
                  x['name'] as String? ?? '',
                  x['church'] as String? ?? ''
                )
            ]
          : null,
      canManage: j['can_manage'] == true,
      canJoin: j['can_join'] == true,
      canLeave: j['can_leave'] == true,
      mine: j['mine'] == true,
      requested: j['requested'] == true,
      churchId: j['church_id'] as String?,
      zone: j['zone'] is Map
          ? (
              (j['zone'] as Map)['id'] as String,
              (j['zone'] as Map)['name'] as String? ?? '',
              (j['zone'] as Map)['leader'] as String?
            )
          : null,
    );
  }
}

/// A cell in a zone list.
@immutable
class ZoneCell {
  const ZoneCell(
      {required this.id,
      required this.name,
      this.leader,
      this.members = 0,
      this.schedule = ''});

  final String id;
  final String name;
  final String? leader;
  final int members;
  final String schedule;

  factory ZoneCell.fromJson(Map<String, dynamic> j) => ZoneCell(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        leader: j['leader'] as String?,
        members: (j['members'] as num?)?.toInt() ?? 0,
        schedule: j['schedule'] as String? ?? '',
      );
}

/// A church's zone: a group of cells with a leader.
@immutable
class ZoneInfo {
  const ZoneInfo({
    required this.id,
    required this.name,
    this.description = '',
    this.leader,
    this.mine = false,
    this.cells = const [],
  });

  final String id;
  final String name;
  final String description;

  /// (person id, name).
  final (String, String)? leader;

  /// The caller leads it.
  final bool mine;
  final List<ZoneCell> cells;

  factory ZoneInfo.fromJson(Map<String, dynamic> j) => ZoneInfo(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        leader: j['leader'] is Map
            ? (
                (j['leader'] as Map)['person_id'] as String,
                (j['leader'] as Map)['name'] as String? ?? ''
              )
            : null,
        mine: j['mine'] == true,
        cells: [for (final c in _maps(j['cells'])) ZoneCell.fromJson(c)],
      );
}

/// A church's zones and the cells in none (`church_zones`).
@immutable
class ChurchZones {
  const ChurchZones(
      {this.canManage = false, this.zones = const [], this.unzoned = const []});

  final bool canManage;
  final List<ZoneInfo> zones;
  final List<ZoneCell> unzoned;

  factory ChurchZones.fromJson(Map<String, dynamic> j) => ChurchZones(
        canManage: j['can_manage'] == true,
        zones: [for (final z in _maps(j['zones'])) ZoneInfo.fromJson(z)],
        unzoned: [for (final c in _maps(j['unzoned'])) ZoneCell.fromJson(c)],
      );
}

/// A team being created or edited.
@immutable
class TeamDraft {
  const TeamDraft({
    this.id,
    required this.kind,
    this.name = '',
    this.nameSw = '',
    this.description = '',
    this.ministryId,
    this.schedule = '',
    this.place = '',
    this.selfJoin = false,
    this.approval = true,
    this.selfLeave = true,
  });

  final String? id;
  final TeamKind kind;
  final String name;
  final String nameSw;
  final String description;
  final String? ministryId;
  final String schedule;
  final String place;

  /// Members can join themselves.
  final bool selfJoin;

  /// Leaders approve each request (when [selfJoin]).
  final bool approval;

  /// Members can leave themselves.
  final bool selfLeave;

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'name_sw': nameSw,
        'description': description,
        'ministry_id': ministryId,
        'schedule': schedule,
        'place': place,
        'self_join': selfJoin,
        'approval': approval,
        'self_leave': selfLeave,
      };
}

/// An organisation-wide ministry (Youth, Women, Worship…).
@immutable
class Ministry {
  const Ministry({
    required this.id,
    required this.name,
    this.nameSw,
    this.kind = TeamKind.department,
    this.description = '',
    this.teams = 0,
  });

  final String id;
  final String name;
  final String? nameSw;
  final TeamKind kind;
  final String description;

  /// Teams linked to it across the organisation.
  final int teams;

  factory Ministry.fromJson(Map<String, dynamic> j) => Ministry(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        nameSw: j['name_sw'] as String?,
        kind: TeamKind.fromCode(j['kind'] as String?),
        description: j['description'] as String? ?? '',
        teams: (j['teams'] as num?)?.toInt() ?? 0,
      );
}

/// Teams at every level (docs/teams.md).
abstract class TeamsRepository {
  static TeamsRepository get instance => OnboardingRepository.instance.isSample
      ? SampleTeamsRepository.shared
      : SupabaseTeamsRepository();

  Future<UnitTeams> unitTeams(String unitId);
  Future<TeamDetail> team(TeamKind kind, String id);

  /// People who may be added (managers): (person id, name, church).
  Future<List<(String, String, String)>> candidates(TeamKind kind, String id,
      {String? query});
  Future<String> save(String unitId, TeamDraft draft);
  Future<void> close(TeamKind kind, String id);

  /// Joins, or asks to: true when joined straight away.
  Future<bool> join(TeamKind kind, String id);
  Future<void> leave(TeamKind kind, String id);
  Future<void> cancelRequest(TeamKind kind, String id);
  Future<void> decideRequest(String requestId, bool approve);
  Future<void> setMember(
      TeamKind kind, String id, String personId, bool member);

  /// [role]: leader, vice, secretary, treasurer, or none.
  Future<void> setOfficer(
      TeamKind kind, String id, String personId, String role);
  Future<(bool, List<Ministry>)> ministries(String domainId);
  Future<void> saveMinistry(String domainId, Ministry ministry,
      {bool isNew = false});

  /// A church's zones and the cells in none.
  Future<ChurchZones> zones(String churchId);

  /// Creates (no [zoneId]) or renames a zone. Returns its id.
  Future<String> saveZone(String churchId, String? zoneId, String name,
      {String description = ''});
  Future<void> closeZone(String zoneId);
  Future<void> setZoneLeader(String zoneId, String? personId);
  Future<void> setCellZone(String cellId, String? zoneId);

  /// Splits a cell: [members] and their new [leaderId] move to a new cell
  /// [name] in the same zone. Returns the new cell's id.
  Future<String> splitCell(
      String cellId, String name, List<String> members, String leaderId);
}

class SupabaseTeamsRepository implements TeamsRepository {
  final _db = SupabaseOnboardingRepository();

  Map<String, dynamic> _map(Object? r) => (r as Map).cast<String, dynamic>();

  @override
  Future<UnitTeams> unitTeams(String unitId) async =>
      UnitTeams.fromJson(_map(await _db.rpc('unit_teams', {'p_unit': unitId})));

  @override
  Future<TeamDetail> team(TeamKind kind, String id) async =>
      TeamDetail.fromJson(_map(
          await _db.rpc('team_detail', {'p_kind': kind.name, 'p_team': id})));

  @override
  Future<List<(String, String, String)>> candidates(TeamKind kind, String id,
          {String? query}) async =>
      [
        for (final c in _maps(await _db.rpc('team_candidates',
            {'p_kind': kind.name, 'p_team': id, 'p_query': query})))
          (
            c['person_id'] as String,
            c['name'] as String? ?? '',
            c['church'] as String? ?? ''
          )
      ];

  @override
  Future<String> save(String unitId, TeamDraft d) async =>
      await _db.rpc<dynamic>('save_team',
          {'p_kind': d.kind.name, 'p_unit': unitId, 'p': d.toJson()}) as String;

  @override
  Future<void> close(TeamKind kind, String id) =>
      _db.rpc<dynamic>('close_team', {'p_kind': kind.name, 'p_team': id});

  @override
  Future<bool> join(TeamKind kind, String id) async =>
      await _db
          .rpc<dynamic>('join_team', {'p_kind': kind.name, 'p_team': id}) ==
      'joined';

  @override
  Future<void> leave(TeamKind kind, String id) =>
      _db.rpc<dynamic>('leave_team', {'p_kind': kind.name, 'p_team': id});

  @override
  Future<void> cancelRequest(TeamKind kind, String id) => _db
      .rpc<dynamic>('cancel_team_request', {'p_kind': kind.name, 'p_team': id});

  @override
  Future<void> decideRequest(String requestId, bool approve) =>
      _db.rpc<dynamic>('decide_team_request',
          {'p_request': requestId, 'p_approve': approve});

  @override
  Future<void> setMember(
          TeamKind kind, String id, String personId, bool member) =>
      _db.rpc<dynamic>('set_team_membership', {
        'p_kind': kind.name,
        'p_team': id,
        'p_person': personId,
        'p_in': member
      });

  @override
  Future<void> setOfficer(
          TeamKind kind, String id, String personId, String role) =>
      _db.rpc<dynamic>('set_team_officer', {
        'p_kind': kind.name,
        'p_team': id,
        'p_person': personId,
        'p_role': role
      });

  @override
  Future<(bool, List<Ministry>)> ministries(String domainId) async {
    final r = _map(await _db.rpc('ministries_list', {'p_domain': domainId}));
    return (
      r['can_edit'] == true,
      [for (final m in _maps(r['ministries'])) Ministry.fromJson(m)]
    );
  }

  @override
  Future<ChurchZones> zones(String churchId) async => ChurchZones.fromJson(
      _map(await _db.rpc('church_zones', {'p_church': churchId})));

  @override
  Future<String> saveZone(String churchId, String? zoneId, String name,
          {String description = ''}) async =>
      await _db.rpc<dynamic>('save_zone', {
        'p_church': churchId,
        'p': {
          if (zoneId != null) 'id': zoneId,
          'name': name,
          'description': description
        },
      }) as String;

  @override
  Future<void> closeZone(String zoneId) =>
      _db.rpc<dynamic>('close_zone', {'p_zone': zoneId});

  @override
  Future<void> setZoneLeader(String zoneId, String? personId) =>
      _db.rpc<dynamic>(
          'set_zone_leader', {'p_zone': zoneId, 'p_person': personId});

  @override
  Future<void> setCellZone(String cellId, String? zoneId) =>
      _db.rpc<dynamic>('set_cell_zone', {'p_cell': cellId, 'p_zone': zoneId});

  @override
  Future<String> splitCell(String cellId, String name, List<String> members,
          String leaderId) async =>
      await _db.rpc<dynamic>('split_cell', {
        'p_cell': cellId,
        'p_name': name,
        'p_members': members,
        'p_leader': leaderId
      }) as String;

  @override
  Future<void> saveMinistry(String domainId, Ministry m,
          {bool isNew = false}) =>
      _db.rpc<dynamic>('save_ministry', {
        'p_domain': domainId,
        'p': {
          if (!isNew) 'id': m.id,
          'name': m.name,
          'name_sw': m.nameSw ?? '',
          'kind': m.kind.name,
          'description': m.description,
        }
      });
}

/// Sample data for the design preview: KLPT, the viewer a Boko admin who
/// also runs KLPT.
class SampleTeamsRepository implements TeamsRepository {
  SampleTeamsRepository._();

  static final shared = SampleTeamsRepository._();
  static const _delay = Duration(milliseconds: 150);

  final Map<String, TeamDetail> _teams = {};
  final Map<String, String> _unitOf = {};
  final List<Ministry> _ministries = [];
  int _next = 0;

  static const _units = {
    'u-national': ('KLPT Tanzania', 'National', null),
    'u-dar': ('Dar es Salaam', 'Province', null),
    'u-boko': ('KLPT Bethelehemu Boko', 'Church', 'c-boko'),
  };

  void reset() {
    _next = 0;
    _resetZones();
    _ministries
      ..clear()
      ..addAll(const [
        Ministry(
            id: 'm-youth',
            name: 'Youth',
            nameSw: 'Vijana',
            kind: TeamKind.group,
            teams: 2),
        Ministry(
            id: 'm-women',
            name: 'Women',
            nameSw: 'Wanawake',
            kind: TeamKind.group),
      ]);
    _teams.clear();
    _unitOf.clear();
    void add(String unit, TeamDetail t) {
      _teams[t.id] = t;
      _unitOf[t.id] = unit;
    }

    add(
        'u-national',
        const TeamDetail(
          kind: TeamKind.group,
          id: 'g-nat-youth',
          name: 'Youth',
          nameSw: 'Vijana',
          unitId: 'u-national',
          unitName: 'KLPT Tanzania',
          level: 'National',
          selfJoin: true,
          approval: true,
          ministryId: 'm-youth',
          ministryName: 'Youth',
          below: 1,
          memberCount: 3,
          canJoin: true,
        ));
    add(
        'u-boko',
        const TeamDetail(
          kind: TeamKind.group,
          id: 'g-boko-youth',
          name: 'Youth',
          nameSw: 'Vijana',
          unitId: 'u-boko',
          unitName: 'KLPT Bethelehemu Boko',
          level: 'Church',
          selfJoin: true,
          approval: false,
          description: 'Young people of Boko, 15 to 35.',
          schedule: 'Saturday 16:00',
          place: 'Church hall',
          ministryId: 'm-youth',
          ministryName: 'Youth',
          above: (TeamKind.group, 'g-nat-youth', 'Youth', 'KLPT Tanzania'),
          leader: ('p-baraka', 'Baraka Minja'),
          memberCount: 2,
          members: [
            ('p-baraka', 'Baraka Minja', 'leader', false),
            ('p-zawadi', 'Zawadi Mollel', 'member', false)
          ],
          requests: [('r-1', 'p-peter', 'Peter Swai', 'KLPT Bethelehemu Boko')],
          canManage: true,
          canJoin: true,
        ));
    add(
        'u-boko',
        const TeamDetail(
          kind: TeamKind.department,
          id: 'd-ushering',
          name: 'Ushering',
          unitId: 'u-boko',
          unitName: 'KLPT Bethelehemu Boko',
          level: 'Church',
          leader: ('p-isaac', 'Isaac Lyimo'),
          memberCount: 3,
          members: [('p-isaac', 'Isaac Lyimo', 'chairman', false)],
          requests: [],
          canManage: true,
        ));
    add(
        'u-boko',
        const TeamDetail(
          kind: TeamKind.cell,
          id: 'x-bethany',
          name: 'Bethany',
          unitId: 'u-boko',
          unitName: 'KLPT Bethelehemu Boko',
          level: 'Church',
          selfJoin: true,
          approval: false,
          schedule: 'Friday 17:30',
          place: 'Boko Basihaya',
          leader: ('p-neema', 'Neema Kileo'),
          memberCount: 4,
          members: [
            ('p-neema', 'Neema Kileo', 'leader', false),
            ('p-ruth', 'Ruth Mbwambo', 'member', false),
            ('p-frank', 'Frank Mollel', 'member', false),
            ('p-zawadi', 'Zawadi Mollel', 'member', false),
          ],
          requests: [],
          canManage: true,
          canJoin: true,
          churchId: 'c-boko',
          zone: ('z-north', 'North', 'Daudi Swai'),
        ));
  }

  TeamDetail _get(String id) {
    if (_teams.isEmpty) reset();
    final t = _teams[id];
    if (t == null) throw const OnboardingException('not_found');
    return t;
  }

  TeamDetail _with(TeamDetail t,
          {bool? mine,
          bool? requested,
          int? memberCount,
          List<(String, String, String, bool)>? members,
          List<(String, String, String, String)>? requests,
          (String, String)? leader,
          TeamDraft? draft}) =>
      TeamDetail(
        kind: t.kind,
        id: t.id,
        name: draft?.name ?? t.name,
        nameSw: draft == null
            ? t.nameSw
            : (draft.nameSw.isEmpty ? null : draft.nameSw),
        description: draft?.description ?? t.description,
        schedule: draft?.schedule ?? t.schedule,
        place: draft?.place ?? t.place,
        unitId: t.unitId,
        unitName: t.unitName,
        level: t.level,
        selfJoin: draft?.selfJoin ?? t.selfJoin,
        approval: draft?.approval ?? t.approval,
        selfLeave: draft?.selfLeave ?? t.selfLeave,
        ministryId: draft == null ? t.ministryId : draft.ministryId,
        ministryName: draft == null
            ? t.ministryName
            : _ministries
                .where((m) => m.id == draft.ministryId)
                .firstOrNull
                ?.name,
        above: t.above,
        below: t.below,
        leader: leader ?? t.leader,
        officers: t.officers,
        memberCount: memberCount ?? t.memberCount,
        members: members ?? t.members,
        requests: requests ?? t.requests,
        canManage: t.canManage,
        canJoin: (draft?.selfJoin ?? t.selfJoin) && !(mine ?? t.mine),
        canLeave: (mine ?? t.mine) && (draft?.selfLeave ?? t.selfLeave),
        mine: mine ?? t.mine,
        requested: requested ?? t.requested,
        churchId: t.churchId,
        zone: t.zone,
      );

  @override
  Future<UnitTeams> unitTeams(String unitId) async {
    await Future<void>.delayed(_delay);
    if (_teams.isEmpty) reset();
    final u = _units[unitId];
    if (u == null) throw const OnboardingException('not_found');
    return UnitTeams(
      unitId: unitId,
      unitName: u.$1,
      level: u.$2,
      domainId: 'preview',
      churchId: u.$3,
      canCreate: true,
      canJoin: true,
      teams: [
        for (final t in _teams.values)
          if (_unitOf[t.id] == unitId)
            TeamSummary(
              kind: t.kind,
              id: t.id,
              name: t.name,
              nameSw: t.nameSw,
              ministry: t.ministryName,
              leader: t.leader?.$2,
              members: t.memberCount,
              selfJoin: t.selfJoin,
              approval: t.approval,
              mine: t.mine,
              requested: t.requested,
            ),
      ],
    );
  }

  @override
  Future<TeamDetail> team(TeamKind kind, String id) async {
    await Future<void>.delayed(_delay);
    return _get(id);
  }

  @override
  Future<List<(String, String, String)>> candidates(TeamKind kind, String id,
      {String? query}) async {
    await Future<void>.delayed(_delay);
    const all = [
      ('p-halima', 'Halima Juma', 'KLPT Bethelehemu Boko'),
      ('p-rehema', 'Rehema Kisanga', 'KLPT Bethelehemu Boko'),
      ('p-daniel', 'Daniel Mushi', 'KLPT Kinondoni'),
    ];
    final q = (query ?? '').trim().toLowerCase();
    return [
      for (final c in all)
        if (q.isEmpty || c.$2.toLowerCase().contains(q)) c
    ];
  }

  @override
  Future<String> save(String unitId, TeamDraft d) async {
    await Future<void>.delayed(_delay);
    if (_teams.isEmpty) reset();
    if (d.kind == TeamKind.cell && _units[unitId]?.$3 == null) {
      throw const OnboardingException('cells_in_churches');
    }
    final name = d.name.isNotEmpty
        ? d.name
        : (_ministries.where((m) => m.id == d.ministryId).firstOrNull?.name ??
            '');
    if (name.isEmpty) throw const OnboardingException('name_required');
    if (d.id == null) {
      final id = 't-new${_next++}';
      final u = _units[unitId]!;
      _teams[id] = _with(
        TeamDetail(
            kind: d.kind,
            id: id,
            name: name,
            unitId: unitId,
            unitName: u.$1,
            level: u.$2,
            members: const [],
            requests: const [],
            canManage: true),
        draft: TeamDraft(
            kind: d.kind,
            name: name,
            nameSw: d.nameSw,
            description: d.description,
            ministryId: d.ministryId,
            schedule: d.schedule,
            place: d.place,
            selfJoin: d.selfJoin,
            approval: d.approval,
            selfLeave: d.selfLeave),
      );
      _unitOf[id] = unitId;
      return id;
    }
    _teams[d.id!] = _with(_get(d.id!), draft: d);
    return d.id!;
  }

  @override
  Future<void> close(TeamKind kind, String id) async {
    await Future<void>.delayed(_delay);
    _teams.remove(id);
  }

  @override
  Future<bool> join(TeamKind kind, String id) async {
    await Future<void>.delayed(_delay);
    final t = _get(id);
    if (!t.selfJoin) throw const OnboardingException('join_closed');
    if (t.approval) {
      _teams[id] = _with(t, requested: true);
      return false;
    }
    _teams[id] = _with(t, mine: true, memberCount: t.memberCount + 1, members: [
      ...?t.members,
      ('p-me', 'Anna Mushi', 'member', true),
    ]);
    return true;
  }

  @override
  Future<void> leave(TeamKind kind, String id) async {
    await Future<void>.delayed(_delay);
    final t = _get(id);
    if (!t.selfLeave) throw const OnboardingException('leave_not_allowed');
    _teams[id] =
        _with(t, mine: false, memberCount: t.memberCount - 1, members: [
      for (final m in t.members ?? const <(String, String, String, bool)>[])
        if (!m.$4) m
    ]);
  }

  @override
  Future<void> cancelRequest(TeamKind kind, String id) async {
    await Future<void>.delayed(_delay);
    _teams[id] = _with(_get(id), requested: false);
  }

  @override
  Future<void> decideRequest(String requestId, bool approve) async {
    await Future<void>.delayed(_delay);
    for (final t in _teams.values.toList()) {
      final r = t.requests?.where((r) => r.$1 == requestId).firstOrNull;
      if (r == null) continue;
      _teams[t.id] = _with(t,
          requests: [
            for (final x in t.requests!)
              if (x.$1 != requestId) x
          ],
          memberCount: approve ? t.memberCount + 1 : t.memberCount,
          members: [...?t.members, if (approve) (r.$2, r.$3, 'member', false)]);
    }
  }

  @override
  Future<void> setMember(
      TeamKind kind, String id, String personId, bool member) async {
    await Future<void>.delayed(_delay);
    final t = _get(id);
    if (!member && t.leader?.$1 == personId)
      throw const OnboardingException('team_leader');
    final name = (await candidates(kind, id))
            .where((c) => c.$1 == personId)
            .firstOrNull
            ?.$2 ??
        'Member';
    _teams[id] = _with(t,
        memberCount: t.memberCount + (member ? 1 : -1),
        members: member
            ? [...?t.members, (personId, name, 'member', false)]
            : [
                for (final m
                    in t.members ?? const <(String, String, String, bool)>[])
                  if (m.$1 != personId) m
              ]);
  }

  @override
  Future<void> setOfficer(
      TeamKind kind, String id, String personId, String role) async {
    await Future<void>.delayed(_delay);
    final t = _get(id);
    final name =
        t.members?.where((m) => m.$1 == personId).firstOrNull?.$2 ?? 'Member';
    if (role == 'leader') _teams[id] = _with(t, leader: (personId, name));
  }

  @override
  Future<(bool, List<Ministry>)> ministries(String domainId) async {
    await Future<void>.delayed(_delay);
    if (_ministries.isEmpty) reset();
    return (true, List.of(_ministries));
  }

  @override
  Future<void> saveMinistry(String domainId, Ministry m,
      {bool isNew = false}) async {
    await Future<void>.delayed(_delay);
    if (_ministries.any(
        (x) => x.id != m.id && x.name.toLowerCase() == m.name.toLowerCase())) {
      throw const OnboardingException('name_taken');
    }
    final i = _ministries.indexWhere((x) => x.id == m.id);
    final saved = Ministry(
        id: isNew ? 'm-new${_next++}' : m.id,
        name: m.name,
        nameSw: m.nameSw,
        kind: m.kind,
        description: m.description);
    i < 0 || isNew ? _ministries.add(saved) : _ministries[i] = saved;
  }

  final List<ZoneInfo> _zones = [];
  final List<ZoneCell> _unzoned = [];

  void _resetZones() {
    _zones
      ..clear()
      ..add(const ZoneInfo(
        id: 'z-north',
        name: 'North',
        leader: ('p-daudi', 'Daudi Swai'),
        cells: [
          ZoneCell(
              id: 'x-bethany',
              name: 'Bethany',
              leader: 'Neema Kileo',
              members: 4,
              schedule: 'Friday 17:30')
        ],
      ));
    _unzoned
      ..clear()
      ..add(const ZoneCell(
          id: 'x-morning',
          name: 'Morning Star',
          leader: 'Halima Juma',
          members: 4,
          schedule: 'Tuesday 18:00'));
  }

  @override
  Future<ChurchZones> zones(String churchId) async {
    await Future<void>.delayed(_delay);
    if (_zones.isEmpty && _unzoned.isEmpty) _resetZones();
    return ChurchZones(
        canManage: true, zones: List.of(_zones), unzoned: List.of(_unzoned));
  }

  @override
  Future<String> saveZone(String churchId, String? zoneId, String name,
      {String description = ''}) async {
    await Future<void>.delayed(_delay);
    if (_zones.any(
        (z) => z.id != zoneId && z.name.toLowerCase() == name.toLowerCase())) {
      throw const OnboardingException('name_taken');
    }
    final i = _zones.indexWhere((z) => z.id == zoneId);
    if (i < 0) {
      final id = 'z-new${_next++}';
      _zones.add(ZoneInfo(id: id, name: name, description: description));
      return id;
    }
    final z = _zones[i];
    _zones[i] = ZoneInfo(
        id: z.id,
        name: name,
        description: description,
        leader: z.leader,
        cells: z.cells);
    return z.id;
  }

  @override
  Future<void> closeZone(String zoneId) async {
    await Future<void>.delayed(_delay);
    final z = _zones.firstWhere((z) => z.id == zoneId);
    _unzoned.addAll(z.cells);
    _zones.remove(z);
  }

  @override
  Future<void> setZoneLeader(String zoneId, String? personId) async {
    await Future<void>.delayed(_delay);
    final i = _zones.indexWhere((z) => z.id == zoneId);
    final z = _zones[i];
    _zones[i] = ZoneInfo(
        id: z.id,
        name: z.name,
        description: z.description,
        cells: z.cells,
        leader: personId == null
            ? null
            : (personId, personId == 'p-halima' ? 'Halima Juma' : 'Member'));
  }

  @override
  Future<void> setCellZone(String cellId, String? zoneId) async {
    await Future<void>.delayed(_delay);
    ZoneCell? cell = _unzoned.where((c) => c.id == cellId).firstOrNull;
    _unzoned.removeWhere((c) => c.id == cellId);
    for (var i = 0; i < _zones.length; i++) {
      final z = _zones[i];
      final here = z.cells.where((c) => c.id == cellId).firstOrNull;
      if (here != null) {
        cell = here;
        _zones[i] = ZoneInfo(
            id: z.id,
            name: z.name,
            description: z.description,
            leader: z.leader,
            cells: [
              for (final c in z.cells)
                if (c.id != cellId) c
            ]);
      }
    }
    if (cell == null) return;
    if (zoneId == null) {
      _unzoned.add(cell);
      return;
    }
    final i = _zones.indexWhere((z) => z.id == zoneId);
    final z = _zones[i];
    _zones[i] = ZoneInfo(
        id: z.id,
        name: z.name,
        description: z.description,
        leader: z.leader,
        cells: [...z.cells, cell]);
  }

  @override
  Future<String> splitCell(
      String cellId, String name, List<String> members, String leaderId) async {
    await Future<void>.delayed(_delay);
    if (members.isEmpty) throw const OnboardingException('members_required');
    if (!members.contains(leaderId))
      throw const OnboardingException('leader_required');
    final old = _get(cellId);
    final id = 'x-new${_next++}';
    final moved = [
      for (final m in old.members ?? const <(String, String, String, bool)>[])
        if (members.contains(m.$1)) m
    ];
    _teams[cellId] =
        _with(old, memberCount: old.memberCount - moved.length, members: [
      for (final m in old.members ?? const <(String, String, String, bool)>[])
        if (!members.contains(m.$1)) m
    ]);
    _teams[id] = TeamDetail(
      kind: TeamKind.cell,
      id: id,
      name: name,
      unitId: old.unitId,
      unitName: old.unitName,
      level: old.level,
      selfJoin: old.selfJoin,
      approval: old.approval,
      selfLeave: old.selfLeave,
      leader: (
        leaderId,
        moved
            .firstWhere((m) => m.$1 == leaderId,
                orElse: () => (leaderId, 'Member', '', false))
            .$2
      ),
      memberCount: moved.length,
      members: [
        for (final m in moved)
          (m.$1, m.$2, m.$1 == leaderId ? 'leader' : 'member', m.$4)
      ],
      requests: const [],
      canManage: true,
      churchId: old.churchId,
      zone: old.zone,
    );
    _unitOf[id] = _unitOf[cellId] ?? 'u-boko';
    return id;
  }
}
