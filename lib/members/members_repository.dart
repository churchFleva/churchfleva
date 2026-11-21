import 'package:flutter/foundation.dart';

import '/admin/admin_repository.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';

List<Map<String, dynamic>> _maps(Object? v) => [
      for (final x in (v as List?) ?? const [])
        (x as Map).cast<String, dynamic>()
    ];

/// A department, group or cell, and whether the member is in it.
@immutable
class MemberTeam {
  const MemberTeam({
    required this.kind,
    required this.id,
    required this.name,
    this.member = false,
    this.leads = false,
  });

  /// `department`, `group` or `cell`.
  final String kind;
  final String id;
  final String name;
  final bool member;

  /// They lead it, so they can't be taken out here.
  final bool leads;

  MemberTeam copyWith({bool? member}) => MemberTeam(
      kind: kind,
      id: id,
      name: name,
      member: member ?? this.member,
      leads: leads);

  factory MemberTeam.fromJson(Map<String, dynamic> j) => MemberTeam(
        kind: j['kind'] as String,
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        member: j['member'] == true,
        leads: j['leads'] == true,
      );
}

/// A family at the church: (person id, name, relationship).
@immutable
class MemberFamily {
  const MemberFamily(
      {required this.id, required this.name, this.members = const []});

  final String id;
  final String name;
  final List<(String?, String, String)> members;

  factory MemberFamily.fromJson(Map<String, dynamic> j) => MemberFamily(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        members: [
          for (final m in _maps(j['members']))
            (
              m['person_id'] as String?,
              m['name'] as String? ?? '',
              m['relationship'] as String? ?? 'other'
            )
        ],
      );
}

/// One member, as a church admin sees them (`church_member`).
@immutable
class MemberDetail {
  const MemberDetail({
    required this.personId,
    required this.name,
    this.firstName = '',
    this.middleName = '',
    this.surname = '',
    this.gender,
    this.dateOfBirth,
    this.phone = '',
    this.email = '',
    this.area = '',
    this.city = '',
    this.hasLogin = false,
    this.isMe = false,
    this.isAdmin = false,
    this.status = 'verified',
    this.joinedAt,
    this.memberNumber = '',
    this.titles = const [],
    this.teams = const [],
    this.family,
    this.families = const [],
    this.pendingTransfer,
    this.transfers = const [],
  });

  final String personId;
  final String name;
  final String firstName;
  final String middleName;
  final String surname;

  /// `male`, `female` or null.
  final String? gender;
  final DateTime? dateOfBirth;
  final String phone;
  final String email;
  final String area;
  final String city;

  /// They use the app, so they own their profile: admins edit only the
  /// member number and date joined.
  final bool hasLogin;
  final bool isMe;
  final bool isAdmin;

  /// `verified`, `suspended`, `left`, `transferred_out`…
  final String status;
  final DateTime? joinedAt;
  final String memberNumber;
  final List<String> titles;
  final List<MemberTeam> teams;
  final MemberFamily? family;

  /// The church's families: (id, name).
  final List<(String, String)> families;

  /// A transfer waiting for the other church: (id, to, reason).
  final (String, String, String)? pendingTransfer;

  /// Past transfers: (from, to, status, when).
  final List<(String, String, String, DateTime?)> transfers;

  bool get isSuspended => status == 'suspended';
  bool get isActive => status == 'verified' || status == 'suspended';

  factory MemberDetail.fromJson(Map<String, dynamic> j) {
    final t = j['transfer'];
    final f = j['family'];
    return MemberDetail(
      personId: j['person_id'] as String,
      name: j['name'] as String? ?? '',
      firstName: j['first_name'] as String? ?? '',
      middleName: j['middle_name'] as String? ?? '',
      surname: j['surname'] as String? ?? '',
      gender: j['gender'] as String?,
      dateOfBirth: DateTime.tryParse(j['date_of_birth'] as String? ?? ''),
      phone: j['phone'] as String? ?? '',
      email: j['email'] as String? ?? '',
      area: j['area'] as String? ?? '',
      city: j['city'] as String? ?? '',
      hasLogin: j['has_login'] == true,
      isMe: j['is_me'] == true,
      isAdmin: j['is_admin'] == true,
      status: j['status'] as String? ?? 'verified',
      joinedAt: DateTime.tryParse(j['joined_at'] as String? ?? ''),
      memberNumber: j['member_number'] as String? ?? '',
      titles: [for (final x in (j['titles'] as List?) ?? const []) '$x'],
      teams: [for (final x in _maps(j['teams'])) MemberTeam.fromJson(x)],
      family:
          f is Map ? MemberFamily.fromJson(f.cast<String, dynamic>()) : null,
      families: [
        for (final x in _maps(j['families']))
          (x['id'] as String, x['name'] as String? ?? '')
      ],
      pendingTransfer: t is Map
          ? (
              t['id'] as String,
              t['to'] as String? ?? '',
              t['reason'] as String? ?? ''
            )
          : null,
      transfers: [
        for (final x in _maps(j['transfers']))
          (
            x['from'] as String? ?? '',
            x['to'] as String? ?? '',
            x['status'] as String? ?? '',
            DateTime.tryParse(x['at'] as String? ?? ''),
          )
      ],
    );
  }
}

