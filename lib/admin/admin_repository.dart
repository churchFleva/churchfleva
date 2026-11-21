import 'package:flutter/foundation.dart';

import '/modules/modules.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';
import 'church_people.dart';

export 'church_people.dart';

/// What the signed-in person administers (`my_admin_roles`).
@immutable
class AdminRoles {
  const AdminRoles({
    this.staff = false,
    this.platform = false,
    this.verifiesNew = false,
    this.churchIds = const [],
    this.organisations = const [],
    this.units = const [],
  });

  /// On the ChurchFleva team: outside every church and organisation.
  final bool staff;

  /// Manages modules and appoints organisations' admins (ChurchFleva).
  final bool platform;

  /// Verifies new independent churches and ministries (ChurchFleva).
  final bool verifiesNew;
  final List<String> churchIds;

  /// Organisations they administer: (id, short name).
  final List<(String, String)> organisations;

  /// Units they run in an organisation they don't administer (a
  /// province, say): (id, name, organisation id).
  final List<(String, String, String)> units;

  bool get any =>
      staff ||
      platform ||
      churchIds.isNotEmpty ||
      organisations.isNotEmpty ||
      units.isNotEmpty;

  /// Who verifies churches: an organisation's own admins verify its
  /// churches; ChurchFleva verifies only new organisations.
  bool get verifies => verifiesNew || organisations.isNotEmpty;

  factory AdminRoles.fromJson(Map<String, dynamic> j) => AdminRoles(
        staff: j['staff'] == true,
        platform: j['platform'] == true,
        verifiesNew: j['verifies_new'] == true,
        churchIds: [
          for (final c in (j['church_ids'] as List?) ?? const []) '$c'
        ],
        organisations: [
          for (final d in (j['domains'] as List?) ?? const [])
            ((d as Map)['id'] as String, d['short_name'] as String),
        ],
        units: [
          for (final u in (j['units'] as List?) ?? const [])
            (
              (u as Map)['id'] as String,
              u['name'] as String? ?? '',
              u['domain_id'] as String
            ),
        ],
      );
}

/// A church waiting for verification (`pending_church_requests`).
@immutable
class PendingChurch {
  const PendingChurch({
    required this.requestId,
    required this.churchName,
    required this.city,
    required this.organisation,
    required this.newOrganisation,
    required this.applicant,
    required this.applicantPhone,
    required this.isSeniorPastor,
    required this.applicantPosition,
    required this.pastorName,
    required this.pastorPhone,
  });

  final String requestId;
  final String churchName;
  final String city;
  final String organisation;

  /// The first church of a new independent church or ministry: approving it
  /// also verifies the organisation.
  final bool newOrganisation;
  final String applicant;
  final String applicantPhone;
  final bool isSeniorPastor;
  final String applicantPosition;
  final String pastorName;
  final String pastorPhone;

  factory PendingChurch.fromJson(Map<String, dynamic> j) => PendingChurch(
        requestId: j['id'] as String,
        churchName: j['church_name'] as String? ?? '',
        city: j['city'] as String? ?? '',
        organisation: j['organisation'] as String? ?? '',
        newOrganisation: j['new_organisation'] == true,
        applicant: j['applicant'] as String? ?? '',
        applicantPhone: j['applicant_phone'] as String? ?? '',
        isSeniorPastor: j['is_senior_pastor'] == true,
        applicantPosition: j['applicant_position'] as String? ?? '',
        pastorName: j['pastor_name'] as String? ?? '',
        pastorPhone: j['pastor_phone'] as String? ?? '',
      );
}

/// A module made for one organisation or church (`special_features`).
@immutable
class SpecialModule {
  const SpecialModule({
    required this.key,
    required this.nameEn,
    required this.nameSw,
    required this.icon,
    required this.owner,
    required this.listed,
    required this.access,
  });

  final String key;
  final String nameEn;
  final String nameSw;
  final String icon;
  final String owner;

  /// Other organisations can see it and ask for it.
  final bool listed;

  /// Who else may use it: organisation or church names, or "Everyone".
  final List<String> access;

  factory SpecialModule.fromJson(Map<String, dynamic> j) => SpecialModule(
        key: j['key'] as String,
        nameEn: j['name_en'] as String,
        nameSw: j['name_sw'] as String? ?? j['name_en'] as String,
        icon: j['icon'] as String? ?? 'extension',
        owner: j['owner'] as String? ?? '',
        listed: j['is_listed'] == true,
        access: [for (final a in (j['access'] as List?) ?? const []) '$a'],
      );
}

