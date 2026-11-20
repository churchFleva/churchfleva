// Data shapes used by the onboarding flow (see docs/onboarding.md).
//
// They mirror the Supabase schema closely enough that a Supabase-backed
// OnboardingRepository can map rows onto them without the screens changing.

/// Who can see a personal field, from most open to most closed. [code]
/// matches `privacy_levels.code`; see docs/profiles-and-privacy.md.
enum PrivacyLevel {
  /// Anyone, guests included.
  public('public'),

  /// Verified members of the person's local church.
  members('members'),

  /// The Senior Pastor, pastors, church admins and approved leaders.
  leaders('leaders'),

  /// The Senior Pastor of the person's church, nobody else.
  seniorPastor('senior_pastor'),

  /// Nobody but the person.
  private('private');

  const PrivacyLevel(this.code);

  final String code;

  static PrivacyLevel fromCode(String? code,
          {PrivacyLevel fallback = PrivacyLevel.private}) =>
      values.where((l) => l.code == code).firstOrNull ?? fallback;
}

enum Gender { male, female }

enum AgeGroup { child, youth, adult, elder }

/// What kind of organisation a domain is (`domains.kind`). Independent
/// churches and ministries have their own structure and words, like a
/// denomination, but are not part of one.
enum OrganisationKind {
  denomination('denomination'),
  independentChurch('independent_church'),
  ministry('ministry');

  const OrganisationKind(this.code);

  final String code;

  static OrganisationKind fromCode(String? code) =>
      values.where((k) => k.code == code).firstOrNull ?? denomination;
}

/// An organisation (domain): a denomination such as KLPT or TAG, an
/// independent church, or a ministry.
class Domain {
  const Domain({
    required this.id,
    required this.name,
    required this.shortName,
    required this.description,
    required this.filterLevelLabel,
    required this.filterLevelLabelSw,
    required this.churchLevelLabel,
    required this.churchLevelLabelSw,
    String? slug,
    this.kind = OrganisationKind.denomination,
    this.hasFilterLevel = true,
    this.terms,
    this.allowGuest = true,
    this.usesParentChurch = false,
    this.parentChurchLabel = 'Main church',
    this.parentChurchLabelSw = 'Kanisa mama',
    this.branchLabel = 'Branch',
    this.branchLabelSw = 'Tawi',
  }) : slug = slug ?? id;

  final String id;

  /// Short stable key, e.g. "klpt". A dedicated build names its domain by
  /// this (`--dart-define=DOMAIN_ID=klpt`).
  final String slug;
  final String name;
  final String shortName;
  final String description;

  final OrganisationKind kind;

  bool get isDenomination => kind == OrganisationKind.denomination;

  /// Whether it has a level between the top and its churches to pick or
  /// filter by (KLPT provinces). An independent church usually has none.
  final bool hasFilterLevel;

  /// Its own words for cells, the Senior Pastor and so on (`fn_terms`).
  final Map<String, dynamic>? terms;

  /// The level members filter churches by, e.g. "Province" for KLPT.
  final String filterLevelLabel;
  final String filterLevelLabelSw;

  /// The domain's name for a local church level, e.g. "Church".
  final String churchLevelLabel;
  final String churchLevelLabelSw;
  final bool allowGuest;

  /// Whether churches can be branches of another church
  /// (`domain_church_config.use_parent_church`). KLPT calls the two kinds
  /// Parish and Branch; the labels come from the domain, not the code.
  final bool usesParentChurch;
  final String parentChurchLabel;
  final String parentChurchLabelSw;
  final String branchLabel;
  final String branchLabelSw;

  /// Whether [key] (an id or slug, e.g. the build's DOMAIN_ID) names this
  /// domain.
  bool matches(String? key) => key != null && (key == id || key == slug);
}

/// A node at the domain's filter level, e.g. a KLPT province.
class OrgUnit {
  const OrgUnit({required this.id, required this.domainId, required this.name});

  final String id;
  final String domainId;
  final String name;
}

/// A named option inside a church: cell, group or department.
class ChurchOption {
  const ChurchOption(this.id, this.name);

  final String id;
  final String name;

