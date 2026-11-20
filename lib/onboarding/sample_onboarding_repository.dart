import 'dart:math' as math;

import 'models.dart';
import 'onboarding_repository.dart';

/// Sample data for reviewing the onboarding flow. Nothing is sent anywhere.
///
/// Records that can be claimed (type these names on the basic profile):
/// - "Grace Anna Mollel": two records, one with a date of birth
///   (answer 14/03/1990) and one at another church.
/// - "Baraka John Mwakalinga": a child added by a parent (answer 02/08/2011).
/// - "Joseph Peter Kimaro": registered by the church with a phone only
///   (answer 5678).
class SampleOnboardingRepository implements OnboardingRepository {
  static const _delay = Duration(milliseconds: 450);

  static const _domains = [
    Domain(
      id: 'klpt',
      name: 'Kanisa la Pentekoste Tanzania',
      shortName: 'KLPT',
      description: 'Pentecostal churches across Tanzania',
      filterLevelLabel: 'Province',
      filterLevelLabelSw: 'Jimbo',
      churchLevelLabel: 'Church',
      churchLevelLabelSw: 'Kanisa',
      usesParentChurch: true,
      parentChurchLabel: 'Parish',
      parentChurchLabelSw: 'Parokia',
      branchLabel: 'Branch',
      branchLabelSw: 'Tawi',
    ),
    Domain(
      id: 'tag',
      name: 'Tanzania Assemblies of God',
      shortName: 'TAG',
      description: 'Assemblies of God churches in Tanzania',
      filterLevelLabel: 'Region',
      filterLevelLabelSw: 'Mkoa',
      churchLevelLabel: 'Local church',
      churchLevelLabelSw: 'Kanisa la mtaa',
    ),
    Domain(
      id: 'eagt',
      name: 'Evangelistic Assemblies of God',
      shortName: 'EAGT',
      description: 'Members only, no guest browsing',
      filterLevelLabel: 'Zone',
      filterLevelLabelSw: 'Kanda',
      churchLevelLabel: 'Church',
      churchLevelLabelSw: 'Kanisa',
      allowGuest: false,
    ),
    // An independent church with branches: no denomination, no province;
    // it says "Zone" for cell and "Bishop" for Senior Pastor.
    Domain(
      id: 'vcc',
      name: 'Victory Christian Centre',
      shortName: 'VCC',
      description: 'An independent church with branches',
      kind: OrganisationKind.independentChurch,
      hasFilterLevel: false,
      filterLevelLabel: 'Region',
      filterLevelLabelSw: 'Mkoa',
      churchLevelLabel: 'Church',
      churchLevelLabelSw: 'Kanisa',
      usesParentChurch: true,
      parentChurchLabel: 'Main church',
      parentChurchLabelSw: 'Kanisa mama',
      branchLabel: 'Branch',
      branchLabelSw: 'Tawi',
      terms: _vccTerms,
    ),
  ];

  static const _vccTerms = {
    'cell': {'en_one': 'Zone', 'sw_one': 'Kanda'},
    'senior_pastor': {
      'en_one': 'Bishop',
      'en_many': 'Bishops',
      'sw_one': 'Askofu',
      'sw_many': 'Maaskofu',
      'sw_your': 'Askofu wako',
    },
  };

  static const _units = [
    OrgUnit(id: 'klpt-dsm', domainId: 'klpt', name: 'Dar es Salaam'),
    OrgUnit(id: 'klpt-pwani', domainId: 'klpt', name: 'Pwani'),
    OrgUnit(id: 'klpt-morogoro', domainId: 'klpt', name: 'Morogoro'),
    OrgUnit(id: 'klpt-dodoma', domainId: 'klpt', name: 'Dodoma'),
    OrgUnit(id: 'klpt-arusha', domainId: 'klpt', name: 'Arusha'),
    OrgUnit(id: 'klpt-mwanza', domainId: 'klpt', name: 'Mwanza'),
    OrgUnit(id: 'tag-dsm', domainId: 'tag', name: 'Dar es Salaam'),
    OrgUnit(id: 'tag-mbeya', domainId: 'tag', name: 'Mbeya'),
  ];