/// An organisation as the ChurchFleva team sees it (`organisations_overview`).
@immutable
class OrganisationSummary {
  const OrganisationSummary({
    required this.id,
    required this.name,
    required this.shortName,
    required this.kind,
    required this.admins,
    required this.waiting,
  });

  final String id;
  final String name;
  final String shortName;
  final OrganisationKind kind;
  final List<String> admins;

  /// Its churches waiting for verification, which only its admins decide.
  final int waiting;

  factory OrganisationSummary.fromJson(Map<String, dynamic> j) =>
      OrganisationSummary(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        shortName: j['short_name'] as String? ?? '',
        kind: OrganisationKind.fromCode(j['kind'] as String?),
        admins: [for (final a in (j['admins'] as List?) ?? const []) '$a'],
        waiting: (j['waiting'] as num?)?.toInt() ?? 0,
      );
}

/// One admin of an organisation (`organisation_admins`).
@immutable
class OrganisationAdmin {
  const OrganisationAdmin({
    required this.id,
    required this.name,
    required this.contact,
    this.isMe = false,
  });

  final String id;
  final String name;

  /// The email or phone they sign in with.
  final String contact;

  /// The signed-in person.
  final bool isMe;

  factory OrganisationAdmin.fromJson(Map<String, dynamic> j) =>
      OrganisationAdmin(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        contact: j['contact'] as String? ?? '',
        isMe: j['is_me'] == true,
      );
}

/// Admin tools: verifying churches and the ChurchFleva team's inbox.
abstract class AdminRepository {
  static AdminRepository get instance => OnboardingRepository.instance.isSample
      ? SampleAdminRepository.shared
      : SupabaseAdminRepository();

  Future<AdminRoles> roles();
  Future<List<PendingChurch>> pendingChurches();
  Future<void> decideChurch(String requestId, bool approve, {String? reason});

  /// Module requests waiting for ChurchFleva.
  Future<List<FeatureRequest>> teamRequests();
  Future<List<SpecialModule>> specialModules();

  /// Opens a special module to an organisation.
  Future<void> grant(String key, String domainId);

  /// Decides a module request that reached ChurchFleva.
  Future<void> decideTeamRequest(String id, bool approve, {String? reason});

  /// Every organisation, its admins and churches waiting (ChurchFleva).
  Future<List<OrganisationSummary>> organisations();

  /// Makes the person who signed in with [contact] (email or phone) an
  /// admin of the organisation. Returns their name. ChurchFleva or the
  /// organisation's own admins.
  Future<String> appointAdmin(String domainId, String contact);

  /// The organisation's admins. ChurchFleva or its own admins.
  Future<List<OrganisationAdmin>> organisationAdmins(String domainId);

  /// Stops [personId] being an admin of the organisation. Its own admins
  /// can't remove the last one (`last_admin`); ChurchFleva can.
  Future<void> removeAdmin(String domainId, String personId);

  /// Who is waiting to join, "Is this you?" claims, and the members. For
  /// the church's admins and its organisation's admins.
  Future<ChurchPeople> churchPeople(String churchId);

  /// Approves or declines a request to join (and the dependants with it).
  Future<void> decideJoin(String membershipId, bool approve, {String? reason});

  /// Approves or declines an "Is this you?" claim.
  Future<void> decideClaim(String claimId, bool approve, {String? reason});

  /// Makes a member an admin of the church, or stops them being one. The
  /// church's own admins can't remove the last one (`last_admin`).
  Future<void> setChurchAdmin(String churchId, String personId, bool admin);
}

class SupabaseAdminRepository implements AdminRepository {
  final _db = SupabaseOnboardingRepository();

  List<Map<String, dynamic>> _list(Object? r) => [
        for (final x in (r as List?) ?? const [])
          (x as Map).cast<String, dynamic>()
      ];

  @override
  Future<AdminRoles> roles() async => AdminRoles.fromJson(
      ((await _db.rpc('my_admin_roles')) as Map).cast<String, dynamic>());

  @override
  Future<List<PendingChurch>> pendingChurches() async => [
        for (final j in _list(await _db.rpc('pending_church_requests')))
          PendingChurch.fromJson(j)
      ];

