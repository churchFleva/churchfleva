import 'package:flutter/foundation.dart';

import 'models.dart';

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

  void setMembership(Church value, RequestStatus status, {String? reason}) {
    church = value;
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
    notifyListeners();
  }
}
