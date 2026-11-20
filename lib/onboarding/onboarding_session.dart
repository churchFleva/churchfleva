import 'package:flutter/foundation.dart';

import '/modules/modules.dart';
import 'models.dart';
import 'vocabulary.dart';
import 'onboarding_repository.dart';

/// Why the person is signing up: to join a church, or to register one as
/// (or for) its Senior Pastor.
enum OnboardingIntent { joinChurch, registerChurch }

/// Where the person is in onboarding. Screens read and update this instead
/// of passing objects through routes, so a step can be reopened or
/// previewed on its own.
class OnboardingSession extends ChangeNotifier {
  OnboardingSession._();

  static final OnboardingSession instance = OnboardingSession._();

  /// Shows "Simulate approval" style controls for reviewing every state.
  /// On in debug builds and in web previews built with UI_PREVIEW=true.
  static const bool previewTools =
      kDebugMode || bool.fromEnvironment('UI_PREVIEW');

  OnboardingIntent intent = OnboardingIntent.joinChurch;

  BasicProfile? profile;

  /// Official names typed on Create account, used to prefill the basic
  /// profile so they are not asked for twice.
  (String first, String middle, String surname)? signupNames;

  /// The record the person said was theirs (partial link), if any.
  RecordCandidate? claimedRecord;
  RequestStatus? linkStatus;

  Church? church;
  RequestStatus? membershipStatus;
  String? declineReason;

  ChurchDraft? churchDraft;
  RequestStatus? churchStatus;

  Domain? guestDomain;
  Church? guestChurch;

  void setProfile(BasicProfile value) {
    profile = value;
    notifyListeners();
  }

  void setClaim(RecordCandidate candidate) {
    claimedRecord = candidate;
    linkStatus = RequestStatus.pending;
    notifyListeners();
  }

  void setLinkStatus(RequestStatus status) {
    linkStatus = status;
    if (status == RequestStatus.declined) claimedRecord = null;
    notifyListeners();
  }

  /// Uses [church]'s words (Zone instead of Cell, and so on) when the
  /// server sent them; a church from search results carries none.
  void _adoptWords(Church? church) {
    final terms = church?.terms;
    if (terms != null) Vocabulary.current = Vocabulary.fromJson(terms);
    final modules = church?.modules;
    if (modules != null) Modules.current = modules;
  }

  /// Before the person has a church: the words of the organisation a
  /// dedicated build belongs to, or of the one being registered under.
  void useOrganisationWords(Domain? domain) {
    if (church?.terms != null) return;
    Vocabulary.current = Vocabulary.fromJson(domain?.terms);
  }

  void setMembership(Church value, RequestStatus status, {String? reason}) {
    church = value;
    _adoptWords(value);
    membershipStatus = status;
    declineReason = reason;
    notifyListeners();
  }

  void setChurchDraft(ChurchDraft draft, RequestStatus status) {
    churchDraft = draft;
    churchStatus = status;
    notifyListeners();
  }

  void setGuest({Domain? domain, Church? church}) {
    if (domain != null) guestDomain = domain;
    guestChurch = church;
    notifyListeners();
  }

  void setSignupNames(String first, String middle, String surname) {
    signupNames = (first, middle, surname);
    notifyListeners();
  }

  /// The server's view of the signed-in person (OnboardingRepository.myState).
  OnboardingState? serverState;

  /// Takes on what the server knows, e.g. on a new device or after an
  /// approval. Draft details typed on this device are kept.
  void applyState(OnboardingState state) {
    serverState = state;
    profile = state.profile ?? state.claimantProfile ?? profile;
    if (state.claim != null) {
      // Keep the richer candidate picked on this device when it's the same.
      if (claimedRecord?.recordId != state.claim!.recordId) {
        claimedRecord = state.claim;
      }
      linkStatus = state.linkStatus;
    } else {
      claimedRecord = null;
      linkStatus = null;
    }
    church = state.church;
    _adoptWords(state.church ?? state.submittedChurch);
    membershipStatus = state.membershipStatus;
    declineReason = state.declineReason;
    if (state.submittedChurch != null) {
      if (churchDraft?.churchId != state.submittedChurch!.id) {
        churchDraft = ChurchDraft.fromChurch(state.submittedChurch!);
      }
      churchStatus = state.churchStatus;
    } else {
      churchDraft = null;
      churchStatus = null;
    }
    notifyListeners();
  }

  /// Refreshes [serverState] from the backend. Errors are ignored: the
  /// screens keep showing what they had.
  Future<void> sync() async {
    try {
      final state = await OnboardingRepository.instance.myState();
      if (state != null) applyState(state);
    } catch (_) {}
  }

  void setIntent(OnboardingIntent value) {
    intent = value;
    notifyListeners();
  }

  void reset() {
    intent = OnboardingIntent.joinChurch;
    profile = null;
    signupNames = null;
    claimedRecord = null;
    linkStatus = null;
    church = null;
    membershipStatus = null;
    declineReason = null;
    churchDraft = null;
    churchStatus = null;
    guestDomain = null;
    guestChurch = null;
    serverState = null;
    Vocabulary.current = Vocabulary.defaults;
    Modules.current = const {};
    notifyListeners();
  }
}