  @override
  Future<void> decideChurch(String requestId, bool approve, {String? reason}) =>
      _db.rpc<dynamic>('decide_church',
          {'p_request': requestId, 'p_approve': approve, 'p_reason': reason});

  @override
  Future<List<FeatureRequest>> teamRequests() async => [
        for (final j in _list(await _db.rpc('platform_feature_requests')))
          FeatureRequest.fromJson(j),
      ];

  @override
  Future<List<SpecialModule>> specialModules() async => [
        for (final j in _list(await _db.rpc('special_features')))
          SpecialModule.fromJson(j)
      ];

  @override
  Future<void> grant(String key, String domainId) => _db.rpc<dynamic>(
      'grant_feature_access', {'p_feature': key, 'p_domain': domainId});

  @override
  Future<void> decideTeamRequest(String id, bool approve, {String? reason}) =>
      _db.rpc<dynamic>('decide_feature_request',
          {'p_request': id, 'p_approve': approve, 'p_reason': reason});

  @override
  Future<List<OrganisationSummary>> organisations() async => [
        for (final j in _list(await _db.rpc('organisations_overview')))
          OrganisationSummary.fromJson(j)
      ];

  @override
  Future<String> appointAdmin(String domainId, String contact) async {
    final r = await _db.rpc<dynamic>('appoint_organisation_admin',
        {'p_domain': domainId, 'p_contact': contact});
    return ((r as Map?)?['name'] as String?) ?? contact;
  }

  @override
  Future<List<OrganisationAdmin>> organisationAdmins(String domainId) async => [
        for (final j in _list(
            await _db.rpc('organisation_admins', {'p_domain': domainId})))
          OrganisationAdmin.fromJson(j)
      ];

  @override
  Future<void> removeAdmin(String domainId, String personId) =>
      _db.rpc<dynamic>('remove_organisation_admin',
          {'p_domain': domainId, 'p_person': personId});

  @override
  Future<ChurchPeople> churchPeople(
          String churchId) async =>
      ChurchPeople.fromJson(
          ((await _db.rpc('church_people', {'p_church': churchId})) as Map)
              .cast<String, dynamic>());

  @override
  Future<void> decideJoin(String membershipId, bool approve,
          {String? reason}) =>
      _db.rpc<dynamic>('decide_membership', {
        'p_membership': membershipId,
        'p_approve': approve,
        'p_reason': reason
      });

  @override
  Future<void> decideClaim(String claimId, bool approve, {String? reason}) =>
      _db.rpc<dynamic>('decide_link',
          {'p_request': claimId, 'p_approve': approve, 'p_reason': reason});

  @override
  Future<void> setChurchAdmin(String churchId, String personId, bool admin) =>
      _db.rpc<dynamic>('set_church_admin',
          {'p_church': churchId, 'p_person': personId, 'p_admin': admin});
}

/// Sample data for the design preview: the test account is on every team.
class SampleAdminRepository implements AdminRepository {
  SampleAdminRepository._();

  static final shared = SampleAdminRepository._();
  static const _delay = Duration(milliseconds: 250);

  final List<PendingChurch> _churches = [];
  final List<FeatureRequest> _requests = [];
  final Map<String, List<String>> _access = {};
  final List<OrganisationSummary> _orgs = [];
  final Map<String, List<OrganisationAdmin>> _admins = {};
  ChurchPeople _people = const ChurchPeople();

