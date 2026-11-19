import 'package:flutter/material.dart';

import '/app/app.dart';
import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_repository.dart';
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
    // Everyone continues where they left off: basic profile, a pending
    // request, or Home. Offline, Home shows what it has.
    Future<void> toHome() async {
      OnboardingRepository.useBackend();
      final routed = await continueOnboarding(context);
      if (!routed && context.mounted) context.goNamed(HomeRoute.routeName);
    }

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
                userId, phone, email, username, authProvider) async {
              OnboardingRepository.useBackend();
              context.goNamed(OnbRoutes.basicProfile);
            },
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
            onSignupNames: (first, middle, surname) async => OnboardingSession
                .instance
                .setSignupNames(first, middle, surname),
            languageChosen: AppTheme.savedLanguage != null,
            onTestAccount: OnboardingSession.previewTools
                ? () => _startTestAccount(context)
                : null,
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

/// Test builds only: continue exactly as someone who has just created an
/// account, without touching Supabase. The names decide what happens next
/// (see SampleOnboardingRepository for the records they match).
Future<void> _startTestAccount(BuildContext context) async {
  final choice = await showModalBottomSheet<_TestAccount>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final account in _TestAccount.values)
            ListTile(
              leading: Icon(account.icon),
              title: Text(account.title),
              subtitle: Text(account.subtitle),
              onTap: () => Navigator.of(sheetContext).pop(account),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  OnboardingRepository.useSampleData();
  final session = OnboardingSession.instance
    ..reset()
    ..setSignupNames(choice.first, choice.middle, choice.surname);
  if (choice == _TestAccount.pastor) {
    session.setIntent(OnboardingIntent.registerChurch);
  }
  context.goNamed(OnbRoutes.basicProfile);
}

enum _TestAccount {
  newMember(
    Icons.person_add_alt_1_rounded,
    'New member',
    'Just signed up. No church record, so: find your church and ask to join.',
    'Neema',
    'Grace',
    'Mwakalinga',
  ),
  hasRecord(
    Icons.manage_search_rounded,
    'Member the church already registered',
    'Grace Anna Mollel: "Is this you?" finds her record. '
        'Boko date of birth: 14 Mar 1990.',
    'Grace',
    'Anna',
    'Mollel',
  ),
  pastor(
    Icons.person_pin_rounded,
    'Senior Pastor registering a church',
    'Signed up through "Registering your church?".',
    'Samuel',
    'Peter',
    'Lyimo',
  );

  const _TestAccount(
    this.icon,
    this.title,
    this.subtitle,
    this.first,
    this.middle,
    this.surname,
  );

  final IconData icon;
  final String title;
  final String subtitle;
  final String first;
  final String middle;
  final String surname;
}
