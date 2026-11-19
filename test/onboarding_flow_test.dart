import 'package:church_f_leva/onboarding/models.dart';
import 'package:church_f_leva/onboarding/onboarding_flow.dart';
import 'package:church_f_leva/onboarding/onboarding_routes.dart';
import 'package:church_f_leva/onboarding/onboarding_session.dart';
import 'package:church_f_leva/onboarding/supabase_onboarding_repository.dart';
import 'package:church_f_leva/routes/home_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const profile = BasicProfile(
    firstName: 'Neema',
    middleName: 'Grace',
    surname: 'Mwakalinga',
    gender: Gender.female,
  );
  const church = Church(
    id: 'c',
    domainId: 'd',
    unitId: 'u',
    unitName: 'Dar es Salaam',
    name: 'KLPT Boko',
    code: 'KLPT-BOKO',
    city: '',
    address: '',
    latitude: 0,
    longitude: 0,
    seniorPastor: '',
    memberCount: 0,
    serviceTimes: [],
    countryCode: 'TZ',
  );
  const join = OnboardingIntent.joinChurch;

  group('nextOnboardingRoute', () {
    test('no record yet: basic profile', () {
      expect(nextOnboardingRoute(const OnboardingState(), join),
          OnbRoutes.basicProfile);
    });

    test('a claim waiting or rejected: link status', () {
      expect(
        nextOnboardingRoute(
            const OnboardingState(linkStatus: RequestStatus.pending), join),
        OnbRoutes.linkStatus,
      );
      expect(
        nextOnboardingRoute(
            const OnboardingState(linkStatus: RequestStatus.declined), join),
        OnbRoutes.linkStatus,
      );
    });

    test('profile but no church: find or register', () {
      const state = OnboardingState(personId: 'p', profile: profile);
      expect(nextOnboardingRoute(state, join), OnbRoutes.findChurch);
      expect(nextOnboardingRoute(state, OnboardingIntent.registerChurch),
          OnbRoutes.createChurch);
    });

    test('join request pending or declined: membership status', () {
      for (final status in [RequestStatus.pending, RequestStatus.declined]) {
        expect(
          nextOnboardingRoute(
            OnboardingState(
                personId: 'p', church: church, membershipStatus: status),
            join,
          ),
          OnbRoutes.membership,
        );
      }
    });

    test('a church under review: church status', () {
      expect(
        nextOnboardingRoute(
          const OnboardingState(
            personId: 'p',
            church: church,
            membershipStatus: RequestStatus.pending,
            submittedChurch: church,
            churchStatus: RequestStatus.pending,
          ),
          join,
        ),
        OnbRoutes.churchStatus,
      );
    });

    test('verified member: home, even with the profile unfinished', () {
      expect(
        nextOnboardingRoute(
          const OnboardingState(
            personId: 'p',
            church: church,
            membershipStatus: RequestStatus.approved,
          ),
          join,
        ),
        HomeRoute.routeName,
      );
    });
  });

  test('church JSON from the server', () {
    final c = SupabaseOnboardingRepository.churchFromJson({
      'id': 'c1',
      'domain_id': 'd1',
      'unit_id': null,
      'unit_name': null,
      'name': 'KLPT Tegeta',
      'code': 'KLPT-TEGE',
      'latitude': null,
      'longitude': null,
      'member_count': 3,
      'service_times': ['Sunday 09:00'],
      'is_verified': false,
      'allow_guest': true,
      'cells': [
        {'id': 'x', 'name': 'Tegeta A'}
      ],
      'groups': null,
    });
    expect(c.hasLocation, isFalse);
    expect(c.unitId, '');
    expect(c.cells.single.name, 'Tegeta A');
    expect(c.groups, isEmpty);
    expect(c.serviceTimes, ['Sunday 09:00']);
    expect(c.isVerified, isFalse);
  });

  test('a dedicated build finds its domain by slug', () {
    const d = Domain(
      id: '00000000-0000-4000-a000-000000000001',
      slug: 'klpt',
      name: 'Kanisa la Pentekoste Tanzania',
      shortName: 'KLPT',
      description: '',
      filterLevelLabel: 'Province',
      filterLevelLabelSw: 'Jimbo',
      churchLevelLabel: 'Church',
      churchLevelLabelSw: 'Kanisa',
    );
    expect(d.matches('klpt'), isTrue);
    expect(d.matches(d.id), isTrue);
    expect(d.matches('tag'), isFalse);
    expect(d.matches(null), isFalse);
  });
}