  void reset() {
    _people = const ChurchPeople(
      joining: [
        JoinRequest(
          membershipId: 'm-juma',
          personId: 'p-juma',
          name: 'Juma Mrema',
          contact: '+255754000666',
          dependants: ['Neema Mrema'],
        ),
      ],
      claims: [
        RecordClaim(
          id: 'l-grace',
          recordName: 'Grace Anna Mollel',
          claimantName: 'Grace Mollel',
          claimantContact: '+255713000777',
          check: ClaimCheck.dateOfBirth,
          genderMatches: true,
          verifiedPhone: true,
        ),
      ],
      members: [
        ChurchMember(
            personId: 'p-me',
            name: 'Anna Mushi',
            contact: '+255713000444',
            isAdmin: true,
            isMe: true),
        ChurchMember(
            personId: 'p-samson',
            name: 'Samson Mollel',
            contact: '+255713000888',
            isAdmin: true),
        ChurchMember(
            personId: 'p-esther',
            name: 'Esther Wambura Njau',
            contact: '',
            hasLogin: false),
        ChurchMember(
            personId: 'p-peter', name: 'Peter Swai', contact: '+255713000999'),
      ],
      canRemoveLast: true,
      transfersIn: [
        TransferIn(
          id: 'tr-esther',
          personId: 'p-esther-k',
          name: 'Esther Wambura Njau',
          from: 'KLPT Kinondoni',
          reason: 'Moved to Boko after her wedding',
          phone: '+255754000555',
        ),
      ],
    );
    _admins
      ..clear()
      ..['preview'] = const [
        OrganisationAdmin(
            id: 'p-elias', name: 'Elias Kaaya', contact: 'bishop@klpt.example'),
        OrganisationAdmin(
            id: 'p-me',
            name: 'Anna Mushi',
            contact: '+255713000444',
            isMe: true),
      ]
      ..['vcc'] = const [
        OrganisationAdmin(
            id: 'p-grace', name: 'Grace Massawe', contact: 'grace@vcc.example'),
      ];
    _churches
      ..clear()
      ..addAll(const [
        PendingChurch(
          requestId: 'cr1',
          churchName: 'KLPT Tegeta',
          city: 'Tegeta, Dar es Salaam',
          organisation: 'KLPT',
          newOrganisation: false,
          applicant: 'Rehema Kisanga',
          applicantPhone: '+255744000111',
          isSeniorPastor: false,
          applicantPosition: 'Secretary',
          pastorName: 'Daniel Mushi',
          pastorPhone: '+255712000202',
        ),
        PendingChurch(
          requestId: 'cr2',
          churchName: 'Living Waters Fellowship',
          city: 'Dar es Salaam',
          organisation: 'LWF',
          newOrganisation: true,
          applicant: 'Daudi Lyimo',
          applicantPhone: '+255755000333',
          isSeniorPastor: true,
          applicantPosition: '',
          pastorName: '',
          pastorPhone: '',
        ),
      ]);
    _requests
      ..clear()
      ..add(const FeatureRequest(
        id: 'fr1',
        featureKey: null,
        kind: FeatureRequestKind.newModule,
        status: FeatureRequestStatus.pending,
        atOrganisation: false,
        title: 'Choir rota',
        details: 'Who sings which Sunday',
        churchName: 'KLPT Bethelehemu Boko',
        organisation: 'KLPT',
      ));
    _access
      ..clear()
      ..['klpt_hymnal'] = [];
    _orgs
      ..clear()
      ..addAll(const [
        OrganisationSummary(
          id: 'tag',
          name: 'Tanzania Assemblies of God',
          shortName: 'TAG',
          kind: OrganisationKind.denomination,
          admins: [],
          waiting: 3,
        ),
        OrganisationSummary(
          id: 'preview',
          name: 'Kanisa la Pentekoste Tanzania',
          shortName: 'KLPT',
          kind: OrganisationKind.denomination,
          admins: ['Elias Kaaya'],
          waiting: 1,
        ),
        OrganisationSummary(
          id: 'vcc',
          name: 'Victory Christian Centre',
          shortName: 'VCC',
          kind: OrganisationKind.independentChurch,
          admins: ['Grace Massawe'],
          waiting: 0,
        ),
      ]);
  }

  @override
  Future<AdminRoles> roles() async {
    await Future<void>.delayed(_delay);
    return const AdminRoles(
      platform: true,
      verifiesNew: true,
      churchIds: ['c-boko'],
      organisations: [('preview', 'KLPT')],
    );
  }

  @override
  Future<List<PendingChurch>> pendingChurches() async {
    await Future<void>.delayed(_delay);
    if (_churches.isEmpty && _requests.isEmpty) reset();
    return List.of(_churches);
  }

  @override
  Future<void> decideChurch(String requestId, bool approve,
      {String? reason}) async {
    await Future<void>.delayed(_delay);
    _churches.removeWhere((c) => c.requestId == requestId);
  }

  @override
  Future<List<FeatureRequest>> teamRequests() async {
    await Future<void>.delayed(_delay);
    return List.of(_requests);
  }