  static const _cells = [
    ChurchOption('cell-morning-star', 'Morning Star'),
    ChurchOption('cell-cornerstone', 'Cornerstone'),
    ChurchOption('cell-new-life', 'New Life'),
    ChurchOption('cell-bethany', 'Bethany'),
  ];
  static const _groups = [
    ChurchOption('grp-women', "Women's Fellowship"),
    ChurchOption('grp-men', "Men's Fellowship"),
    ChurchOption('grp-youth', 'Youth'),
    ChurchOption('grp-choir', 'Choir'),
    ChurchOption('grp-intercession', 'Intercession'),
  ];
  static const _departments = [
    ChurchOption('dpt-worship', 'Worship & Music'),
    ChurchOption('dpt-children', 'Children Ministry'),
    ChurchOption('dpt-ushering', 'Ushering'),
    ChurchOption('dpt-media', 'Media & Tech'),
    ChurchOption('dpt-evangelism', 'Evangelism'),
  ];

  static const _churches = [
    Church(
      id: 'c-boko',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-dsm',
      unitName: 'Dar es Salaam',
      name: 'KLPT Bethelehemu Boko',
      code: 'KLPT-BOKO',
      city: 'Boko, Dar es Salaam',
      address: 'Boko Magengeni, near the market',
      latitude: -6.6420,
      longitude: 39.1580,
      seniorPastor: 'Rev. Samson Mollel',
      memberCount: 412,
      serviceTimes: ['Sunday 08:00', 'Sunday 10:30', 'Wednesday 18:00'],
      phone: '+255 712 000 101',
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-kinondoni',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-dsm',
      unitName: 'Dar es Salaam',
      name: 'KLPT Kinondoni',
      code: 'KLPT-KINO',
      city: 'Kinondoni, Dar es Salaam',
      address: 'Kinondoni Mkwajuni',
      latitude: -6.7735,
      longitude: 39.2470,
      seniorPastor: 'Rev. Grace Mushi',
      memberCount: 980,
      serviceTimes: ['Sunday 07:30', 'Sunday 10:00'],
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-mbezi',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-dsm',
      unitName: 'Dar es Salaam',
      name: 'KLPT Mbezi Beach Branch',
      code: 'KLPT-MBEZI',
      city: 'Mbezi Beach, Dar es Salaam',
      address: 'Mbezi Beach, Africana',
      latitude: -6.7280,
      longitude: 39.2110,
      seniorPastor: 'Pst. Daniel Lyimo',
      memberCount: 136,
      serviceTimes: ['Sunday 09:00'],
      parentName: 'KLPT Kinondoni',
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-temeke',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-dsm',
      unitName: 'Dar es Salaam',
      name: 'KLPT Temeke Neema',
      code: 'KLPT-TEMEKE',
      city: 'Temeke, Dar es Salaam',
      address: 'Temeke Mwisho',
      latitude: -6.8530,
      longitude: 39.2650,
      seniorPastor: 'Rev. Peter Shirima',
      memberCount: 254,
      serviceTimes: ['Sunday 09:00', 'Friday 18:00'],
      isVerified: false,
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-kibaha',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-pwani',
      unitName: 'Pwani',
      name: 'KLPT Kibaha Mjini',
      code: 'KLPT-KIBAHA',
      city: 'Kibaha',
      address: 'Kibaha Maili Moja',
      latitude: -6.7670,
      longitude: 38.9190,
      seniorPastor: 'Rev. John Massawe',
      memberCount: 301,
      serviceTimes: ['Sunday 09:30'],
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-morogoro',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-morogoro',
      unitName: 'Morogoro',
      name: 'KLPT Morogoro Kati',
      code: 'KLPT-MORO',
      city: 'Morogoro',
      address: 'Boma Road',
      latitude: -6.8210,
      longitude: 37.6610,
      seniorPastor: 'Rev. Elia Mwakyusa',
      memberCount: 520,
      serviceTimes: ['Sunday 08:00', 'Sunday 10:30'],
      allowGuest: false,
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-dodoma',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-dodoma',
      unitName: 'Dodoma',
      name: 'KLPT Dodoma Makulu',
      code: 'KLPT-DOM',
      city: 'Dodoma',
      address: 'Makulu, near UDOM road',
      latitude: -6.1730,
      longitude: 35.7410,
      seniorPastor: 'Rev. Rehema Nyirenda',
      memberCount: 377,
      serviceTimes: ['Sunday 09:00'],
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-arusha',
      countryCode: 'TZ',
      domainId: 'klpt',
      unitId: 'klpt-arusha',
      unitName: 'Arusha',
      name: 'KLPT Arusha Njiro',
      code: 'KLPT-NJIRO',
      city: 'Arusha',
      address: 'Njiro Block D',
      latitude: -3.4100,
      longitude: 36.7000,
      seniorPastor: 'Rev. Isaac Laizer',
      memberCount: 690,
      serviceTimes: ['Sunday 08:00', 'Sunday 11:00'],
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-tag-mwenge',
      countryCode: 'TZ',
      domainId: 'tag',
      unitId: 'tag-dsm',
      unitName: 'Dar es Salaam',
      name: 'TAG Mwenge Christian Centre',
      code: 'TAG-MWENGE',
      city: 'Mwenge, Dar es Salaam',
      address: 'Mwenge, Sam Nujoma Road',
      latitude: -6.7670,
      longitude: 39.2270,
      seniorPastor: 'Rev. Lucas Ndege',
      memberCount: 1500,
      serviceTimes: ['Sunday 07:00', 'Sunday 09:30', 'Sunday 12:00'],
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-tag-mbeya',
      countryCode: 'TZ',
      domainId: 'tag',
      unitId: 'tag-mbeya',
      unitName: 'Mbeya',
      name: 'TAG Mbeya Mjini',
      code: 'TAG-MBEYA',
      city: 'Mbeya',
      address: 'Sokomatola',
      latitude: -8.9090,
      longitude: 33.4600,
      seniorPastor: 'Rev. Agnes Mwakalinga',
      memberCount: 410,
      serviceTimes: ['Sunday 09:00'],
      cells: _cells,
      groups: _groups,
      departments: _departments,
    ),
    Church(
      id: 'c-vcc-mikocheni',
      countryCode: 'TZ',
      domainId: 'vcc',
      unitId: '',
      unitName: '',
      name: 'Victory Christian Centre Mikocheni',
      code: 'VCC-MIKO',
      city: 'Mikocheni, Dar es Salaam',
      address: 'Mikocheni B',
      latitude: -6.7570,
      longitude: 39.2440,
      seniorPastor: 'Bishop Elias Kweka',
      memberCount: 900,
      serviceTimes: ['Sunday 08:00', 'Sunday 11:00'],
      organisationKind: OrganisationKind.independentChurch,
      organisationShortName: 'VCC',
      terms: _vccTerms,
      cells: [
        ChurchOption('z-msasani', 'Msasani Zone'),
        ChurchOption('z-mikocheni', 'Mikocheni Zone'),
        ChurchOption('z-mwenge', 'Mwenge Zone'),
      ],
      groups: _groups,
      departments: _departments,
    ),
  ];

