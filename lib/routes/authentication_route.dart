import 'package:flutter/material.dart';

import '/app/app.dart';
import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/onboarding/onboarding_routes.dart';
import '/onboarding/onboarding_session.dart';
import '/routes/home_route.dart';
import '/widgets/authentication.dart';

/// Sign in, create account, one-time code and password reset. Where each
/// outcome leads is described in docs/onboarding.md.
class AuthenticationRoute extends StatelessWidget {
  const AuthenticationRoute({super.key});

  static const String routeName = 'Authentication';
  static const String routePath = '/authentication';

  @override
  Widget build(BuildContext context) {
    // Returning members go home; Home routes anyone without a verified
    // membership to the right onboarding step once the backend is wired.
    Future<void> toHome() async => context.goNamed(HomeRoute.routeName);

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: SizedBox.expand(
          child: Authentication(
            width: double.infinity,
            height: double.infinity,
            supabaseUrl: AppConfig.supabaseUrl,
            supabaseAnonKey: AppConfig.supabaseAnonKey,
            logoDarkMode: AppImages.splashLogo,
            logoLightMode: AppImages.splashLogo,
            googleLogo: AppImages.googleLogo,
            onSigninSuccess:
                (accessToken, refreshToken, expiresAt, expiresIn, userId) =>
                    toHome(),
            // A new account continues with the basic profile.
            onSignupSuccess: (accessToken, refreshToken, expiresAt, expiresIn,
                    userId, phone, email, username, authProvider) async =>
                context.goNamed(OnbRoutes.basicProfile),
            onGoogleSignInSuccess: (accessToken, refreshToken, userId, email,
                    displayName, expiresIn, expiresAt) =>
                toHome(),
            onAppleSignInSuccess: (accessToken, refreshToken, userId, email,
                    displayName, expiresIn, expiresAt) =>
                toHome(),
            // Senior Pastors registering a church: after sign-up the basic
            // profile leads to church registration instead of Find church.
            onRegisterChurch: () async => OnboardingSession.instance
                .setIntent(OnboardingIntent.registerChurch),
            onGuestContinue: () async =>
                context.pushNamed(OnbRoutes.guestDomain),
            onEnglish: () async => setAppLanguage(context, 'en'),
            onKiswahili: () async => setAppLanguage(context, 'sw'),
            onDarkMode: () async => setDarkModeSetting(context, ThemeMode.dark),
            onLightMode: () async =>
                setDarkModeSetting(context, ThemeMode.light),
            onClickTermsAndCondition: () async {},
          ),
        ),
      ),
    );
  }
}
