import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '/app/router.dart';
import '/app/theme.dart';
import '/backend/supabase.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/onboarding_session.dart';
import '/routes/home_route.dart';
import '/widgets/complete_profile.dart';

/// The full five-step profile, shown after the church approves the member
/// (docs/onboarding.md). The Church step lists the joined church's own
/// cells, groups and departments, and the names come from the basic profile.
class CompleteProfileRoute extends StatefulWidget {
  const CompleteProfileRoute({super.key});

  static const String routeName = 'completeProfile';
  static const String routePath = '/completeProfile';

  @override
  State<CompleteProfileRoute> createState() => _CompleteProfileRouteState();
}

class _CompleteProfileRouteState extends State<CompleteProfileRoute> {
  late final Future<List<ChurchOption>> _families = _loadFamilies();

  /// The church's own options. With [real] an empty list stays empty;
  /// otherwise (design preview) the widget shows its sample options.
  static String? _optionsJson(List<ChurchOption>? options,
          {bool real = false}) =>
      (options == null || options.isEmpty) && !real
          ? null
          : jsonEncode([for (final o in options ?? const []) o.toJson()]);

  /// Families already at the church, for "join a family". Best effort.
  Future<List<ChurchOption>> _loadFamilies() async {
    final session = OnboardingSession.instance;
    if (OnboardingRepository.instance.isSample) return const [];
    if (session.serverState == null) await session.sync();
    final church = session.church;
    if (church == null) return const [];
    try {
      return await OnboardingRepository.instance.churchFamilies(church.id);
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = OnboardingSession.instance;
    // Saved to the backend only for a real sign-in; the design preview
    // runs on sample data and saves nothing.
    final userId = OnboardingRepository.instance.isSample
        ? null
        : Supabase.instance.client.auth.currentUser?.id;
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.of(context).primaryBackground,
        body: FutureBuilder<List<ChurchOption>>(
          future: _families,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final church = session.church;
            final profile = session.profile;
            final families = snapshot.data ?? const [];
            final real = userId != null;
            return SizedBox.expand(
              child: CompleteProfile(
                width: double.infinity,
                height: double.infinity,
                userId: userId,
                churchId: church?.id,
                churchName: church?.name.toUpperCase() ?? '',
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
                initialDobPrivacy: profile?.dateOfBirthPrivacy.code,
                initialPhotoBytes: profile?.photoBytes == null
                    ? null
                    : Uint8List.fromList(profile!.photoBytes!),
                cellOptionsJson: _optionsJson(church?.cells, real: real),
                groupOptionsJson: _optionsJson(church?.groups, real: real),
                departmentOptionsJson:
                    _optionsJson(church?.departments, real: real),
                // Real families of the church; the sample list only in the
                // design preview.
                familyOptionsJson: _optionsJson(families, real: real),
                lockAuthEmail: true,
                lockAuthPhone: true,
                onCompleted: () async {
                  await session.sync();
                  if (context.mounted) context.goNamed(HomeRoute.routeName);
                },
                onSaveExit: () async => context.goNamed(HomeRoute.routeName),
              ),
            );
          },
        ),
      ),
    );
  }
}
