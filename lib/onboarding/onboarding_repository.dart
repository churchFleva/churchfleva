import 'models.dart';
import 'sample_onboarding_repository.dart';
import 'supabase_onboarding_repository.dart';

/// Everything the onboarding screens need from the backend.
///
/// The screens only talk to this interface. [SupabaseOnboardingRepository]
/// is the real backend (functions in
/// supabase/migrations/20261119090000_onboarding_backend.sql);
/// SampleOnboardingRepository serves sample data for the design preview
/// (`/onboarding`) and test accounts.
abstract class OnboardingRepository {
  /// The repository the app uses. The design preview and test accounts
  /// switch it to sample data.
  static OnboardingRepository instance = SupabaseOnboardingRepository();

  /// Real sign-ins: the Supabase backend.
  static void useBackend() {
    if (instance.isSample) instance = SupabaseOnboardingRepository();
  }

  /// The design preview and test accounts: sample data, nothing saved.
  static void useSampleData() {
    if (!instance.isSample) instance = SampleOnboardingRepository();
  }

  /// True for sample data, where "Preview only" panels may simulate
  /// approvals. Never true for the real backend.
  bool get isSample => false;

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

  /// Where the signed-in person is in onboarding. Null when signed out.
  Future<OnboardingState?> myState();

  /// Records with no login whose official names match [profile].
  /// Details are masked; see docs/onboarding.md "Matching and linking".
  Future<List<RecordCandidate>> findRecordCandidates(BasicProfile profile);

  /// Answers the candidate's check. On success the login is partially
  /// linked and waits for approval. [profile] is what the person typed,
  /// kept in case the link is rejected.
  Future<ClaimOutcome> claimRecord(
    RecordCandidate candidate, {
    required BasicProfile profile,
    DateTime? dateOfBirth,
    String? phoneLast4,
  });

  /// Saves the basic profile as the person's own record. Also ends a claim
  /// that is still waiting ("continue as a new member").
  Future<void> createMyProfile(BasicProfile profile);

  Future<void> requestToJoin(Church church);

  /// Registers a church; returns its id.
  Future<String> submitChurch(ChurchDraft draft);

  /// Names a new church can start from, set per denomination (for example
  /// its standard departments). Members can add their own as well.
  Future<ChurchSetupSuggestions> setupSuggestions(String? domainId);

  /// Saves Church setup for a submitted church.
  Future<void> saveChurchSetup(ChurchDraft draft);

  /// Families already registered at [churchId], for "join a family".
  Future<List<ChurchOption>> churchFamilies(String churchId);
}

/// A backend call failed. [code] is the server's reason when there is one
/// (for example `rate_limited`, `username_taken`).
class OnboardingException implements Exception {
  const OnboardingException(this.code, [this.cause]);

  final String code;
  final Object? cause;

  bool get isNetwork => code == 'network';

  @override
  String toString() => 'OnboardingException($code)';
}
