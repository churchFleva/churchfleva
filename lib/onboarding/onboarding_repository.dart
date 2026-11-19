import 'models.dart';
import 'sample_onboarding_repository.dart';

/// Everything the onboarding screens need from the backend.
///
/// The screens only talk to this interface. [SampleOnboardingRepository]
/// serves sample data so the flow can be reviewed before the Supabase
/// migration in docs/onboarding.md lands; a Supabase implementation will
/// replace it without changing any screen.
abstract class OnboardingRepository {
  /// The repository the app uses. Swap this at start-up for the Supabase
  /// implementation once it exists.
  static OnboardingRepository instance = SampleOnboardingRepository();

  Future<List<Domain>> domains({bool guestOnly = false});

  /// The units at the domain's filter level, e.g. KLPT provinces.
  Future<List<OrgUnit>> filterUnits(String domainId);

  /// Churches matching [query] in [domainId] (all domains when null).
  /// With [nearLatitude] and [nearLongitude] they are sorted by distance,
  /// and limited to [radiusKm] when given; otherwise sorted by name.
  Future<List<Church>> searchChurches({
    String? domainId,
    String query = '',
    String? unitId,
    double? nearLatitude,
    double? nearLongitude,
    double? radiusKm,
    bool guestOnly = false,
  });

  Future<Church?> churchById(String id);

  /// The church whose QR poster shows [code], e.g. "KLPT-BOKO".
  Future<Church?> churchByCode(String code);

  /// Records with no login whose official names match [profile].
  /// Details are masked; see docs/onboarding.md "Matching and linking".
  Future<List<RecordCandidate>> findRecordCandidates(BasicProfile profile);

  /// Answers the candidate's check. On success the login is partially
  /// linked and waits for approval.
  Future<ClaimOutcome> claimRecord(
    RecordCandidate candidate, {
    DateTime? dateOfBirth,
    String? phoneLast4,
  });

  Future<void> createMyProfile(BasicProfile profile);

  Future<void> requestToJoin(Church church);

  Future<void> submitChurch(ChurchDraft draft);

  /// Names a new church can start from, set per denomination (for example
  /// its standard departments). Members can add their own as well.
  Future<ChurchSetupSuggestions> setupSuggestions(String? domainId);

  /// Saves Church setup for a submitted church.
  Future<void> saveChurchSetup(ChurchDraft draft);
}