  Map<String, String> toJson() => {'id': id, 'name': name};
}

class Church {
  const Church({
    required this.id,
    required this.domainId,
    required this.unitId,
    required this.unitName,
    required this.name,
    required this.code,
    required this.city,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.seniorPastor,
    required this.memberCount,
    required this.serviceTimes,
    required this.countryCode,
    this.parentName,
    this.phone,
    this.photoUrl,
    this.organisationKind = OrganisationKind.denomination,
    this.organisationShortName = '',
    this.terms,
    this.modules,
    this.isVerified = true,
    this.allowGuest = true,
    this.hasLocation = true,
    this.cells = const [],
    this.groups = const [],
    this.departments = const [],
  });

  final String id;
  final String domainId;
  final String unitId;

  /// Name of the filter-level unit the church sits under (its province).
  final String unitName;
  final String name;

  /// Short code printed on the church's QR poster, e.g. "KLPT-BOKO".
  final String code;
  final String city;
  final String address;
  final double latitude;
  final double longitude;

  /// ISO country code. Location is the pin ([latitude], [longitude]);
  /// [unitId] is the church's place in its denomination's structure.
  final String countryCode;
  final String seniorPastor;
  final int memberCount;
  final List<String> serviceTimes;

  /// The parent parish, for a branch church.
  final String? parentName;
  final String? phone;

  /// The church's photo (cover image or logo); initials are shown without.
  final String? photoUrl;

  /// The kind and short name of its organisation ("KLPT", or "VCC" for an
  /// independent church).
  final OrganisationKind organisationKind;
  final String organisationShortName;

  /// Its words (organisation's, then the church's own), for the member's own
  /// church only (`fn_terms`).
  final Map<String, dynamic>? terms;

  /// Which optional modules are on, e.g. {"forum": false}, for the member's
  /// own church only (docs/modules.md).
  final Map<String, bool>? modules;
  final bool isVerified;
  final bool allowGuest;

  /// False when the church has no map pin yet; [latitude] and [longitude]
  /// are then 0 and must not be shown.
  final bool hasLocation;
  final List<ChurchOption> cells;
  final List<ChurchOption> groups;
  final List<ChurchOption> departments;
}

/// What the member typed on the basic profile step.
class BasicProfile {
  const BasicProfile({
    required this.firstName,
    required this.middleName,
    required this.surname,
    required this.gender,
    this.dateOfBirth,
    this.dateOfBirthPrivacy = PrivacyLevel.private,
    this.ageGroup,
    this.photoBytes,
  });

  final String firstName;
  final String middleName;
  final String surname;
  final Gender gender;
  final DateTime? dateOfBirth;
  final PrivacyLevel dateOfBirthPrivacy;

  /// Asked only when the date of birth is skipped.
  final AgeGroup? ageGroup;
  final List<int>? photoBytes;

  String get officialName => [firstName, middleName, surname]
      .where((part) => part.trim().isNotEmpty)
      .join(' ');
}

/// What the claimant must answer to create a partial link.
enum ClaimCheck { dateOfBirth, phoneLast4, none }

/// A record with no login that may belong to the person signing up. Only
/// masked details are exposed before a link is approved.
class RecordCandidate {
  const RecordCandidate({
    required this.recordId,
    required this.maskedName,
    required this.churchId,
    required this.churchName,
    required this.addedBy,
    required this.check,
    this.isChildRecord = false,
  });

  final String recordId;

  /// e.g. "Grace M."
  final String maskedName;
  final String churchId;
  final String churchName;

  /// e.g. "Registered by the church" / "Added by a parent".
  final String addedBy;
  final ClaimCheck check;
  final bool isChildRecord;
}

enum ClaimOutcome { partialLink, wrongAnswer, tooManyAttempts }

class ChurchSetupSuggestions {
  const ChurchSetupSuggestions({
    this.departments = const [],
    this.groups = const [],
  });

  final List<String> departments;
  final List<String> groups;
}

enum RequestStatus { pending, approved, declined }

