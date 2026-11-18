/// Route names and paths for the onboarding flow. Registered in
/// lib/app/router.dart.
abstract final class OnbRoutes {
  static const preview = 'onboardingPreview';
  static const previewPath = '/onboarding';

  static const basicProfile = 'basicProfile';
  static const basicProfilePath = '/onboarding/profile';

  static const isThisYou = 'isThisYou';
  static const isThisYouPath = '/onboarding/is-this-you';

  static const linkStatus = 'linkStatus';
  static const linkStatusPath = '/onboarding/link-status';

  static const findChurch = 'findChurch';
  static const findChurchPath = '/onboarding/find-church';

  static const membership = 'membershipStatus';
  static const membershipPath = '/onboarding/membership';

  static const createChurch = 'createChurch';
  static const createChurchPath = '/onboarding/create-church';

  static const churchSetup = 'churchSetup';
  static const churchSetupPath = '/onboarding/church-setup';

  static const churchStatus = 'churchStatus';
  static const churchStatusPath = '/onboarding/church-status';

  static const guestDomain = 'guestDomain';
  static const guestDomainPath = '/guest';

  static const guestChurch = 'guestChurch';
  static const guestChurchPath = '/guest/church';

  static const guestHome = 'guestHome';
  static const guestHomePath = '/guest/home';
}
