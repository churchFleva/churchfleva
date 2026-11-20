import 'package:flutter/material.dart';

import '/app/app.dart';
import '/app/edition.dart';
import '/admin/admin_repository.dart';
import '/admin/admin_screens.dart';
import '/app/router.dart';
import '/modules/church_modules_screen.dart';
import '/modules/organisation_modules_screen.dart';
import '/routes/authentication_route.dart';
import '/routes/complete_profile_route.dart';
import '../models.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../sample_onboarding_repository.dart';
import '../widgets/onboarding_ui.dart';

/// Starts any onboarding scenario with sample data, for design review.
/// Reached at /onboarding. Not linked from the app itself.
class FlowPreviewScreen extends StatelessWidget {
  const FlowPreviewScreen({super.key});

  static final _churches = SampleOnboardingRepository();

  Future<Church> _boko() async => (await _churches.churchByCode('KLPT-BOKO'))!;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final s = OnboardingSession.instance;

    void start(String route, [void Function()? setup]) {
      OnboardingRepository.useSampleData();
      s.reset();
      setup?.call();
      context.pushNamed(route);
    }

    Future<void> startWithChurch(
      String route,
      RequestStatus status, {
      String? reason,
    }) async {
      OnboardingRepository.useSampleData();
      s.reset();
      s.setMembership(await _boko(), status, reason: reason);
      if (context.mounted) context.pushNamed(route);
    }

