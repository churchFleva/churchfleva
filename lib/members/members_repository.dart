import 'package:flutter/foundation.dart';

import '/admin/admin_repository.dart';
import '/directory/directory_repository.dart';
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

/// A transfer the organisation's admins can act on: overdue (waiting past
/// 48 hours) or declined (to override).
@immutable
class OrgTransfer {
  const OrgTransfer({
    required this.id,
    required this.name,
    required this.from,
    required this.to,
    this.reason = '',
    this.declineReason = '',
    this.hours = 0,
  });

  final String id;
  final String name;
  final String from;
  final String to;
  final String reason;
  final String declineReason;

  /// How long it has waited (overdue ones).
  final int hours;

  factory OrgTransfer.fromJson(Map<String, dynamic> j) => OrgTransfer(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        from: j['from'] as String? ?? '',
        to: j['to'] as String? ?? '',
        reason: j['reason'] as String? ?? '',
        declineReason: j['decline_reason'] as String? ?? '',
        hours: (j['hours'] as num?)?.toInt() ?? 0,
      );
}

/// A household in a church's register.
@immutable
class HouseholdSummary {
  const HouseholdSummary(
      {required this.id,
      required this.name,
      this.area = '',
      this.head,
      this.people = 0});

  final String id;
  final String name;
  final String area;
  final String? head;
  final int people;

  factory HouseholdSummary.fromJson(Map<String, dynamic> j) => HouseholdSummary(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        area: j['area'] as String? ?? '',
        head: j['head'] as String?,
        people: (j['people'] as num?)?.toInt() ?? 0,
      );
}

/// Someone in a household.
@immutable
class HouseholdPerson {
  const HouseholdPerson({
    required this.entryId,
    this.personId,
    required this.name,
    required this.relationship,
    this.isHead = false,
    this.isMember = false,
    this.hasLogin = false,
    this.isMe = false,
    this.phone = '',
  });

  /// Their row in the household.
  final String entryId;
  final String? personId;
  final String name;
  final String relationship;
  final bool isHead;

  /// A verified member of the church.
  final bool isMember;
  final bool hasLogin;
  final bool isMe;

  /// Managers only.
  final String phone;

  factory HouseholdPerson.fromJson(Map<String, dynamic> j) => HouseholdPerson(
        entryId: j['entry_id'] as String,
        personId: j['person_id'] as String?,
        name: j['name'] as String? ?? '',
        relationship: j['relationship'] as String? ?? 'other',
        isHead: j['is_head'] == true,
        isMember: j['is_member'] == true,
        hasLogin: j['has_login'] == true,
        isMe: j['is_me'] == true,
        phone: j['phone'] as String? ?? '',
      );
}

/// One household (`household`).
@immutable
class Household {
  const Household({
    required this.id,
    required this.name,
    this.description = '',
    this.area = '',
    this.phone = '',
    required this.churchId,
    this.canManage = false,
    this.people = const [],
  });

  final String id;
  final String name;
  final String description;
  final String area;
  final String phone;
  final String churchId;
  final bool canManage;
  final List<HouseholdPerson> people;

