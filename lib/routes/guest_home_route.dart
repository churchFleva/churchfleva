import 'package:flutter/material.dart';

import '/app/app.dart';
import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/onboarding/l10n.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_routes.dart';
import '/onboarding/onboarding_session.dart';
import '/routes/authentication_route.dart';
import '/widgets/home_page.dart';

/// Home for someone who is not a verified member yet: a guest browsing a
/// church, or a member waiting for approval. Shows that church's public
/// content with a banner that keeps offering the next step.
class GuestHomeRoute extends StatelessWidget {
  const GuestHomeRoute({super.key});

  @override
  Widget build(BuildContext context) {
    final session = OnboardingSession.instance;
    final church = session.guestChurch ?? session.church;
    final waiting = session.membershipStatus == RequestStatus.pending;
    return Scaffold(
      backgroundColor: AppColors.of(context).primaryBackground,
      body: SizedBox.expand(
        child: HomePage(
          width: double.infinity,
          height: double.infinity,
          // 0 = guest, 2 = joined and waiting for approval.
          lifecycleState: waiting ? 2 : 0,
          userDisplayName: waiting
              ? session.profile?.firstName
              : tr(context, 'Guest', 'Mgeni'),
          churchName: church?.name ?? 'ChurchFleva',
          churchLogoUrl: AppImages.churchLogo,
          userAvatarUrl: AppImages.defaultAvatar,
          isChurchVerified: church?.isVerified ?? false,
          profileComplete: false,
          hasAdminRole: false,
          semanticColor: AppColors.of(context).semantic,
          onNavigateAuth: () async =>
              context.goNamed(AuthenticationRoute.routeName),
          onNavigateJoinChurch: () async =>
              context.goNamed(OnbRoutes.findChurch),
          onLightMode: () async => setDarkModeSetting(context, ThemeMode.light),
          onDarkMode: () async => setDarkModeSetting(context, ThemeMode.dark),
          onKiswahili: () async => setAppLanguage(context, 'sw'),
          onEnglish: () async => setAppLanguage(context, 'en'),
        ),
      ),
    );
  }
}