    final sections = <(String, List<_Scenario>)>[
      (
        'Sign in and sign up',
        [
          _Scenario(
            Icons.login_rounded,
            'Sign-in screens',
            'Language, sign in, create account, Google and Apple.',
            () => context.pushNamed(AuthenticationRoute.routeName),
          ),
        ]
      ),
      (
        'New member with a smartphone (Scenario 2)',
        [
          _Scenario(
            Icons.person_add_alt_1_rounded,
            'Start as a new member',
            'Basic profile, then Find your church, Ask to join.',
            () => start(OnbRoutes.basicProfile),
          ),
          _Scenario(
            Icons.hourglass_top_rounded,
            'Waiting for approval',
            'After asking to join KLPT Bethelehemu Boko.',
            () => startWithChurch(OnbRoutes.membership, RequestStatus.pending),
          ),
          _Scenario(
            Icons.check_circle_outline_rounded,
            'Approved: welcome',
            'Then Complete profile with the church\'s own cells.',
            () => startWithChurch(OnbRoutes.membership, RequestStatus.approved),
          ),
          _Scenario(
            Icons.block_rounded,
            'Declined',
            'With the reason and "Try another church".',
            () => startWithChurch(
              OnbRoutes.membership,
              RequestStatus.declined,
              reason: 'We could not find you in our member register. '
                  'Please see the church office after the service.',
            ),
          ),
        ]
      ),
      (
        'A record gets its own login (Scenario 5 and 6)',
        [
          _Scenario(
            Icons.manage_search_rounded,
            'Adult registered by the church',
            'Names "Grace Anna Mollel": two matches. Boko answer: 14 Mar 1990.',
            () => start(
              OnbRoutes.basicProfile,
              () => s.setProfile(const BasicProfile(
                firstName: 'Grace',
                middleName: 'Anna',
                surname: 'Mollel',
                gender: Gender.female,
                ageGroup: AgeGroup.adult,
              )),
            ),
          ),
          _Scenario(
            Icons.child_care_rounded,
            'Child added by a parent gets a phone',
            'Names "Baraka John Mwakalinga". Answer: 2 Aug 2011.',
            () => start(
              OnbRoutes.basicProfile,
              () => s.setProfile(const BasicProfile(
                firstName: 'Baraka',
                middleName: 'John',
                surname: 'Mwakalinga',
                gender: Gender.male,
                ageGroup: AgeGroup.youth,
              )),
            ),
          ),
          _Scenario(
            Icons.phone_android_rounded,
            'Record with a phone only',
            'Names "Joseph Peter Kimaro". Answer: last digits 5678.',
            () => start(
              OnbRoutes.basicProfile,
              () => s.setProfile(const BasicProfile(
                firstName: 'Joseph',
                middleName: 'Peter',
                surname: 'Kimaro',
                gender: Gender.male,
                ageGroup: AgeGroup.adult,
              )),
            ),
          ),
        ]
      ),
      (
        'Creating a church (Scenario 3)',
        [
          _Scenario(
            Icons.how_to_reg_rounded,
            'Senior Pastor starting from sign-up',
            '"Registering your church?" on sign-in: basic profile, then '
                'straight to registering the church.',
            () => start(
              OnbRoutes.basicProfile,
              () => s.setIntent(OnboardingIntent.registerChurch),
            ),
          ),
          _Scenario(
            Icons.person_pin_rounded,
            'As the Senior Pastor',
            'Church details, review, submitted, verified.',
            () => start(
              OnbRoutes.createChurch,
              () => s.setChurchDraft(
                  ChurchDraft(isSeniorPastor: true), RequestStatus.pending),
            ),
          ),
          _Scenario(
            Icons.support_agent_rounded,
            'On behalf of the Senior Pastor',
            "Adds the pastor's names and phone step.",
            () => start(
              OnbRoutes.createChurch,
              () => s.setChurchDraft(
                  ChurchDraft(isSeniorPastor: false), RequestStatus.pending),
            ),
          ),
        ]
      ),
      (
        'Guest (Scenario 1)',
        [
          _Scenario(
            Icons.explore_outlined,
            'Browse as a guest',
            'A list of churches that welcome guests, filtered by location and '
                'denomination, or on a map.',
            () => start(OnbRoutes.guestDomain),
          ),
        ]
      ),
      (
        'After approval',
        [
          _Scenario(
            Icons.assignment_ind_outlined,
            'Complete profile',
            "The 5 steps, using KLPT Bethelehemu Boko's cells and groups.",
            () async {
              OnboardingRepository.useSampleData();
              s.reset();
              s.setMembership(await _boko(), RequestStatus.approved);
              if (context.mounted) {
                context.pushNamed(CompleteProfileRoute.routeName);
              }
            },
          ),
        ]
      ),
      (
        'Church freedom (docs/modules.md)',
        [
          _Scenario(
            Icons.admin_panel_settings_outlined,
            'Admin hub',
            'Everything an admin looks after: modules, churches to verify, '
                'organisation settings and the ChurchFleva team.',
            () async {
              OnboardingRepository.useSampleData();
              SampleAdminRepository.shared.reset();
              s.reset();
              s.setMembership(await _boko(), RequestStatus.approved);
              if (context.mounted) context.pushNamed(AdminHubScreen.routeName);
            },
          ),
          _Scenario(
            Icons.tune_rounded,
            'Church admin: modules',
            'Switch modules for the church; KLPT has locked the Forum, so ask '
                'to unlock it, or ask for something new.',
            () async {
              OnboardingRepository.useSampleData();
              s.reset();
              s.setMembership(await _boko(), RequestStatus.approved);
              if (context.mounted) {
                context.pushNamed(ChurchModulesScreen.routeName);
              }
            },
          ),
          _Scenario(
            Icons.account_tree_outlined,
            'Denomination admin: modules for all churches',
            'Defaults and rules per module, what churches may change, and '
                'requests from churches.',
            () async {
              OnboardingRepository.useSampleData();
              s.reset();
              s.setMembership(await _boko(), RequestStatus.approved);
              if (context.mounted) {
                context.pushNamed(OrganisationModulesScreen.routeName);
              }
            },
          ),
        ]
      ),
    ];

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                Text(
                  'Onboarding preview',
                  style: TextStyle(
                    color: c.text,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Every path from docs/onboarding.md, with sample data. '
                  'Nothing is sent to Supabase.',
                  style: TextStyle(color: c.muted, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('Language', style: TextStyle(color: c.muted)),
                    const SizedBox(width: 10),
                    ChoiceChips<String>(
                      options: const ['en', 'sw'],
                      selected:
                          Localizations.localeOf(context).languageCode == 'sw'
                              ? 'sw'
                              : 'en',
                      labelOf: (code) => code == 'sw' ? 'Kiswahili' : 'English',
                      onSelected: (code) => setAppLanguage(context, code),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                StatefulBuilder(
                  builder: (context, setLocal) {
                    final dedicated = AppEdition.current.isDedicated;
                    return Row(
                      children: [
                        Text('Edition', style: TextStyle(color: c.muted)),
                        const SizedBox(width: 18),
                        Expanded(
                          child: ChoiceChips<bool>(
                            options: const [false, true],
                            selected: dedicated,
                            labelOf: (d) => d ? 'Dedicated: KLPT' : 'Shared',
                            onSelected: (d) => setLocal(() {
                              AppEdition.overrideForPreview(
                                d ? EditionType.dedicated : EditionType.shared,
                                domainId: d ? 'klpt' : null,
                              );
                            }),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  'Set by the developer at build time (EDITION, DOMAIN_ID). '
                  'Dedicated never asks for the denomination.',
                  style: TextStyle(color: c.muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                for (final (title, scenarios) in sections) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        color: c.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  for (final scenario in scenarios) _ScenarioTile(scenario),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Scenario {
  const _Scenario(this.icon, this.title, this.body, this.onTap);

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
}

class _ScenarioTile extends StatelessWidget {
  const _ScenarioTile(this.scenario);

  final _Scenario scenario;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: scenario.onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.line),
            ),
            child: Row(
              children: [
                Icon(scenario.icon, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scenario.title,
                        style: TextStyle(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        scenario.body,
                        style: TextStyle(color: c.muted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.play_arrow_rounded, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