/// A church that someone is asking to create.
class ChurchDraft {
  ChurchDraft({
    this.isSeniorPastor = true,
    this.name = '',
    this.domainId,
    this.unitId,
    this.isBranch = false,
    this.parentName = '',
    this.address = '',
    this.city = '',
    this.phone = '',
    this.email = '',
    List<String>? serviceTimes,
    this.pastorFirstName = '',
    this.pastorMiddleName = '',
    this.pastorSurname = '',
    this.pastorPhone = '',
  }) : serviceTimes = serviceTimes ?? [];

  /// A submitted church, rebuilt from the server (to resume Church setup).
  factory ChurchDraft.fromChurch(Church church) => ChurchDraft(
        name: church.name,
        domainId: church.domainId,
        unitId: church.unitId.isEmpty ? null : church.unitId,
        isBranch: church.parentName != null,
        parentName: church.parentName ?? '',
        address: church.address,
        city: church.city,
        phone: church.phone ?? '',
        serviceTimes: [...church.serviceTimes],
      )
        ..churchId = church.id
        ..latitude = church.hasLocation ? church.latitude : null
        ..longitude = church.hasLocation ? church.longitude : null
        ..countryCode = church.countryCode
        ..cells = [for (final o in church.cells) o.name]
        ..departments = [for (final o in church.departments) o.name]
        ..groups = [for (final o in church.groups) o.name];

  /// Set once the church is submitted.
  String? churchId;

  bool isSeniorPastor;
  String name;

  /// Set when registering a new independent church or ministry instead of a
  /// church in an existing organisation ([domainId] then stays null).
  OrganisationKind? newOrganisation;

  /// A new independent church that has, or plans, more than one location.
  bool hasBranches = false;
  String? domainId;
  String? unitId;
  bool isBranch;
  String parentName;
  String address;
  String city;
  String phone;
  String email;
  List<String> serviceTimes;

  // Where the church is: a map pin, with the address read from it
  // (lib/onboarding/place_search.dart). [address] and [city] above are
  // filled from the pin and stay editable.
  double? latitude;
  double? longitude;

  /// Neighbourhood or district, e.g. "Kinondoni".
  String area = '';
  String region = '';
  String? countryCode;

  bool get hasPin => latitude != null && longitude != null;

  // Only when creating on behalf of the Senior Pastor.
  String pastorFirstName;
  String pastorMiddleName;
  String pastorSurname;
  String pastorPhone;

  /// The delegate's own role, e.g. Secretary, Elder, Administrator.
  String applicantPosition = '';

  // Filled in Church setup after submitting.
  String about = '';
  List<String> cells = [];
  List<String> departments = [];
  List<String> groups = [];

  bool get isSetUp =>
      address.isNotEmpty || cells.isNotEmpty || departments.isNotEmpty;
}

/// Where the signed-in person is in onboarding, as the server sees it.
/// Used to resume the flow on any device and to follow approvals.
class OnboardingState {
  const OnboardingState({
    this.personId,
    this.profile,
    this.profileComplete = false,
    this.avatarUrl,
    this.church,
    this.membershipStatus,
    this.isChurchAdmin = false,
    this.declineReason,
    this.claim,
    this.linkStatus,
    this.linkReason,
    this.claimantProfile,
    this.submittedChurch,
    this.churchStatus,
    this.churchReason,
    this.isStaff = false,
  });

  /// On the ChurchFleva team: outside every church, so never asked to
  /// find one.
  final bool isStaff;

  /// The person's own record; null until the basic profile is saved (or a
  /// claimed record is approved).
  final String? personId;
  final BasicProfile? profile;
  final bool profileComplete;
  final String? avatarUrl;

  /// The church joined or asked to join.
  final Church? church;
  final RequestStatus? membershipStatus;
  final bool isChurchAdmin;
  final String? declineReason;

  /// A record the person claimed (partial link) and its state.
  final RecordCandidate? claim;
  final RequestStatus? linkStatus;
  final String? linkReason;

  /// What they typed before claiming, to continue as a new member.
  final BasicProfile? claimantProfile;

  /// A church they asked to create, and its review.
  final Church? submittedChurch;
  final RequestStatus? churchStatus;
  final String? churchReason;

  bool get hasProfile => personId != null;
}
