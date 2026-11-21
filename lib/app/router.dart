import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '/admin/admin_screens.dart';
import '/admin/church_people_screen.dart';
import '/directory/directory_screens.dart';
import '/leadership/leadership_history_screen.dart';
import '/leadership/leadership_screens.dart';
import '/members/household_screens.dart';
import '/structure/structure_screens.dart';
import '/committees/committee_screens.dart';
import '/members/member_screens.dart';
import '/teams/team_screens.dart';
import '/teams/zones_screens.dart';
import '/auth/auth_user.dart';
import '/modules/church_modules_screen.dart';
import '/modules/organisation_modules_screen.dart';
import '/onboarding/onboarding_routes.dart';
import '/onboarding/screens/basic_profile_screen.dart';
import '/onboarding/screens/church_setup_screen.dart';
import '/onboarding/screens/create_church_screen.dart';
import '/onboarding/screens/find_church_screen.dart';
import '/onboarding/screens/flow_preview_screen.dart';
import '/onboarding/screens/record_check_screen.dart';
import '/onboarding/screens/status_screens.dart';
import '/routes/routes.dart';

export 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Drives router refreshes when the signed-in user changes.
class AppStateNotifier extends ChangeNotifier {
  AppStateNotifier._();

  static AppStateNotifier? _instance;
  static AppStateNotifier get instance => _instance ??= AppStateNotifier._();

  AuthUser? user;

  /// True until the saved sign-in has been restored (usually at once).
  bool get loading => user == null;
  bool get loggedIn => user?.loggedIn ?? false;

  void update(AuthUser newUser) {
    // Only refresh routes when the signed-in user actually changes.
    final changed =
        user?.uid == null || newUser.uid == null || user?.uid != newUser.uid;
    user = newUser;
    if (changed) notifyListeners();
  }
}