/// A member being added, or a record's details being edited.
@immutable
class MemberDraft {
  const MemberDraft({
    this.firstName = '',
    this.middleName = '',
    this.surname = '',
    this.gender,
    this.dateOfBirth,
    this.phone = '',
    this.email = '',
    this.area = '',
    this.city = '',
    this.memberNumber = '',
    this.familyId,
    this.relationship,
    this.force = false,
  });

  final String firstName;
  final String middleName;
  final String surname;
  final String? gender;
  final DateTime? dateOfBirth;
  final String phone;
  final String email;
  final String area;
  final String city;
  final String memberNumber;

  /// Adding only: put them in this family.
  final String? familyId;
  final String? relationship;

  /// Add even if they look like an existing member.
  final bool force;

  MemberDraft forced() => MemberDraft(
      firstName: firstName,
      middleName: middleName,
      surname: surname,
      gender: gender,
      dateOfBirth: dateOfBirth,
      phone: phone,
      email: email,
      area: area,
      city: city,
      memberNumber: memberNumber,
      familyId: familyId,
      relationship: relationship,
      force: true);

  static String? _d(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Details only (for someone who uses the app, only the member number).
  Map<String, dynamic> toJson({bool detailsToo = true}) => {
        'member_number': memberNumber,
        if (detailsToo) ...{
          'first_name': firstName,
          'middle_name': middleName,
          'surname': surname,
          'gender': gender,
          'date_of_birth': _d(dateOfBirth),
          'phone': phone,
          'email': email,
          'area': area,
          'city': city,
        },
        if (familyId != null) 'family_id': familyId,
        if (relationship != null) 'relationship': relationship,
        if (force) 'force': true,
      };
}

/// A church a member may be transferred to.
@immutable
class TransferTarget {
  const TransferTarget({required this.id, required this.name, this.city = ''});

  final String id;
  final String name;
  final String city;
}

/// Members management (docs/membership.md).
abstract class MembersRepository {
  static MembersRepository get instance =>
      OnboardingRepository.instance.isSample
          ? SampleMembersRepository.shared
          : SupabaseMembersRepository();

  Future<MemberDetail> member(String churchId, String personId);

  /// Adds someone who doesn't use the app. Throws `possible_duplicate` when
  /// they look like an existing member (add again with [MemberDraft.forced]).
  Future<String> addMember(String churchId, MemberDraft draft);
  Future<void> updateMember(String churchId, String personId, MemberDraft draft,
      {required bool detailsToo});
  Future<void> setTeam(
      String kind, String teamId, String personId, bool member);

  /// Creates a family (no [familyId]) or renames one. Returns its id.
  Future<String> saveFamily(String churchId, String? familyId, String name);

  /// [relationship]: head, spouse, child, parent, other; null takes them out.
  Future<void> setFamilyMember(
      String familyId, String personId, String? relationship);

  /// [status]: suspended (needs [reason]), left, or verified (back).
  Future<void> setStatus(String churchId, String personId, String status,
      {String? reason});
  Future<List<TransferTarget>> transferTargets(String churchId,
      {String? query});
  Future<void> requestTransfer(
      String churchId, String personId, String toChurchId, String reason);
  Future<void> cancelTransfer(String requestId);
  Future<void> decideTransfer(String requestId, bool approve, {String? reason});

  /// The caller's privacy level per field (privacy_fields code → level code).
  Future<Map<String, String>> myPrivacy();
  Future<void> setMyPrivacy(String field, String level);
}

class SupabaseMembersRepository implements MembersRepository {
  final _db = SupabaseOnboardingRepository();

