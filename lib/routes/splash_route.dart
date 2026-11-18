import 'package:flutter/material.dart';

import '/app/config.dart';
import '/app/router.dart';
import '/app/theme.dart';
import '/routes/authentication_route.dart';
import '/widgets/on_splash_screen.dart';

class SplashRoute extends StatelessWidget {
  const SplashRoute({super.key});

  static const String routeName = 'onsplash';
  static const String routePath = '/onsplash';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: OnSplashScreen(
          width: double.infinity,
          height: double.infinity,
          logoDarkMode: AppImages.splashLogo,
          logoWhiteMode: AppImages.splashLogo,
          churchName: 'KLPT',
          tagline: 'Kwa umoja na pamoja Tutatenda makuu',
          onloads: () async {
            await Future.delayed(const Duration(milliseconds: 500));
            if (!context.mounted) return;
            // Splash only shows when signed out (see router.dart).
            context.goNamed(AuthenticationRoute.routeName);
          },
        ),
      ),
    );
  }
}
