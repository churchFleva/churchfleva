import 'package:flutter/foundation.dart';

import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';

List<Map<String, dynamic>> _maps(Object? v) => [
      for (final x in (v as List?) ?? const [])
        (x as Map).cast<String, dynamic>()
    ];

List<String> _strings(Object? v) =>
    [for (final x in (v as List?) ?? const []) '$x'];

/// Where the Directory starts for the signed-in person (`directory_home`).
@immutable
class DirectoryHome {
  const DirectoryHome({
    this.churchId,
    this.churchUnitId,
    this.churchName,
    this.topUnitId,
    this.canSeeMembers = false,
  });

  final String? churchId;
  final String? churchUnitId;
  final String? churchName;

  /// The organisation's top unit (National, Headquarters…).
  final String? topUnitId;

  /// A verified member or admin of their church.
  final bool canSeeMembers;

  factory DirectoryHome.fromJson(Map<String, dynamic> j) => DirectoryHome(
        churchId: j['church_id'] as String?,
        churchUnitId: j['church_unit_id'] as String?,
        churchName: j['church_name'] as String?,
        topUnitId: j['top_unit_id'] as String?,
        canSeeMembers: j['can_see_members'] == true,
      );
}

/// Someone holding a title at a unit, or leading a department, group or cell.
@immutable
class DirectoryLeader {
  const DirectoryLeader({
    this.personId,
    required this.name,
    required this.title,
    this.titleSw,
    this.category,
    this.avatarUrl,
  });

  /// Null for an officer from outside who has no profile.
  final String? personId;
  final String name;
  final String title;
  final String? titleSw;

  /// Platform category code, such as `pastoral_position` or `elder`.
  final String? category;
  final String? avatarUrl;

  factory DirectoryLeader.fromJson(Map<String, dynamic> j) => DirectoryLeader(
        personId: j['person_id'] as String?,
        name: j['name'] as String? ?? '',
        title: j['title'] as String? ?? j['role'] as String? ?? '',
        titleSw: j['title_sw'] as String?,
        category: j['category'] as String?,
        avatarUrl: j['avatar'] as String?,
      );
}