  Map<String, dynamic> _map(Object? r) => (r as Map).cast<String, dynamic>();

  @override
  Future<MemberDetail> member(String churchId, String personId) async =>
      MemberDetail.fromJson(_map(await _db
          .rpc('church_member', {'p_church': churchId, 'p_person': personId})));

  @override
  Future<String> addMember(String churchId, MemberDraft draft) async =>
      await _db.rpc<dynamic>(
              'add_church_member', {'p_church': churchId, 'p': draft.toJson()})
          as String;

  @override
  Future<void> updateMember(String churchId, String personId, MemberDraft draft,
          {required bool detailsToo}) =>
      _db.rpc<dynamic>('update_church_member', {
        'p_church': churchId,
        'p_person': personId,
        'p': draft.toJson(detailsToo: detailsToo),
      });

  @override
  Future<void> setTeam(
          String kind, String teamId, String personId, bool member) =>
      _db.rpc<dynamic>('set_team_membership', {
        'p_kind': kind,
        'p_team': teamId,
        'p_person': personId,
        'p_in': member
      });

  @override
  Future<String> saveFamily(
          String churchId, String? familyId, String name) async =>
      await _db.rpc<dynamic>('save_family', {
        'p_church': churchId,
        'p_family': familyId,
        'p_name': name
      }) as String;

  @override
  Future<void> setFamilyMember(
          String familyId, String personId, String? relationship) =>
      _db.rpc<dynamic>('set_family_member', {
        'p_family': familyId,
        'p_person': personId,
        'p_relationship': relationship
      });

  @override
  Future<void> setStatus(String churchId, String personId, String status,
          {String? reason}) =>
      _db.rpc<dynamic>('set_member_status', {
        'p_church': churchId,
        'p_person': personId,
        'p_status': status,
        'p_reason': reason,
      });

  @override
  Future<List<TransferTarget>> transferTargets(String churchId,
          {String? query}) async =>
      [
        for (final t in _maps(await _db
            .rpc('transfer_targets', {'p_church': churchId, 'p_query': query})))
          TransferTarget(
              id: t['id'] as String,
              name: t['name'] as String? ?? '',
              city: t['city'] as String? ?? '')
      ];

  @override
  Future<void> requestTransfer(
          String churchId, String personId, String toChurchId, String reason) =>
      _db.rpc<dynamic>('request_member_transfer', {
        'p_church': churchId,
        'p_person': personId,
        'p_to_church': toChurchId,
        'p_reason': reason,
      });

  @override
  Future<void> cancelTransfer(String requestId) =>
      _db.rpc<dynamic>('cancel_member_transfer', {'p_request': requestId});

  @override
  Future<void> decideTransfer(String requestId, bool approve,
          {String? reason}) =>
      _db.rpc<dynamic>('decide_member_transfer',
          {'p_request': requestId, 'p_approve': approve, 'p_reason': reason});

  @override
  Future<Map<String, String>> myPrivacy() async => {
        for (final x in _maps(await _db.rpc('my_privacy')))
          x['field'] as String: x['level'] as String? ?? 'members'
      };

  @override
  Future<void> setMyPrivacy(String field, String level) =>
      _db.rpc<dynamic>('set_my_privacy', {'p_field': field, 'p_level': level});
}

/// Sample data for the design preview: KLPT Bethelehemu Boko.
class SampleMembersRepository implements MembersRepository {
  SampleMembersRepository._();

  static final shared = SampleMembersRepository._();
  static const _delay = Duration(milliseconds: 150);

  final Map<String, MemberDetail> _members = {};
  final Map<String, String> _privacy = {};
  final List<MemberFamily> _families = [];
  int _next = 0;

  static const _teams = [
    MemberTeam(kind: 'cell', id: 'x-bethany', name: 'Bethany'),
    MemberTeam(kind: 'cell', id: 'x-morning', name: 'Morning Star'),
    MemberTeam(kind: 'department', id: 'd-media', name: 'Media & Tech'),
    MemberTeam(kind: 'department', id: 'd-worship', name: 'Worship & Music'),
    MemberTeam(kind: 'group', id: 'g-youth', name: 'Youth'),
  ];