  factory Household.fromJson(Map<String, dynamic> j) => Household(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        area: j['area'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        churchId: j['church_id'] as String,
        canManage: j['can_manage'] == true,
        people: [
          for (final x in _maps(j['people'])) HouseholdPerson.fromJson(x)
        ],
      );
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

  /// Transfers needing the organisation's admins: (overdue, declined).
  Future<(List<OrgTransfer>, List<OrgTransfer>)> organisationTransfers(
      String domainId);

  /// A church's households, matching [search] (its admins).
  Future<List<HouseholdSummary>> households(String churchId, {String? search});
  Future<Household> household(String familyId);

  /// Creates (no [familyId]) or edits a household. Returns its id.
  Future<String> saveHousehold(String churchId, String? familyId,
      {required String name,
      String area = '',
      String phone = '',
      String description = ''});

  /// Adds a member of the church (out of any other household there).
  Future<void> addHouseholdMember(
      String familyId, String personId, String relationship);

  /// Adds a relative who isn't a member of the church.
  Future<void> addRelative(String familyId, String name, String relationship,
      {String phone = ''});
  Future<void> setRelationship(String entryId, String relationship);
  Future<void> removeFromHousehold(String entryId);
  Future<void> closeHousehold(String familyId);

  /// Completes a declined transfer (the organisation's admins).
  Future<void> overrideTransfer(String requestId, {String? note});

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
  Future<(List<OrgTransfer>, List<OrgTransfer>)> organisationTransfers(
      String domainId) async {
    final r =
        _map(await _db.rpc('organisation_transfers', {'p_domain': domainId}));
    return (
      [for (final x in _maps(r['overdue'])) OrgTransfer.fromJson(x)],
      [for (final x in _maps(r['declined'])) OrgTransfer.fromJson(x)],
    );
  }

  @override
  Future<List<HouseholdSummary>> households(String churchId,
          {String? search}) async =>
      [
        for (final x in _maps(await _db.rpc(
            'church_households', {'p_church': churchId, 'p_search': search})))
          HouseholdSummary.fromJson(x)
      ];

  @override
  Future<Household> household(String familyId) async => Household.fromJson(
      _map(await _db.rpc('household', {'p_family': familyId})));

  @override
  Future<String> saveHousehold(String churchId, String? familyId,
          {required String name,
          String area = '',
          String phone = '',
          String description = ''}) async =>
      await _db.rpc<dynamic>('save_household', {
        'p_church': churchId,
        'p': {
          if (familyId != null) 'id': familyId,
          'name': name,
          'area': area,
          'phone': phone,
          'description': description,
        },
      }) as String;

  @override
  Future<void> addHouseholdMember(
          String familyId, String personId, String relationship) =>
      _db.rpc<dynamic>('add_household_member', {
        'p_family': familyId,
        'p_person': personId,
        'p_relationship': relationship
      });

  @override
  Future<void> addRelative(String familyId, String name, String relationship,
          {String phone = ''}) =>
      _db.rpc<dynamic>('add_household_relative', {
        'p_family': familyId,
        'p': {'name': name, 'relationship': relationship, 'phone': phone},
      });

  @override
  Future<void> setRelationship(String entryId, String relationship) =>
      _db.rpc<dynamic>('set_household_relationship',
          {'p_entry': entryId, 'p_relationship': relationship});

  @override
  Future<void> removeFromHousehold(String entryId) =>
      _db.rpc<dynamic>('remove_household_entry', {'p_entry': entryId});

  @override
  Future<void> closeHousehold(String familyId) =>
      _db.rpc<dynamic>('close_household', {'p_family': familyId});

  @override
  Future<void> overrideTransfer(String requestId, {String? note}) =>
      _db.rpc<dynamic>(
          'override_member_transfer', {'p_request': requestId, 'p_note': note});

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
    _resetHouseholds();
    _overdue
      ..clear()
      ..add(const OrgTransfer(
          id: 'tr-late',
          name: 'Halima Juma',
          from: 'KLPT Bethelehemu Boko',
          to: 'KLPT Kibaha',
          reason: 'Moved to Kibaha for her business',
          hours: 73));
    _declined
      ..clear()
      ..add(const OrgTransfer(
          id: 'tr-no',
          name: 'Peter Swai',
          from: 'KLPT Bethelehemu Boko',
          to: 'KLPT Mbezi Beach',
          reason: 'Closer to his new home',
          declineReason: 'We have no space this month'));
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
    _overdue.removeWhere((t) => t.id == requestId);
  }

  final List<OrgTransfer> _overdue = [];
  final List<OrgTransfer> _declined = [];

  @override
  Future<(List<OrgTransfer>, List<OrgTransfer>)> organisationTransfers(
      String domainId) async {
    await Future<void>.delayed(_delay);
    if (_members.isEmpty) reset();
    return (List.of(_overdue), List.of(_declined));
  }

