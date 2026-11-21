import 'package:flutter/material.dart';

import '/app/app.dart';
import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/backend/supabase.dart';
import '/admin/admin_repository.dart';
import '/admin/admin_screens.dart';
import '/directory/directory_screens.dart';
import '/modules/modules.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/onboarding_routes.dart';
import '/onboarding/onboarding_session.dart';
import '/routes/authentication_route.dart';
import '/routes/complete_profile_route.dart';
import '/widgets/home_page.dart';

class HomeRoute extends StatefulWidget {
  const HomeRoute({super.key});

  static const String routeName = 'HomePage';
  static const String routePath = '/homePage';

  @override
  State<HomeRoute> createState() => _HomeRouteState();
}

class _HomeRouteState extends State<HomeRoute> {
  /// Once per launch: someone already signed in who hasn't finished
  /// onboarding (no profile, request pending...) continues there.
  static bool _checkedOnLaunch = false;

  final _session = OnboardingSession.instance;

  /// True while checking where a returning person should be, so Home does
  /// not flash before they are sent on.
  bool _resuming = false;

  /// What this person administers, beyond their own church.
  AdminRoles? _roles;

  @override
  void initState() {
    super.initState();
    _session.addListener(_refresh);
    final signedIn = Supabase.instance.client.auth.currentSession != null;
    if (!_checkedOnLaunch &&
        signedIn &&
        !OnboardingRepository.instance.isSample) {
      _checkedOnLaunch = true;
      _resuming = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _resume());
    } else if (signedIn || OnboardingRepository.instance.isSample) {
      _loadRoles();
    }
  }

  Future<void> _loadRoles() async {
    try {
      final roles = await AdminRepository.instance.roles();
      if (mounted) setState(() => _roles = roles);
    } catch (_) {}
  }

  Future<void> _resume() async {
    // Offline or slow: show Home after a few seconds anyway.
    await _session.sync().timeout(const Duration(seconds: 6), onTimeout: () {});
    await _loadRoles().timeout(const Duration(seconds: 4), onTimeout: () {});
    if (!mounted) return;
    final state = _session.serverState;
    final route =
        state == null ? null : nextOnboardingRoute(state, _session.intent);
    // Organisation admins and the ChurchFleva team need not belong to a
    // church to use the app: no "Find your church" for them.
    final adminWithoutChurch = (_roles?.verifies ?? false) &&
        (route == OnbRoutes.findChurch || route == OnbRoutes.createChurch);
    if (route != null && route != HomeRoute.routeName && !adminWithoutChurch) {
      context.goNamed(route);
    } else {
      setState(() => _resuming = false);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _session.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_resuming) {
      return Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final state = _session.serverState;
    final church = _session.church;
    // Screens that don't exist yet say so instead of opening something else.
    Future<void> comingSoon(String what) async =>
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$what is coming soon')),
        );

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: SizedBox.expand(
          child: HomePage(
            width: double.infinity,
            height: double.infinity,
            userAvatarUrl: AppImages.defaultAvatar,
            churchName: church?.name ?? 'KLPT Bethelehemu Boko',
            churchLogoUrl: AppImages.churchLogo,
            profileComplete: state?.profileComplete ?? true,
            hasAdminRole:
                (state?.isChurchAdmin ?? true) || (_roles?.any ?? false),
            hiddenModules: Modules.hidden,
            isChurchVerified: church?.isVerified ?? false,
            semanticColor: AppColors.of(context).semantic,
            salutation: 'Shalom',
            onNavigateDrawer: () async {},
            onNavigateNotifications: () async {},
            onNavigateAuth: () async =>
                context.goNamed(AuthenticationRoute.routeName),
            onNavigateCompleteProfile: () async =>
                context.pushNamed(CompleteProfileRoute.routeName),
            onNavigateJoinChurch: () async =>
                context.pushNamed(OnbRoutes.findChurch),
            onNavigateSermonDetail: (sermonId) async {},
            onNavigateSermonsAll: () async {},
            onNavigateEventDetail: (eventId) async {},
            onNavigateEventsAll: () async {},
            onNavigateNewsAll: () async {},
            onNavigateDirectory: () async =>
                context.pushNamed(DirectoryScreen.routeName),
            onNavigateEvangelism: () async {},
            onNavigateQuiz: () async {},
            onNavigateLibrary: () async {},
            onNavigateGiving: () async {},
            onNavigatePrayer: () async {},
            onNavigateAdmin: () async {
              await context.pushNamed(AdminHubScreen.routeName);
              // Show or hide what was switched on or off.
              if (mounted) setState(() {});
            },
            onNavigateWod: () async {},
            onShareWord: (text) async {},
            onNavigateHome: () async {},
            onNavigateCommunity: () => comingSoon('Community'),
            onNavigateChat: () async {},
            onNavigateProfile: () async {
              // Your own profile; until you have one, the profile form.
              final me = state?.personId;
              me == null
                  ? await context.pushNamed(CompleteProfileRoute.routeName)
                  : await context.pushNamed(DirectoryPersonScreen.routeName,
                      queryParameters: {'id': me});
            },
            onNavigateNotificationSettings: () async {},
            onNavigatePrivacyPolicy: () async {},
            onNavigateSupport: () async {},
            onNavigateManagement: () async {},
            onNavigateSchedules: () async {},
            onLightMode: () async {
              setDarkModeSetting(context, ThemeMode.light);
            },
            onDarkMode: () async {
              setDarkModeSetting(context, ThemeMode.dark);
            },
            onKiswahili: () async {
              setAppLanguage(context, 'sw');
            },
            onEnglish: () async {
              setAppLanguage(context, 'en');
            },
          ),
        ),
      ),
    );
  }
}