  void reset() {
    _next = 0;
    _privacy.clear();
    _families
      ..clear()
      ..add(const MemberFamily(id: 'f-mollel', name: 'Mollel family', members: [
        ('p-grace', 'Grace Anna Mollel', 'head'),
        ('p-joseph', 'Joseph Mollel', 'child'),
      ]));
    _members
      ..clear()
      ..['p-grace'] = MemberDetail(
        personId: 'p-grace',
        name: 'Grace Anna Mollel',
        firstName: 'Grace',
        middleName: 'Anna',
        surname: 'Mollel',
        gender: 'female',
        dateOfBirth: DateTime(1990, 3, 14),
        phone: '+255754000201',
        area: 'Boko',
        city: 'Dar es Salaam',
        joinedAt: DateTime(2012, 6, 3),
        memberNumber: 'BK-001',
        titles: const ['Elder'],
        teams: [
          for (final t in _teams)
            t.id == 'x-morning' ? t.copyWith(member: true) : t
        ],
        family: _families.first,
        families: [for (final f in _families) (f.id, f.name)],
      )
      ..['p-peter'] = MemberDetail(
        personId: 'p-peter',
        name: 'Peter Swai',
        firstName: 'Peter',
        surname: 'Swai',
        gender: 'male',
        hasLogin: true,
        joinedAt: DateTime(2019, 2, 10),
        teams: _teams,
        families: [for (final f in _families) (f.id, f.name)],
      );
  }

  MemberDetail _get(String id) {
    if (_members.isEmpty) reset();
    final m = _members[id];
    if (m == null) throw const OnboardingException('not_member');
    return m;
  }

  MemberDetail _copy(MemberDetail m,
          {String? status,
          List<MemberTeam>? teams,
          MemberFamily? family,
          bool clearFamily = false,
          (String, String, String)? transfer,
          bool clearTransfer = false,
          MemberDraft? details}) =>
      MemberDetail(
        personId: m.personId,
        name: details == null
            ? m.name
            : [details.firstName, details.middleName, details.surname]
                .where((s) => s.isNotEmpty)
                .join(' '),
        firstName: details?.firstName ?? m.firstName,
        middleName: details?.middleName ?? m.middleName,
        surname: details?.surname ?? m.surname,
        gender: details?.gender ?? m.gender,
        dateOfBirth: details?.dateOfBirth ?? m.dateOfBirth,
        phone: details?.phone ?? m.phone,
        email: details?.email ?? m.email,
        area: details?.area ?? m.area,
        city: details?.city ?? m.city,
        hasLogin: m.hasLogin,
        isMe: m.isMe,
        isAdmin: m.isAdmin,
        status: status ?? m.status,
        joinedAt: m.joinedAt,
        memberNumber: details?.memberNumber ?? m.memberNumber,
        titles: m.titles,
        teams: teams ?? m.teams,
        family: clearFamily ? null : (family ?? m.family),
        families: [for (final f in _families) (f.id, f.name)],
        pendingTransfer: clearTransfer ? null : (transfer ?? m.pendingTransfer),
        transfers: m.transfers,
      );

  @override
  Future<MemberDetail> member(String churchId, String personId) async {
    await Future<void>.delayed(_delay);
    return _get(personId);
  }

  @override
  Future<String> addMember(String churchId, MemberDraft d) async {
    await Future<void>.delayed(_delay);
    if (_members.isEmpty) reset();
    final full = [d.firstName, d.middleName, d.surname]
        .where((s) => s.isNotEmpty)
        .join(' ');
    if (!d.force &&
        _members.values
            .any((m) => m.name.toLowerCase() == full.toLowerCase())) {
      throw const OnboardingException('possible_duplicate');
    }
    final id = 'p-new${_next++}';
    _members[id] = _copy(
      MemberDetail(
          personId: id, name: full, joinedAt: DateTime.now(), teams: _teams),
      details: d,
    );
    if (d.familyId != null)
      await setFamilyMember(d.familyId!, id, d.relationship ?? 'other');
    return id;
  }

  @override
  Future<void> updateMember(String churchId, String personId, MemberDraft d,
      {required bool detailsToo}) async {
    await Future<void>.delayed(_delay);
    final m = _get(personId);
    _members[personId] = detailsToo
        ? _copy(m, details: d)
        : _copy(m,
            details: MemberDraft(
                firstName: m.firstName,
                middleName: m.middleName,
                surname: m.surname,
                gender: m.gender,
                dateOfBirth: m.dateOfBirth,
                phone: m.phone,
                email: m.email,
                area: m.area,
                city: m.city,
                memberNumber: d.memberNumber));
  }