  @override
  Future<void> overrideTransfer(String requestId, {String? note}) async {
    await Future<void>.delayed(_delay);
    _declined.removeWhere((t) => t.id == requestId);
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

  final Map<String, Household> _households = {};

  bool _householdsReady = false;

  void _resetHouseholds() {
    _householdsReady = true;
    _households
      ..clear()
      ..['f-mollel'] = const Household(
        id: 'f-mollel',
        name: 'Mollel family',
        area: 'Boko',
        churchId: 'c-boko',
        canManage: true,
        people: [
          HouseholdPerson(
              entryId: 'e1',
              personId: 'p-grace',
              name: 'Grace Anna Mollel',
              relationship: 'head',
              isHead: true,
              isMember: true),
          HouseholdPerson(
              entryId: 'e2',
              personId: 'p-joseph',
              name: 'Joseph Mollel',
              relationship: 'son',
              isMember: true),
          HouseholdPerson(
              entryId: 'e3',
              personId: 'p-frank',
              name: 'Frank Mollel',
              relationship: 'son',
              isMember: true),
          HouseholdPerson(
              entryId: 'e4',
              personId: 'p-zawadi',
              name: 'Zawadi Mollel',
              relationship: 'daughter',
              isMember: true),
        ],
      );
  }

  Household _copyHousehold(Household h,
          {List<HouseholdPerson>? people,
          String? name,
          String? area,
          String? phone}) =>
      Household(
        id: h.id,
        name: name ?? h.name,
        description: h.description,
        area: area ?? h.area,
        phone: phone ?? h.phone,
        churchId: h.churchId,
        canManage: h.canManage,
        people: people ?? h.people,
      );

  @override
  Future<List<HouseholdSummary>> households(String churchId,
      {String? search}) async {
    await Future<void>.delayed(_delay);
    if (!_householdsReady) _resetHouseholds();
    final q = (search ?? '').trim().toLowerCase();
    return [
      for (final h in _households.values)
        if (q.isEmpty ||
            h.name.toLowerCase().contains(q) ||
            h.people.any((p) => p.name.toLowerCase().contains(q)))
          HouseholdSummary(
            id: h.id,
            name: h.name,
            area: h.area,
            head: h.people.where((p) => p.isHead).firstOrNull?.name,
            people: h.people.length,
          ),
    ];
  }

  @override
  Future<Household> household(String familyId) async {
    await Future<void>.delayed(_delay);
    if (!_householdsReady) _resetHouseholds();
    final h = _households[familyId];
    if (h == null) throw const OnboardingException('not_found');
    return h;
  }

  @override
  Future<String> saveHousehold(String churchId, String? familyId,
      {required String name,
      String area = '',
      String phone = '',
      String description = ''}) async {
    await Future<void>.delayed(_delay);
    if (familyId != null) {
      _households[familyId] = _copyHousehold(_households[familyId]!,
          name: name, area: area, phone: phone);
      return familyId;
    }
    final id = 'f-new${_next++}';
    _households[id] = Household(
        id: id,
        name: name,
        area: area,
        phone: phone,
        churchId: churchId,
        canManage: true);
    return id;
  }

  @override
  Future<void> addHouseholdMember(
      String familyId, String personId, String relationship) async {
    await Future<void>.delayed(_delay);
    for (final e in _households.entries.toList()) {
      _households[e.key] = _copyHousehold(e.value, people: [
        for (final p in e.value.people)
          if (p.personId != personId) p
      ]);
    }
    final h = _households[familyId]!;
    final name = _members[personId]?.name ??
        (await SampleDirectoryRepository.shared.members('c-boko'))
            .where((m) => m.personId == personId)
            .firstOrNull
            ?.name ??
        personId;
    _households[familyId] = _copyHousehold(h, people: [
      ...h.people,
      HouseholdPerson(
          entryId: 'e-new${_next++}',
          personId: personId,
          name: name,
          relationship: relationship,
          isMember: true),
    ]);
  }

  @override
  Future<void> addRelative(String familyId, String name, String relationship,
      {String phone = ''}) async {
    await Future<void>.delayed(_delay);
    final h = _households[familyId]!;
    _households[familyId] = _copyHousehold(h, people: [
      ...h.people,
      HouseholdPerson(
          entryId: 'e-new${_next++}',
          personId: 'p-new$_next',
          name: name,
          relationship: relationship,
          phone: phone),
    ]);
  }

  @override
  Future<void> setRelationship(String entryId, String relationship) async {
    await Future<void>.delayed(_delay);
    for (final e in _households.entries.toList()) {
      if (!e.value.people.any((p) => p.entryId == entryId)) continue;
      _households[e.key] = _copyHousehold(e.value, people: [
        for (final p in e.value.people)
          HouseholdPerson(
            entryId: p.entryId,
            personId: p.personId,
            name: p.name,
            relationship: p.entryId == entryId
                ? relationship
                : (relationship == 'head' && p.relationship == 'head'
                    ? 'other'
                    : p.relationship),
            isHead: p.entryId == entryId
                ? relationship == 'head'
                : (relationship == 'head' ? false : p.isHead),
            isMember: p.isMember,
            hasLogin: p.hasLogin,
            phone: p.phone,
          ),
      ]);
    }
  }

  @override
  Future<void> removeFromHousehold(String entryId) async {
    await Future<void>.delayed(_delay);
    for (final e in _households.entries.toList()) {
      _households[e.key] = _copyHousehold(e.value, people: [
        for (final p in e.value.people)
          if (p.entryId != entryId) p
      ]);
    }
  }

  @override
  Future<void> closeHousehold(String familyId) async {
    await Future<void>.delayed(_delay);
    _households.remove(familyId);
  }
}