  @override
  Future<List<SpecialModule>> specialModules() async {
    await Future<void>.delayed(_delay);
    if (_access.isEmpty) _access['klpt_hymnal'] = [];
    return [
      SpecialModule(
        key: 'klpt_hymnal',
        nameEn: 'Hymn book',
        nameSw: 'Kitabu cha nyimbo',
        icon: 'music_note',
        owner: 'KLPT',
        listed: true,
        access: List.of(_access['klpt_hymnal']!),
      ),
    ];
  }

  @override
  Future<void> grant(String key, String domainId) async {
    await Future<void>.delayed(_delay);
    (_access[key] ??= [])
        .add(domainId == 'vcc' ? 'VCC' : domainId.toUpperCase());
  }

  @override
  Future<void> decideTeamRequest(String id, bool approve,
      {String? reason}) async {
    await Future<void>.delayed(_delay);
    _requests.removeWhere((r) => r.id == id);
  }

  @override
  Future<List<OrganisationSummary>> organisations() async {
    await Future<void>.delayed(_delay);
    if (_orgs.isEmpty) reset();
    return [
      for (final o in _orgs)
        OrganisationSummary(
          id: o.id,
          name: o.name,
          shortName: o.shortName,
          kind: o.kind,
          admins: [for (final a in _admins[o.id] ?? const []) a.name],
          waiting: o.waiting,
        ),
    ];
  }

  @override
  Future<String> appointAdmin(String domainId, String contact) async {
    await Future<void>.delayed(_delay);
    const name = 'Joseph Mwakyusa';
    (_admins[domainId] ??= []).add(OrganisationAdmin(
        id: 'p-joseph-${_admins[domainId]!.length}',
        name: name,
        contact: contact));
    return name;
  }

  @override
  Future<List<OrganisationAdmin>> organisationAdmins(String domainId) async {
    await Future<void>.delayed(_delay);
    if (_orgs.isEmpty) reset();
    return List.of(_admins[domainId] ?? const []);
  }

  /// The sample account is on the ChurchFleva team, so it may remove the
  /// last admin too.
  @override
  Future<void> removeAdmin(String domainId, String personId) async {
    await Future<void>.delayed(_delay);
    final list = _admins[domainId] ?? [];
    if (!list.any((a) => a.id == personId)) {
      throw const OnboardingException('not_admin');
    }
    _admins[domainId] = [
      for (final a in list)
        if (a.id != personId) a
    ];
  }

  @override
  Future<ChurchPeople> churchPeople(String churchId) async {
    await Future<void>.delayed(_delay);
    if (_orgs.isEmpty) reset();
    return _people;
  }

  @override
  Future<void> decideJoin(String membershipId, bool approve,
      {String? reason}) async {
    await Future<void>.delayed(_delay);
    final r = _people.joining.firstWhere((j) => j.membershipId == membershipId);
    _people = _people.copyWith(
      joining: [
        for (final j in _people.joining)
          if (j.membershipId != membershipId) j
      ],
      members: [
        ..._people.members,
        if (approve) ...[
          ChurchMember(personId: r.personId, name: r.name, contact: r.contact),
          for (final d in r.dependants)
            ChurchMember(
                personId: 'p-$d', name: d, contact: '', hasLogin: false),
        ],
      ],
    );
  }

  @override
  Future<void> decideClaim(String claimId, bool approve,
      {String? reason}) async {
    await Future<void>.delayed(_delay);
    _people = _people.copyWith(claims: [
      for (final c in _people.claims)
        if (c.id != claimId) c
    ]);
  }

  @override
  Future<void> setChurchAdmin(
      String churchId, String personId, bool admin) async {
    await Future<void>.delayed(_delay);
    final m = _people.members.firstWhere((m) => m.personId == personId,
        orElse: () => throw const OnboardingException('not_member'));
    if (admin && !m.hasLogin) throw const OnboardingException('no_login');
    _people = _people.copyWith(members: [
      for (final x in _people.members)
        x.personId == personId ? x.copyWith(isAdmin: admin) : x
    ]);
  }

  /// A transfer decided in the sample members repository: it leaves the
  /// list, and an accepted one joins the members.
  void transferDecided(String id, bool accepted) {
    final t = _people.transfersIn.where((t) => t.id == id).firstOrNull;
    if (t == null) return;
    _people = _people.copyWith(
      transfersIn: [
        for (final x in _people.transfersIn)
          if (x.id != id) x
      ],
      members: [
        ..._people.members,
        if (accepted)
          ChurchMember(personId: t.personId, name: t.name, contact: t.phone),
      ],
    );
  }
}
