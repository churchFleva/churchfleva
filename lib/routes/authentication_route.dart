import 'package:flutter/material.dart';

import '/app/config.dart';
import '/app/theme.dart';
import '/widgets/authentication.dart';

class AuthenticationRoute extends StatelessWidget {
  const AuthenticationRoute({super.key});

  static const String routeName = 'Authentication';
  static const String routePath = '/authentication';

  @override
  Widget build(BuildContext context) {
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
            onSigninSuccess: (accessToken, refreshToken, expiresAt, expiresIn,
                userId) async {},
            onSignupSuccess: (accessToken, refreshToken, expiresAt, expiresIn,
                userId, phone, email, username, authProvider) async {},
            onGoogleSignInSuccess: (accessToken, refreshToken, userId, email,
                displayName, expiresIn, expiresAt) async {},
            onGuestContinue: () async {},
            onEnglish: () async {},
            onKiswahili: () async {},
            onDarkMode: () async {},
            onLightMode: () async {},
            onClickTermsAndCondition: () async {},
          ),
        ),
      ),
    );
  }
}
