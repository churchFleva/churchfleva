import 'package:flutter/material.dart';

import '/app/app.dart';
import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/routes/complete_profile_route.dart';
import '/routes/splash_route.dart';
import '/widgets/home_page.dart';

class HomeRoute extends StatelessWidget {
  const HomeRoute({super.key});

  static const String routeName = 'HomePage';
  static const String routePath = '/homePage';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: SizedBox.expand(
          child: HomePage(
            width: double.infinity,
            height: double.infinity,
            userAvatarUrl: AppImages.defaultAvatar,
            churchName: 'KLPT Bethelehemu Boko',
            churchLogoUrl: AppImages.churchLogo,
            profileComplete: true,
            hasAdminRole: true,
            isChurchVerified: false,
            semanticColor: AppColors.of(context).semantic,
            salutation: 'Shalom',
            onNavigateDrawer: () async {},
            onNavigateNotifications: () async {},
            onNavigateAuth: () async {},
            onNavigateCompleteProfile: () async {},
            onNavigateJoinChurch: () async {},
            onNavigateSermonDetail: (sermonId) async {},
            onNavigateSermonsAll: () async {},
            onNavigateEventDetail: (eventId) async {},
            onNavigateEventsAll: () async {},
            onNavigateNewsAll: () async {},
            onNavigateDirectory: () async {
              context.pushNamed(CompleteProfileRoute.routeName);
            },
            onNavigateEvangelism: () async {},
            onNavigateQuiz: () async {},
            onNavigateLibrary: () async {},
            onNavigateGiving: () async {},
            onNavigatePrayer: () async {},
            onNavigateAdmin: () async {},
            onNavigateWod: () async {},
            onShareWord: (text) async {},
            onNavigateHome: () async {
              context.pushNamed(HomeRoute.routeName);
            },
            onNavigateCommunity: () async {
              context.pushNamed(SplashRoute.routeName);
            },
            onNavigateChat: () async {},
            onNavigateProfile: () async {
              context.pushNamed(HomeRoute.routeName);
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