  // Records with no login, keyed by normalised official name.
  static final _records = <String, List<_SampleRecord>>{
    'grace anna mollel': [
      _SampleRecord(
        const RecordCandidate(
          recordId: 'rec-grace-boko',
          maskedName: 'Grace M.',
          churchId: 'c-boko',
          churchName: 'KLPT Bethelehemu Boko',
          addedBy: 'Registered by the church',
          check: ClaimCheck.dateOfBirth,
        ),
        dateOfBirth: DateTime(1990, 3, 14),
      ),
      _SampleRecord(
        const RecordCandidate(
          recordId: 'rec-grace-kibaha',
          maskedName: 'Grace M.',
          churchId: 'c-kibaha',
          churchName: 'KLPT Kibaha Mjini',
          addedBy: 'Registered by the church',
          check: ClaimCheck.none,
        ),
      ),
    ],
    'baraka john mwakalinga': [
      _SampleRecord(
        const RecordCandidate(
          recordId: 'rec-baraka',
          maskedName: 'Baraka M.',
          churchId: 'c-boko',
          churchName: 'KLPT Bethelehemu Boko',
          addedBy: 'Added by a parent',
          check: ClaimCheck.dateOfBirth,
          isChildRecord: true,
        ),
        dateOfBirth: DateTime(2011, 8, 2),
      ),
    ],
    'joseph peter kimaro': [
      _SampleRecord(
        const RecordCandidate(
          recordId: 'rec-joseph',
          maskedName: 'Joseph K.',
          churchId: 'c-kinondoni',
          churchName: 'KLPT Kinondoni',
          addedBy: 'Registered by the church',
          check: ClaimCheck.phoneLast4,
        ),
        phoneLast4: '5678',
      ),
    ],
  };

  final _attempts = <String, int>{};

  static String normaliseName(String name) =>
      name.toLowerCase().trim().split(RegExp(r'\s+')).join(' ');

  @override
  bool get isSample => true;

  @override
  Future<OnboardingState?> myState() async => null;

  @override
  Future<List<ChurchOption>> churchFamilies(String churchId) async => const [];

  @override
  Future<List<Domain>> domains({bool guestOnly = false}) async {
    await Future<void>.delayed(_delay);
    return _domains.where((d) => !guestOnly || d.allowGuest).toList();
  }