GoRouter createRouter(AppStateNotifier appState) {
  Widget startPage() =>
      appState.loggedIn ? const HomeRoute() : const SplashRoute();

  GoRoute route(String name, String path, Widget Function() build) => GoRoute(
        name: name,
        path: path,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          name: state.name,
          child: _AppPage(appState: appState, child: build()),
        ),
      );

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: kDebugMode,
    refreshListenable: appState,
    navigatorKey: appNavigatorKey,
    errorBuilder: (context, state) => startPage(),
    routes: [
      route('_initialize', '/', startPage),
      route(HomeRoute.routeName, HomeRoute.routePath, () => const HomeRoute()),
      route(SplashRoute.routeName, SplashRoute.routePath,
          () => const SplashRoute()),
      route(
          PilotRoute.routeName, PilotRoute.routePath, () => const PilotRoute()),
      route(CompleteProfileRoute.routeName, CompleteProfileRoute.routePath,
          () => const CompleteProfileRoute()),
      route(AuthenticationRoute.routeName, AuthenticationRoute.routePath,
          () => const AuthenticationRoute()),

      // Admin tools and modules: see docs/modules.md.
      route(AdminHubScreen.routeName, AdminHubScreen.routePath,
          () => const AdminHubScreen()),
      route(VerifyChurchesScreen.routeName, VerifyChurchesScreen.routePath,
          () => const VerifyChurchesScreen()),
      route(
          TeamScreen.routeName, TeamScreen.routePath, () => const TeamScreen()),
      route(OrganisationsScreen.routeName, OrganisationsScreen.routePath,
          () => const OrganisationsScreen()),
      route(ChurchPeopleScreen.routeName, ChurchPeopleScreen.routePath,
          () => const ChurchPeopleScreen()),
      // Directory: see docs/directory.md.
      route(DirectoryScreen.routeName, DirectoryScreen.routePath,
          () => const DirectoryScreen()),
      route(DirectoryUnitScreen.routeName, DirectoryUnitScreen.routePath,
          () => const DirectoryUnitScreen()),
      route(DirectoryMembersScreen.routeName, DirectoryMembersScreen.routePath,
          () => const DirectoryMembersScreen()),
      route(DirectorySearchScreen.routeName, DirectorySearchScreen.routePath,
          () => const DirectorySearchScreen()),
      route(DirectoryLeadersScreen.routeName, DirectoryLeadersScreen.routePath,
          () => const DirectoryLeadersScreen()),
      route(DirectoryPersonScreen.routeName, DirectoryPersonScreen.routePath,
          () => const DirectoryPersonScreen()),
      // Teams: see docs/teams.md.
      route(TeamsScreen.routeName, TeamsScreen.routePath,
          () => const TeamsScreen()),
      route(TeamDetailScreen.routeName, TeamDetailScreen.routePath,
          () => const TeamDetailScreen()),
      route(TeamFormScreen.routeName, TeamFormScreen.routePath,
          () => const TeamFormScreen()),
      route(ZonesScreen.routeName, ZonesScreen.routePath,
          () => const ZonesScreen()),
      route(SplitCellScreen.routeName, SplitCellScreen.routePath,
          () => const SplitCellScreen()),
      route(MinistriesScreen.routeName, MinistriesScreen.routePath,
          () => const MinistriesScreen()),
      // Members: see docs/membership.md.
      route(MemberScreen.routeName, MemberScreen.routePath,
          () => const MemberScreen()),
      route(MemberFormScreen.routeName, MemberFormScreen.routePath,
          () => const MemberFormScreen()),
      route(PrivacyScreen.routeName, PrivacyScreen.routePath,
          () => const PrivacyScreen()),
      route(CommitteesScreen.routeName, CommitteesScreen.routePath,
          () => const CommitteesScreen()),
      route(CommitteeScreen.routeName, CommitteeScreen.routePath,
          () => const CommitteeScreen()),
      route(StructureScreen.routeName, StructureScreen.routePath,
          () => const StructureScreen()),
      route(HouseholdsScreen.routeName, HouseholdsScreen.routePath,
          () => const HouseholdsScreen()),
      route(HouseholdScreen.routeName, HouseholdScreen.routePath,
          () => const HouseholdScreen()),
      route(
          OrganisationTransfersScreen.routeName,
          OrganisationTransfersScreen.routePath,
          () => const OrganisationTransfersScreen()),
      // Leadership: see docs/leadership.md.
      route(LeadershipScreen.routeName, LeadershipScreen.routePath,
          () => const LeadershipScreen()),
      route(
          LeadershipHistoryScreen.routeName,
          LeadershipHistoryScreen.routePath,
          () => const LeadershipHistoryScreen()),
      route(LeadershipTitlesScreen.routeName, LeadershipTitlesScreen.routePath,
          () => const LeadershipTitlesScreen()),
      route(
          OrganisationAdminsScreen.routeName,
          OrganisationAdminsScreen.routePath,
          () => const OrganisationAdminsScreen()),
      route(ChurchModulesScreen.routeName, ChurchModulesScreen.routePath,
          () => const ChurchModulesScreen()),
      route(
          OrganisationModulesScreen.routeName,
          OrganisationModulesScreen.routePath,
          () => const OrganisationModulesScreen()),

      // Onboarding: see docs/onboarding.md.
      route(OnbRoutes.preview, OnbRoutes.previewPath,
          () => const FlowPreviewScreen()),
      route(OnbRoutes.basicProfile, OnbRoutes.basicProfilePath,
          () => const BasicProfileScreen()),
      route(OnbRoutes.isThisYou, OnbRoutes.isThisYouPath,
          () => const RecordCheckScreen()),
      route(OnbRoutes.linkStatus, OnbRoutes.linkStatusPath,
          () => const LinkStatusScreen()),
      route(OnbRoutes.findChurch, OnbRoutes.findChurchPath,
          () => const FindChurchScreen()),
      route(OnbRoutes.membership, OnbRoutes.membershipPath,
          () => const MembershipStatusScreen()),
      route(OnbRoutes.createChurch, OnbRoutes.createChurchPath,
          () => const CreateChurchScreen()),
      route(OnbRoutes.churchSetup, OnbRoutes.churchSetupPath,
          () => const ChurchSetupScreen()),
      route(OnbRoutes.churchStatus, OnbRoutes.churchStatusPath,
          () => const ChurchStatusScreen()),
      // Guests go straight to the church list; denomination is a filter.
      route(OnbRoutes.guestDomain, OnbRoutes.guestDomainPath,
          () => const FindChurchScreen(guestMode: true)),
      route(OnbRoutes.guestChurch, OnbRoutes.guestChurchPath,
          () => const FindChurchScreen(guestMode: true)),
      route(OnbRoutes.guestHome, OnbRoutes.guestHomePath,
          () => const GuestHomeRoute()),
    ],
  );
}

/// Holds a plain backdrop (the animated splash's own colour, no logo) until
/// auth has been restored, and keeps the iOS status bar in step with the
/// theme.
class _AppPage extends StatelessWidget {
  const _AppPage({required this.appState, required this.child});

  final AppStateNotifier appState;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    _syncStatusBarOnIOS(context);
    return ListenableBuilder(
      listenable: appState,
      child: child,
      builder: (context, child) => appState.loading
          ? const ColoredBox(color: Color(0xFF051F2A))
          : child!,
    );
  }
}

// On iOS 16 and below the status bar does not follow the app's brightness.
// https://github.com/flutter/flutter/issues/41067
Brightness? _lastBrightness;
void _syncStatusBarOnIOS(BuildContext context) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
  final brightness = Theme.of(context).brightness;
  if (_lastBrightness == brightness) return;
  _lastBrightness = brightness;
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarBrightness: brightness,
      systemStatusBarContrastEnforced: true,
    ),
  );
}

extension NavigationExtensions on BuildContext {
  /// Pops the current page, or goes to the start page when there is nothing
  /// to pop.
  void safePop() => canPop() ? pop() : go('/');
}