  @override
  Future<void> setTeam(
      String kind, String teamId, String personId, bool member) async {
    await Future<void>.delayed(_delay);
    final m = _get(personId);
    _members[personId] = _copy(m, teams: [
      for (final t in m.teams)
        if (t.id == teamId)
          t.copyWith(member: member)
        else if (member && kind == 'cell' && t.kind == 'cell')
          t.copyWith(member: false)
        else
          t
    ]);
  }

  @override
  Future<String> saveFamily(
      String churchId, String? familyId, String name) async {
    await Future<void>.delayed(_delay);
    final id = familyId ?? 'f-new${_next++}';
    _families.removeWhere((f) => f.id == id);
    _families.add(MemberFamily(id: id, name: name));
    return id;
  }

  @override
  Future<void> setFamilyMember(
      String familyId, String personId, String? relationship) async {
    await Future<void>.delayed(_delay);
    final m = _get(personId);
    final i = _families.indexWhere((f) => f.id == familyId);
    final f = _families[i];
    final updated = MemberFamily(id: f.id, name: f.name, members: [
      for (final x in f.members)
        if (x.$1 != personId) x,
      if (relationship != null) (personId, m.name, relationship),
    ]);
    _families[i] = updated;
    _members[personId] = relationship == null
        ? _copy(m, clearFamily: true)
        : _copy(m, family: updated);
  }

  @override
  Future<void> setStatus(String churchId, String personId, String status,
      {String? reason}) async {
    await Future<void>.delayed(_delay);
    if (status == 'suspended' && (reason ?? '').trim().length < 3) {
      throw const OnboardingException('reason_required');
    }
    _members[personId] = _copy(_get(personId), status: status);
  }

  @override
  Future<List<TransferTarget>> transferTargets(String churchId,
      {String? query}) async {
    await Future<void>.delayed(_delay);
    const all = [
      TransferTarget(
          id: 'c-kinondoni',
          name: 'KLPT Kinondoni',
          city: 'Kinondoni, Dar es Salaam'),
      TransferTarget(
          id: 'c-mbezi',
          name: 'KLPT Mbezi Beach',
          city: 'Mbezi Beach, Dar es Salaam'),
      TransferTarget(
          id: 'c-kibaha', name: 'KLPT Kibaha', city: 'Kibaha, Pwani'),
    ];
    final q = (query ?? '').trim().toLowerCase();
    return [
      for (final t in all)
        if (q.isEmpty || t.name.toLowerCase().contains(q)) t
    ];
  }

  @override
  Future<void> requestTransfer(String churchId, String personId,
      String toChurchId, String reason) async {
    await Future<void>.delayed(_delay);
    if (reason.trim().length < 10)
      throw const OnboardingException('reason_too_short');
    final to = (await transferTargets(churchId))
        .firstWhere((t) => t.id == toChurchId)
        .name;
    _members[personId] =
        _copy(_get(personId), transfer: ('tr${_next++}', to, reason.trim()));
  }

  @override
  Future<void> cancelTransfer(String requestId) async {
    await Future<void>.delayed(_delay);
    for (final e in _members.entries.toList()) {
      if (e.value.pendingTransfer?.$1 == requestId) {
        _members[e.key] = _copy(e.value, clearTransfer: true);
      }
    }
  }

  @override
  Future<void> decideTransfer(String requestId, bool approve,
      {String? reason}) async {
    await Future<void>.delayed(_delay);
    if (!approve && (reason ?? '').trim().length < 3) {
      throw const OnboardingException('reason_required');
    }
    SampleAdminRepository.shared.transferDecided(requestId, approve);
  }

  @override
  Future<Map<String, String>> myPrivacy() async {
    await Future<void>.delayed(_delay);
    const fields = [
      'phone',
      'email',
      'date_of_birth',
      'address',
      'occupation',
      'marital_status',
      'social_links',
      'education',
      'employment',
      'spiritual_gifts',
      'skills_hobbies',
      'family',
      'anniversary',
    ];
    return {for (final f in fields) f: _privacy[f] ?? 'members'};
  }

  @override
  Future<void> setMyPrivacy(String field, String level) async {
    await Future<void>.delayed(_delay);
    _privacy[field] = level;
  }
}
