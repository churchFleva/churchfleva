// Data shapes used by the onboarding flow (see docs/onboarding.md).
//
// They mirror the Supabase schema closely enough that a Supabase-backed
// OnboardingRepository can map rows onto them without the screens changing.

/// Who can see a personal field. Matches `privacy_levels` and
/// docs/profiles-and-privacy.md.
enum PrivacyLevel { private, leaders, members, public }

enum Gender { male, female }

enum AgeGroup { child, youth, adult, elder }

/// A denomination (domain), e.g. KLPT or TAG.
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
    this.allowGuest = true,
    this.usesParentChurch = false,
    this.parentChurchLabel = 'Main church',
    this.parentChurchLabelSw = 'Kanisa mama',
    this.branchLabel = 'Branch',
    this.branchLabelSw = 'Tawi',
  });

  final String id;
  final String name;
  final String shortName;
  final String description;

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
    this.isVerified = true,
    this.allowGuest = true,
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
  final bool isVerified;
  final bool allowGuest;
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

  bool isSeniorPastor;
  String name;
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
