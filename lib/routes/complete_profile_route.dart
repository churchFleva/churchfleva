import 'package:flutter/material.dart';

import '/app/router.dart';
import '/app/theme.dart';
import '/routes/home_route.dart';
import '/widgets/complete_profile.dart';

class CompleteProfileRoute extends StatelessWidget {
  const CompleteProfileRoute({super.key});

  static const String routeName = 'completeProfile';
  static const String routePath = '/completeProfile';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: SizedBox.expand(
          child: CompleteProfile(
            width: double.infinity,
            height: double.infinity,
            churchName: 'KLPT BETHELEHEMU BOKO',
            lockAuthEmail: true,
            lockAuthPhone: true,
            onCompleted: () async {},
            onSaveExit: () async {
              context.pushNamed(HomeRoute.routeName);
            },
          ),
        ),
      ),
    );
  }
}