  @override
  Future<List<OrgUnit>> filterUnits(String domainId) async {
    await Future<void>.delayed(_delay ~/ 2);
    return _units.where((u) => u.domainId == domainId).toList();
  }

  @override
  Future<List<Church>> searchChurches({
    String? domainId,
    String query = '',
    String? unitId,
    double? nearLatitude,
    double? nearLongitude,
    double? radiusKm,
    bool guestOnly = false,
  }) async {
    await Future<void>.delayed(_delay);
    final q = query.trim().toLowerCase();
    final results = _churches.where((c) {
      if (domainId != null && c.domainId != domainId) return false;
      if (unitId != null && c.unitId != unitId) return false;
      if (guestOnly && !c.allowGuest) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q) ||
          c.code.toLowerCase().contains(q);
    }).toList();
    if (nearLatitude != null && nearLongitude != null && radiusKm != null) {
      results.removeWhere(
          (c) => distanceKm(nearLatitude, nearLongitude, c) > radiusKm);
    }
    if (nearLatitude != null && nearLongitude != null) {
      results.sort((a, b) => distanceKm(nearLatitude, nearLongitude, a)
          .compareTo(distanceKm(nearLatitude, nearLongitude, b)));
    } else {
      results.sort((a, b) => a.name.compareTo(b.name));
    }
    return results;
  }

  @override
  Future<Church?> churchById(String id) async {
    await Future<void>.delayed(_delay ~/ 2);
    for (final c in _churches) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<Church?> churchByCode(String code) async {
    await Future<void>.delayed(_delay);
    final wanted = code.trim().toUpperCase();
    for (final c in _churches) {
      if (c.code == wanted) return c;
    }
    return null;
  }

  @override
  Future<List<RecordCandidate>> findRecordCandidates(
    BasicProfile profile,
  ) async {
    await Future<void>.delayed(_delay);
    final key = normaliseName(profile.officialName);
    return [for (final r in _records[key] ?? const []) r.candidate];
  }

  @override
  Future<ClaimOutcome> claimRecord(
    RecordCandidate candidate, {
    required BasicProfile profile,
    DateTime? dateOfBirth,
    String? phoneLast4,
  }) async {
    await Future<void>.delayed(_delay);
    final tries = (_attempts[candidate.recordId] ?? 0) + 1;
    _attempts[candidate.recordId] = tries;
    if (tries > 3) return ClaimOutcome.tooManyAttempts;

    final record = _records.values
        .expand((list) => list)
        .firstWhere((r) => r.candidate.recordId == candidate.recordId);
    final ok = switch (candidate.check) {
      ClaimCheck.dateOfBirth => dateOfBirth != null &&
          record.dateOfBirth != null &&
          dateOfBirth.year == record.dateOfBirth!.year &&
          dateOfBirth.month == record.dateOfBirth!.month &&
          dateOfBirth.day == record.dateOfBirth!.day,
      ClaimCheck.phoneLast4 => phoneLast4?.trim() == record.phoneLast4,
      ClaimCheck.none => true,
    };
    return ok ? ClaimOutcome.partialLink : ClaimOutcome.wrongAnswer;
  }

  @override
  Future<void> createMyProfile(BasicProfile profile) =>
      Future<void>.delayed(_delay);

  @override
  Future<void> requestToJoin(Church church) => Future<void>.delayed(_delay);

  @override
  Future<String> submitChurch(ChurchDraft draft) async {
    await Future<void>.delayed(_delay * 2);
    return draft.churchId ??= 'c-new';
  }

  @override
  Future<ChurchSetupSuggestions> setupSuggestions(String? domainId) async {
    await Future<void>.delayed(_delay ~/ 2);
    return const ChurchSetupSuggestions(
      departments: [
        'Worship & Music',
        'Children Ministry',
        'Ushering',
        'Media & Tech',
        'Evangelism',
        'Finance',
      ],
      groups: [
        "Women's Fellowship",
        "Men's Fellowship",
        'Youth',
        'Choir',
        'Intercession',
      ],
    );
  }

  @override
  Future<void> saveChurchSetup(ChurchDraft draft) =>
      Future<void>.delayed(_delay);
}

class _SampleRecord {
  _SampleRecord(this.candidate, {this.dateOfBirth, this.phoneLast4});

  final RecordCandidate candidate;
  final DateTime? dateOfBirth;
  final String? phoneLast4;
}

/// Straight-line distance in kilometres from a point to a church.
double distanceKm(double lat, double lng, Church church) {
  const earthKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(church.latitude - lat);
  final dLng = rad(church.longitude - lng);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat)) *
          math.cos(rad(church.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}
