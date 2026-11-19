import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '/app/router.dart';
import '/app/theme.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_session.dart';
import '/routes/home_route.dart';
import '/widgets/complete_profile.dart';

/// The full five-step profile, shown after the church approves the member
/// (docs/onboarding.md). The Church step lists the joined church's own
/// cells, groups and departments, and the names come from the basic profile.
class CompleteProfileRoute extends StatelessWidget {
  const CompleteProfileRoute({super.key});

  static const String routeName = 'completeProfile';
  static const String routePath = '/completeProfile';

  static String? _optionsJson(List<ChurchOption>? options) =>
      options == null || options.isEmpty
          ? null
          : jsonEncode([for (final o in options) o.toJson()]);

  @override
  Widget build(BuildContext context) {
    final session = OnboardingSession.instance;
    final church = session.church;
    final profile = session.profile;
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: SizedBox.expand(
          child: CompleteProfile(
            width: double.infinity,
            height: double.infinity,
            churchName: church?.name.toUpperCase() ?? 'KLPT BETHELEHEMU BOKO',
            initialFirstName: profile?.firstName,
            initialMiddleName: profile?.middleName,
            initialLastName: profile?.surname,
            initialGenderId: profile?.gender.name,
            initialDateOfBirth: profile?.dateOfBirth,
            initialAgeGroupId: switch (profile?.ageGroup) {
              AgeGroup.child => 'child',
              AgeGroup.youth => 'young-adult',
              AgeGroup.adult => 'adult',
              AgeGroup.elder => 'senior',
              null => null,
            },
            initialDobPrivacy: profile?.dateOfBirthPrivacy.name,
            initialPhotoBytes: profile?.photoBytes == null
                ? null
                : Uint8List.fromList(profile!.photoBytes!),
            cellOptionsJson: _optionsJson(church?.cells),
            groupOptionsJson: _optionsJson(church?.groups),
            departmentOptionsJson: _optionsJson(church?.departments),
            lockAuthEmail: true,
            lockAuthPhone: true,
            onCompleted: () async => context.goNamed(HomeRoute.routeName),
            onSaveExit: () async => context.goNamed(HomeRoute.routeName),
          ),
        ),
      ),
    );
  }
}