/// A node below the one being viewed: a level node or a church.
@immutable
class DirectoryChild {
  const DirectoryChild({
    required this.id,
    required this.name,
    required this.level,
    this.churchId,
    this.city = '',
    this.seniorPastor = '',
    this.churches = 0,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String level;
  final String? churchId;
  final String city;
  final String seniorPastor;

  /// Where it is, when known: for "how far is it".
  final double? latitude;
  final double? longitude;

  /// Verified churches in this part of the tree.
  final int churches;

  bool get isChurch => churchId != null;

  factory DirectoryChild.fromJson(Map<String, dynamic> j) => DirectoryChild(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        level: j['level'] as String? ?? '',
        churchId: j['church_id'] as String?,
        city: j['city'] as String? ?? '',
        seniorPastor: j['senior_pastor'] as String? ?? '',
        churches: (j['churches'] as num?)?.toInt() ?? 0,
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
      );
}

/// A department, group or cell of a church, with its leaders.
@immutable
class DirectoryTeam {
  const DirectoryTeam({
    required this.id,
    required this.name,
    this.leaders = const [],
    this.members = 0,
    this.schedule = '',
    this.address = '',
  });

  final String id;
  final String name;
  final List<DirectoryLeader> leaders;
  final int members;

  /// Cells: when they meet.
  final String schedule;

  /// Cells: where they meet. Members only (it is somebody's home).
  final String address;

  factory DirectoryTeam.fromJson(Map<String, dynamic> j) => DirectoryTeam(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        leaders: [
          for (final l in _maps(j['leaders'])) DirectoryLeader.fromJson(l)
        ],
        members: (j['members'] as num?)?.toInt() ?? 0,
        schedule: j['schedule'] as String? ?? '',
        address: j['address'] as String? ?? '',
      );
}

/// A church's public page.
@immutable
class DirectoryChurch {
  const DirectoryChurch({
    required this.id,
    required this.name,
    this.city = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.website = '',
    this.about = '',
    this.serviceTimes = const [],
    this.memberCount,
    this.latitude,
    this.longitude,
    this.isVerified = true,
    this.isMember = false,
    this.canSeeMembers = false,
    this.myStatus,
  });

  final String id;
  final String name;
  final String city;
  final String address;
  final String phone;
  final String email;
  final String website;
  final String about;
  final List<String> serviceTimes;
  final int? memberCount;
  final double? latitude;
  final double? longitude;
  final bool isVerified;

  /// The viewer is a verified member here.
  final bool isMember;
  final bool canSeeMembers;

  /// The viewer's membership status here, if any.
  final String? myStatus;

  factory DirectoryChurch.fromJson(Map<String, dynamic> j) => DirectoryChurch(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        city: j['city'] as String? ?? '',
        address: j['address'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        email: j['email'] as String? ?? '',
        website: j['website'] as String? ?? '',
        about: j['about'] as String? ?? '',
        serviceTimes: _strings(j['service_times']),
        memberCount: (j['member_count'] as num?)?.toInt(),
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        isVerified: j['is_verified'] != false,
        isMember: j['is_member'] == true,
        canSeeMembers: j['can_see_members'] == true,
        myStatus: j['my_status'] as String?,
      );
}

/// One node of an organisation's tree (`directory_unit`).
@immutable
class DirectoryUnit {
  const DirectoryUnit({
    required this.id,
    required this.name,
    required this.level,
    this.organisation = '',
    this.path = const [],
    this.leaders = const [],
    this.children = const [],
    this.church,
    this.departments = const [],
    this.groups = const [],
    this.cells = const [],
    this.canManageLeaders = false,
  });

  final String id;
  final String name;
  final String level;
  final String organisation;

  /// The viewer may add and end leaders here (docs/leadership.md).
  final bool canManageLeaders;

  /// From the top down to the parent: (id, name, level).
  final List<(String, String, String)> path;
  final List<DirectoryLeader> leaders;

  /// Below a level node. Empty for a church.
  final List<DirectoryChild> children;

  /// Set when this node is a church.
  final DirectoryChurch? church;
  final List<DirectoryTeam> departments;
  final List<DirectoryTeam> groups;
  final List<DirectoryTeam> cells;

  bool get isChurch => church != null;

  factory DirectoryUnit.fromJson(Map<String, dynamic> j) {
    final u = (j['unit'] as Map).cast<String, dynamic>();
    final church = j['church'];
    return DirectoryUnit(
      id: u['id'] as String,
      name: u['name'] as String? ?? '',
      level: u['level'] as String? ?? '',
      organisation: u['organisation'] as String? ?? '',
      path: [
        for (final p in _maps(j['path']))
          (
            p['id'] as String,
            p['name'] as String? ?? '',
            p['level'] as String? ?? ''
          )
      ],
      leaders: [
        for (final l in _maps(j['leaders'])) DirectoryLeader.fromJson(l)
      ],
      children: [
        for (final c in _maps(j['children'])) DirectoryChild.fromJson(c)
      ],
      church: church is Map
          ? DirectoryChurch.fromJson(church.cast<String, dynamic>())
          : null,
      departments: [
        for (final t in _maps(j['departments'])) DirectoryTeam.fromJson(t)
      ],
      groups: [for (final t in _maps(j['groups'])) DirectoryTeam.fromJson(t)],
      cells: [for (final t in _maps(j['cells'])) DirectoryTeam.fromJson(t)],
      canManageLeaders: j['can_manage_leaders'] == true,
    );
  }
}

/// A row in a church's member list.
@immutable
class DirectoryMember {
  const DirectoryMember({
    required this.personId,
    required this.name,
    this.avatarUrl,
    this.titles = const [],
    this.isAdmin = false,
    this.isMe = false,
  });

  final String personId;
  final String name;
  final String? avatarUrl;
  final List<String> titles;
  final bool isAdmin;
  final bool isMe;

  factory DirectoryMember.fromJson(Map<String, dynamic> j) => DirectoryMember(
        personId: j['person_id'] as String,
        name: j['name'] as String? ?? '',
        avatarUrl: j['avatar'] as String?,
        titles: _strings(j['titles']),
        isAdmin: j['is_admin'] == true,
        isMe: j['is_me'] == true,
      );
}

/// A role someone holds now: a title at a level, or an office in a team.
@immutable
class ProfileRole {
  const ProfileRole({
    required this.title,
    this.titleSw,
    required this.where,
    this.unitId,
    this.level = '',
    this.levelType = '',
    this.teamKind,
    this.teamId,
  });

  final String title;
  final String? titleSw;

  /// The church, level or team.
  final String where;
  final String? unitId;

  /// The level's name (National, Province, Church) or "Team".
  final String level;

  /// headquarters, regional, local_church, fellowship, or team.
  final String levelType;
  final String? teamKind;
  final String? teamId;

  bool get isTeam => teamId != null;

  factory ProfileRole.fromJson(Map<String, dynamic> j) => ProfileRole(
        title: j['title'] as String? ?? '',
        titleSw: j['title_sw'] as String?,
        where: j['where'] as String? ?? '',
        unitId: j['unit_id'] as String?,
        level: j['level'] as String? ?? '',
        levelType: j['level_type'] as String? ?? '',
        teamKind: j['team_kind'] as String?,
        teamId: j['team_id'] as String?,
      );
}

/// A person's profile with only what the viewer may see
/// (`directory_person`). A detail they may not see is simply absent, and
/// counted in [hidden].
@immutable
class DirectoryPerson {
  const DirectoryPerson({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.bio = '',
    this.isMe = false,
    this.churchId,
    this.churchUnitId,
    this.churchName,
    this.titles = const [],
    this.leads = const [],
    this.belongsTo = const [],
    this.phone,
    this.whatsapp,
    this.email,
    this.birthday,
    this.area,
    this.socials = const {},
    this.family,
    this.hidden = 0,
    this.pastRoles = const [],
    this.username,
    this.gender,
    this.memberSince,
    this.verifiedMember = false,
    this.maritalStatus,
    this.anniversary,
    this.work = const [],
    this.education = const [],
    this.gifts = const [],
    this.skills = const [],
    this.hobbies = const [],
    this.roles = const [],
    this.teamsCount = 0,
  });

  final String? username;

  /// male or female.
  final String? gender;
  final DateTime? memberSince;
  final bool verifiedMember;

  /// (code, English, Swahili).
  final (String, String, String)? maritalStatus;

  /// Day and month, such as "17 August".
  final String? anniversary;

  /// (occupation, employer, status, current).
  final List<(String, String, String, bool)> work;

  /// (level, institution, field, year, current).
  final List<(String, String, String, int?, bool)> education;
  final List<String> gifts;

  /// Skills and talents.
  final List<String> skills;
  final List<String> hobbies;

  /// Roles now, broadest level first, then teams.
  final List<ProfileRole> roles;
  final int teamsCount;

  final String id;
  final String name;
  final String? avatarUrl;
  final String bio;
  final bool isMe;
  final String? churchId;
  final String? churchUnitId;
  final String? churchName;

  /// (title, unit id, unit name).
  final List<(String, String, String)> titles;

  /// Departments, groups and cells they lead.
  final List<String> leads;

  /// Departments, groups and cells they belong to (their own church only).
  final List<String> belongsTo;
  final String? phone;
  final String? whatsapp;
  final String? email;

  /// Day and month only, such as "14 March".
  final String? birthday;
  final String? area;

  /// instagram, facebook, tiktok, x, youtube → handle.
  final Map<String, String> socials;

  /// Null when they have no family on record or it isn't visible:
  /// (person id, name, relationship).
  final List<(String?, String, String)>? family;

  /// How many of their details the viewer may not see.
  final int hidden;

  /// Titles and team roles they held before: (title, where, since, until).
  final List<(String, String, DateTime?, DateTime?)> pastRoles;

  factory DirectoryPerson.fromJson(Map<String, dynamic> j) {
    final church = j['church'];
    final socials = j['socials'];
    return DirectoryPerson(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      avatarUrl: j['avatar'] as String?,
      bio: j['bio'] as String? ?? '',
      isMe: j['is_me'] == true,
      churchId: church is Map ? church['id'] as String? : null,
      churchUnitId: church is Map ? church['unit_id'] as String? : null,
      churchName: church is Map ? church['name'] as String? : null,
      titles: [
        for (final t in _maps(j['titles']))
          (
            t['title'] as String? ?? '',
            t['unit_id'] as String? ?? '',
            t['unit'] as String? ?? ''
          )
      ],
      leads: _strings(j['leads']),
      belongsTo: _strings(j['belongs_to']),
      phone: j['phone'] as String?,
      whatsapp: j['whatsapp'] as String?,
      email: j['email'] as String?,
      birthday: j['birthday'] as String?,
      area: j['area'] as String?,
      socials: socials is Map
          ? {for (final e in socials.entries) '${e.key}': '${e.value}'}
          : const {},
      family: j['family'] is List
          ? [
              for (final f in _maps(j['family']))
                (
                  f['person_id'] as String?,
                  f['name'] as String? ?? '',
                  f['relationship'] as String? ?? ''
                )
            ]
          : null,
      hidden: (j['hidden'] as num?)?.toInt() ?? 0,
      username: j['username'] as String?,
      gender: j['gender'] as String?,
      memberSince: DateTime.tryParse(j['member_since'] as String? ?? ''),
      verifiedMember: j['verified_member'] == true,
      maritalStatus: j['marital_status'] is Map
          ? (
              (j['marital_status'] as Map)['code'] as String? ?? '',
              (j['marital_status'] as Map)['label'] as String? ?? '',
              (j['marital_status'] as Map)['label_sw'] as String? ?? '',
            )
          : null,
      anniversary: j['anniversary'] as String?,
      work: [
        for (final w in _maps(j['work']))
          (
            w['occupation'] as String? ?? '',
            w['employer'] as String? ?? '',
            w['status'] as String? ?? '',
            w['current'] == true
          )
      ],
      education: [
        for (final e in _maps(j['education']))
          (
            e['level'] as String? ?? '',
            e['institution'] as String? ?? '',
            e['field'] as String? ?? '',
            (e['year'] as num?)?.toInt(),
            e['current'] == true
          )
      ],
      gifts: _strings(j['gifts']),
      skills: _strings(j['skills']),
      hobbies: _strings(j['hobbies']),
      roles: [for (final r in _maps(j['roles'])) ProfileRole.fromJson(r)],
      teamsCount: (j['teams_count'] as num?)?.toInt() ?? 0,
      pastRoles: [
        for (final r in _maps(j['past_roles']))
          (
            r['title'] as String? ?? '',
            r['unit'] as String? ?? '',
            DateTime.tryParse(r['since'] as String? ?? ''),
            DateTime.tryParse(r['until'] as String? ?? ''),
          )
      ],
    );
  }
}

/// What the Directory's search box found (`directory_search`).
@immutable
class DirectorySearchResult {
  const DirectorySearchResult({
    this.query = '',
    this.places = const [],
    this.churches = const [],
    this.leaders = const [],
    this.members = const [],
  });

  final String query;

  /// Levels above a church: (unit id, name, level, parent).
  final List<(String, String, String, String)> places;

  /// (unit id, name, town, parent, is my church).
  final List<(String, String, String, String, bool)> churches;

  /// Titled people: (person id, name, title, where, how many more titles).
  final List<(String, String, String, String, int)> leaders;

  /// People of the viewer's own church with no title: (person id, name).
  final List<(String, String)> members;

  bool get isEmpty =>
      places.isEmpty && churches.isEmpty && leaders.isEmpty && members.isEmpty;

  factory DirectorySearchResult.fromJson(Map<String, dynamic> j) =>
      DirectorySearchResult(
        query: j['query'] as String? ?? '',
        places: [
          for (final x in _maps(j['places']))
            (
              x['id'] as String,
              x['name'] as String? ?? '',
              x['level'] as String? ?? '',
              x['parent'] as String? ?? ''
            )
        ],
        churches: [
          for (final x in _maps(j['churches']))
            (
              x['unit_id'] as String,
              x['name'] as String? ?? '',
              x['city'] as String? ?? '',
              x['parent'] as String? ?? '',
              x['is_mine'] == true
            )
        ],
        leaders: [
          for (final x in _maps(j['leaders']))
            (
              x['person_id'] as String,
              x['name'] as String? ?? '',
              x['title'] as String? ?? '',
              x['unit'] as String? ?? '',
              (x['more'] as num?)?.toInt() ?? 0
            )
        ],
        members: [
          for (final x in _maps(j['members']))
            (x['person_id'] as String, x['name'] as String? ?? '')
        ],
      );
}

/// A leader of one kind somewhere in part of the tree
/// (`directory_leaders`): "all pastors in a province".
@immutable
class DirectoryRoleHolder {
  const DirectoryRoleHolder({
    this.personId,
    required this.name,
    required this.title,
    this.titleSw,
    required this.unitId,
    required this.unit,
    this.churchId,
    this.level = '',
    this.external = false,
  });

  final String? personId;
  final String name;
  final String title;
  final String? titleSw;

  /// Where they serve.
  final String unitId;
  final String unit;
  final String? churchId;
  final String level;
  final bool external;

  factory DirectoryRoleHolder.fromJson(Map<String, dynamic> j) =>
      DirectoryRoleHolder(
        personId: j['person_id'] as String?,
        name: j['name'] as String? ?? '',
        title: j['title'] as String? ?? '',
        titleSw: j['title_sw'] as String?,
        unitId: j['unit_id'] as String,
        unit: j['unit'] as String? ?? '',
        churchId: j['church_id'] as String?,
        level: j['level'] as String? ?? '',
        external: j['external'] == true,
      );
}

/// The Directory (docs/directory.md).
abstract class DirectoryRepository {
  static DirectoryRepository get instance =>
      OnboardingRepository.instance.isSample
          ? SampleDirectoryRepository.shared
          : SupabaseDirectoryRepository();

  Future<DirectoryHome> home();
  Future<DirectoryUnit> unit(String unitId);
  Future<List<DirectoryMember>> members(String churchId, {String? search});
  Future<DirectoryPerson> person(String personId);

  /// Leaders of one [category] at [unitId] and everywhere below it
  /// (pastoral_position, elder, deacon, oversight_episcopal,
  /// administrative).
  Future<List<DirectoryRoleHolder>> leadersOfKind(
      String unitId, String category);

  /// Churches, places and people matching every word of [query].
  Future<DirectorySearchResult> search(String query);
}

class SupabaseDirectoryRepository implements DirectoryRepository {
  final _db = SupabaseOnboardingRepository();

  Map<String, dynamic> _map(Object? r) => (r as Map).cast<String, dynamic>();

  @override
  Future<DirectoryHome> home() async =>
      DirectoryHome.fromJson(_map(await _db.rpc('directory_home')));

  @override
  Future<DirectoryUnit> unit(String unitId) async => DirectoryUnit.fromJson(
      _map(await _db.rpc('directory_unit', {'p_unit': unitId})));

  @override
  Future<List<DirectoryMember>> members(String churchId,
          {String? search}) async =>
      [
        for (final m in _maps(await _db.rpc(
            'directory_members', {'p_church': churchId, 'p_search': search})))
          DirectoryMember.fromJson(m)
      ];

  @override
  Future<DirectorySearchResult> search(String query) async =>
      DirectorySearchResult.fromJson(
          _map(await _db.rpc('directory_search', {'p_query': query})));

  @override
  Future<List<DirectoryRoleHolder>> leadersOfKind(
          String unitId, String category) async =>
      [
        for (final l in _maps(_map(await _db.rpc('directory_leaders',
            {'p_unit': unitId, 'p_category': category}))['leaders']))
          DirectoryRoleHolder.fromJson(l)
      ];

  @override
  Future<DirectoryPerson> person(String personId) async =>
      DirectoryPerson.fromJson(
          _map(await _db.rpc('directory_person', {'p_person': personId})));
}

/// Sample data for the design preview: KLPT, with the viewer a member of
/// KLPT Bethelehemu Boko (as on the live sample, docs/sample-data.md).
class SampleDirectoryRepository implements DirectoryRepository {
  SampleDirectoryRepository._();

  static final shared = SampleDirectoryRepository._();
  static const _delay = Duration(milliseconds: 200);

  static const _boko = 'c-boko';
  static const _bokoUnit = 'u-boko';

  static DirectoryLeader _l(String id, String name, String title,
          [String? category]) =>
      DirectoryLeader(
          personId: id, name: name, title: title, category: category);

  static final Map<String, DirectoryUnit> _units = {
    'u-national': DirectoryUnit(
      id: 'u-national',
      name: 'KLPT Tanzania',
      level: 'National',
      organisation: 'KLPT',
      leaders: [
        _l('p-gideon', 'Gideon Mwakalinga', 'Presiding Bishop',
            'oversight_episcopal'),
        _l('p-lucy', 'Lucy Temba', 'General Secretary', 'administrative'),
        _l('p-abel', 'Abel Nyirenda', 'National Treasurer', 'administrative'),
      ],
      children: const [
        DirectoryChild(id: 'u-arusha', name: 'Arusha', level: 'Province'),
        DirectoryChild(
            id: 'u-dar', name: 'Dar es Salaam', level: 'Province', churches: 3),
        DirectoryChild(
            id: 'u-morogoro', name: 'Morogoro', level: 'Province', churches: 1),
        DirectoryChild(
            id: 'u-pwani', name: 'Pwani', level: 'Province', churches: 1),
      ],
    ),
    'u-dar': DirectoryUnit(
      id: 'u-dar',
      name: 'Dar es Salaam',
      level: 'Province',
      organisation: 'KLPT',
      path: const [('u-national', 'KLPT Tanzania', 'National')],
      leaders: [
        _l('p-elias', 'Elias Kaaya', 'Bishop', 'oversight_episcopal'),
        _l('p-mary', 'Mary Lyimo', 'Province Secretary', 'administrative'),
      ],
      children: const [
        DirectoryChild(
            id: _bokoUnit,
            name: 'KLPT Bethelehemu Boko',
            level: 'Church',
            churchId: _boko,
            city: 'Boko, Dar es Salaam',
            seniorPastor: 'Samson Mollel',
            latitude: -6.6431,
            longitude: 39.1786),
        DirectoryChild(
            id: 'u-kinondoni',
            name: 'KLPT Kinondoni',
            level: 'Church',
            churchId: 'c-kinondoni',
            city: 'Kinondoni, Dar es Salaam',
            seniorPastor: 'Daniel Mushi',
            latitude: -6.7735,
            longitude: 39.247),
        DirectoryChild(
            id: 'u-mbezi',
            name: 'KLPT Mbezi Beach',
            level: 'Church',
            churchId: 'c-mbezi',
            city: 'Mbezi Beach, Dar es Salaam',
            seniorPastor: 'Ruth Kimaro',
            latitude: -6.7208,
            longitude: 39.221),
      ],
    ),
    _bokoUnit: DirectoryUnit(
      id: _bokoUnit,
      name: 'KLPT Bethelehemu Boko',
      level: 'Church',
      organisation: 'KLPT',
      canManageLeaders: true,
      path: const [
        ('u-national', 'KLPT Tanzania', 'National'),
        ('u-dar', 'Dar es Salaam', 'Province'),
      ],
      leaders: [
        _l('p-samson', 'Samson Mollel', 'Senior Pastor', 'pastoral_position'),
        _l('p-ruth', 'Ruth Mbwambo', 'Assistant Pastor', 'pastoral_position'),
        _l('p-grace', 'Grace Anna Mollel', 'Elder', 'elder'),
        _l('p-daudi', 'Daudi Swai', 'Elder', 'elder'),
        _l('p-joseph', 'Joseph Mollel', 'Deacon', 'deacon'),
        _l('p-neema', 'Neema Kileo', 'Deacon', 'deacon'),
        _l('p-agnes', 'Agnes Mushi', 'Church Secretary', 'administrative'),
      ],
      church: const DirectoryChurch(
        id: _boko,
        name: 'KLPT Bethelehemu Boko',
        city: 'Boko, Dar es Salaam',
        address: 'Boko Basihaya, Bagamoyo Road',
        phone: '+255754000100',
        about: 'A Pentecostal family church on the Bagamoyo road.',
        serviceTimes: ['Sunday 08:00', 'Sunday 10:30', 'Wednesday 18:00'],
        memberCount: 412,
        latitude: -6.6431,
        longitude: 39.1786,
        isMember: true,
        canSeeMembers: true,
        myStatus: 'verified',
      ),
      departments: [
        DirectoryTeam(
            id: 'd-worship',
            name: 'Worship & Music',
            leaders: [
              _l('p-daudi', 'Daudi Swai', 'Leader'),
              _l('p-neema', 'Neema Kileo', 'Secretary'),
            ],
            members: 4),
        DirectoryTeam(
            id: 'd-media',
            name: 'Media & Tech',
            leaders: [_l('p-baraka', 'Baraka Minja', 'Leader')],
            members: 2),
      ],
      groups: [
        DirectoryTeam(
            id: 'g-youth',
            name: 'Youth',
            leaders: [_l('p-baraka', 'Baraka Minja', 'Leader')],
            members: 1),
      ],
      cells: [
        DirectoryTeam(
            id: 'x-morning',
            name: 'Morning Star',
            leaders: [_l('p-halima', 'Halima Juma', 'Leader')],
            members: 4,
            schedule: 'Tuesday 18:00',
            address: 'Boko, near the market'),
        DirectoryTeam(
            id: 'x-bethany',
            name: 'Bethany',
            leaders: [_l('p-neema', 'Neema Kileo', 'Leader')],
            members: 4,
            schedule: 'Friday 17:30',
            address: 'Boko Basihaya'),
      ],
    ),
  };

  static const _members = [
    DirectoryMember(
        personId: 'p-agnes', name: 'Agnes Mushi', titles: ['Church Secretary']),
    DirectoryMember(personId: 'p-anna', name: 'Anna Mushi', isMe: true),
    DirectoryMember(personId: 'p-baraka', name: 'Baraka Minja'),
    DirectoryMember(personId: 'p-daudi', name: 'Daudi Swai', titles: ['Elder']),
    DirectoryMember(
        personId: 'p-grace', name: 'Grace Anna Mollel', titles: ['Elder']),
    DirectoryMember(personId: 'p-halima', name: 'Halima Juma'),
    DirectoryMember(
        personId: 'p-joseph', name: 'Joseph Mollel', titles: ['Deacon']),
    DirectoryMember(
        personId: 'p-neema', name: 'Neema Kileo', titles: ['Deacon']),
    DirectoryMember(personId: 'p-peter', name: 'Peter Swai'),
    DirectoryMember(
        personId: 'p-ruth', name: 'Ruth Mbwambo', titles: ['Assistant Pastor']),
    DirectoryMember(
        personId: 'p-samson',
        name: 'Samson Mollel',
        titles: ['Senior Pastor'],
        isAdmin: true),
  ];

  static const _people = {
    'p-grace': DirectoryPerson(
      id: 'p-grace',
      name: 'Grace Anna Mollel',
      churchId: _boko,
      churchUnitId: _bokoUnit,
      churchName: 'KLPT Bethelehemu Boko',
      titles: [('Elder', _bokoUnit, 'KLPT Bethelehemu Boko')],
      pastRoles: [('Deacon', 'KLPT Bethelehemu Boko', null, null)],
      bio:
          'Mother of three, elder at Boko, and a nurse at Mwananyamala hospital.',
      verifiedMember: true,
      maritalStatus: ('widowed', 'Widowed', 'Mjane'),
      work: [('Nurse', 'Mwananyamala Hospital', 'Employed', true)],
      education: [
        ('Diploma', 'Muhimbili College of Health', 'Nursing', 2012, false)
      ],
      gifts: ['Healing', 'Mercy'],
      skills: ['Counselling', 'First aid'],
      hobbies: ['Gardening'],
      roles: [
        ProfileRole(
            title: 'Elder',
            where: 'KLPT Bethelehemu Boko',
            unitId: _bokoUnit,
            level: 'Church',
            levelType: 'local_church'),
        ProfileRole(
            title: 'Member',
            where: 'Evangelism',
            level: 'Team',
            levelType: 'team',
            teamKind: 'department',
            teamId: 'd-evangelism'),
      ],
      teamsCount: 2,
      belongsTo: ['Evangelism', 'Morning Star'],
      phone: '+255754000201',
      whatsapp: '+255754000201',
      birthday: '14 March',
      family: [
        ('p-frank', 'Frank Mollel', 'child'),
        ('p-joseph', 'Joseph Mollel', 'child'),
        ('p-zawadi', 'Zawadi Mollel', 'child'),
      ],
    ),
    'p-peter': DirectoryPerson(
      id: 'p-peter',
      name: 'Peter Swai',
      churchId: _boko,
      churchUnitId: _bokoUnit,
      churchName: 'KLPT Bethelehemu Boko',
      leads: ['Cornerstone (cell)'],
      hidden: 3,
    ),
    'p-gideon': DirectoryPerson(
      id: 'p-gideon',
      name: 'Gideon Mwakalinga',
      churchName: 'KLPT Kinondoni',
      titles: [('Presiding Bishop', 'u-national', 'KLPT Tanzania')],
      bio: 'Presiding Bishop of KLPT since 2015.',
      maritalStatus: ('married', 'Married', 'Ameoa / Ameolewa'),
      work: [('Presiding Bishop', 'KLPT', 'Employed', true)],
      education: [('Masters', 'Tumaini University', 'Theology', 2004, false)],
      gifts: ['Leadership', 'Teaching', 'Wisdom'],
      roles: [
        ProfileRole(
            title: 'Presiding Bishop',
            where: 'KLPT Tanzania',
            unitId: 'u-national',
            level: 'National',
            levelType: 'headquarters'),
      ],
      phone: '+255754000301',
      whatsapp: '+255754000301',
      email: 'presiding.bishop@example.com',
      socials: {'facebook': 'BishopGideonMwakalinga'},
      hidden: 2,
    ),
  };

  @override
  Future<DirectoryHome> home() async {
    await Future<void>.delayed(_delay);
    return const DirectoryHome(
      churchId: _boko,
      churchUnitId: _bokoUnit,
      churchName: 'KLPT Bethelehemu Boko',
      topUnitId: 'u-national',
      canSeeMembers: true,
    );
  }

  @override
  Future<DirectoryUnit> unit(String unitId) async {
    await Future<void>.delayed(_delay);
    final u = _units[unitId];
    if (u == null) throw const OnboardingException('not_found');
    return u;
  }

  @override
  Future<DirectorySearchResult> search(String query) async {
    await Future<void>.delayed(_delay);
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.join().length < 2) return DirectorySearchResult(query: query);
    bool all(String text) => words.every(text.toLowerCase().contains);
    final places = <(String, String, String, String)>[];
    final churches = <(String, String, String, String, bool)>[];
    final leaders = <String, (String, String, String, String, int)>{};
    void walk(String id, String parent) {
      final u = _units[id];
      if (u != null) {
        if (u.church == null && all(u.name)) {
          places.add((u.id, u.name, u.level, parent));
        }
        for (final l in u.leaders) {
          if (l.personId == null || !all('${l.name} ${l.title} ${u.name}')) {
            continue;
          }
          final had = leaders[l.personId!];
          leaders[l.personId!] = had == null
              ? (l.personId!, l.name, l.title, u.name, 0)
              : (had.$1, had.$2, had.$3, had.$4, had.$5 + 1);
        }
      }
      for (final c in u?.children ?? const <DirectoryChild>[]) {
        if (c.isChurch && all('${c.name} ${c.city}')) {
          churches.add((c.id, c.name, c.city, u!.name, c.churchId == _boko));
        }
        walk(c.id, u!.name);
      }
    }

    walk('u-national', '');
    churches
        .sort((a, b) => a.$5 == b.$5 ? a.$2.compareTo(b.$2) : (a.$5 ? -1 : 1));
    final titled = {
      for (final m in _members)
        if (m.titles.isNotEmpty) m.personId
    };
    return DirectorySearchResult(
      query: query,
      places: places,
      churches: churches,
      leaders: leaders.values.toList()..sort((a, b) => a.$2.compareTo(b.$2)),
      members: [
        for (final m in _members)
          if (!titled.contains(m.personId) &&
              !leaders.containsKey(m.personId) &&
              all(m.name))
            (m.personId, m.name)
      ],
    );
  }

  @override
  Future<List<DirectoryRoleHolder>> leadersOfKind(
      String unitId, String category) async {
    await Future<void>.delayed(_delay);
    final out = <DirectoryRoleHolder>[];
    void walk(String id) {
      final u = _units[id];
      if (u == null) return;
      for (final l in u.leaders) {
        if (l.category == category) {
          out.add(DirectoryRoleHolder(
            personId: l.personId,
            name: l.name,
            title: l.title,
            titleSw: l.titleSw,
            unitId: u.id,
            unit: u.name,
            churchId: u.church?.id,
            level: u.level,
          ));
        }
      }
      for (final c in u.children) {
        walk(c.id);
      }
    }

    walk(unitId);
    return out;
  }

  @override
  Future<List<DirectoryMember>> members(String churchId,
      {String? search}) async {
    await Future<void>.delayed(_delay);
    final q = (search ?? '').trim().toLowerCase();
    return [
      for (final m in _members)
        if (q.isEmpty || m.name.toLowerCase().contains(q)) m
    ];
  }

  @override
  Future<DirectoryPerson> person(String personId) async {
    await Future<void>.delayed(_delay);
    final known = _people[personId];
    if (known != null) return known;
    final m = _members.where((m) => m.personId == personId).firstOrNull;
    return DirectoryPerson(
      id: personId,
      name: m?.name ?? 'Member',
      isMe: m?.isMe ?? false,
      churchId: _boko,
      churchUnitId: _bokoUnit,
      churchName: 'KLPT Bethelehemu Boko',
      titles: [
        for (final t in m?.titles ?? const <String>[])
          (t, _bokoUnit, 'KLPT Bethelehemu Boko')
      ],
      hidden: 1,
    );
  }
}
