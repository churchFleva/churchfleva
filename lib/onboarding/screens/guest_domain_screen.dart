import 'package:flutter/material.dart';

import '/app/edition.dart';
import '/app/router.dart';
import '/routes/authentication_route.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../widgets/onboarding_ui.dart';

/// Guest step 1: pick a denomination that allows guests. Skipped
/// automatically when only one does. See docs/onboarding.md, Scenario 1.
class GuestDomainScreen extends StatefulWidget {
  const GuestDomainScreen({super.key});

  @override
  State<GuestDomainScreen> createState() => _GuestDomainScreenState();
}

class _GuestDomainScreenState extends State<GuestDomainScreen> {
  List<Domain>? _domains;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await OnboardingRepository.instance.domains(guestOnly: true);
    if (!mounted) return;
    // A dedicated app has its denomination fixed by the build.
    final edition = AppEdition.current;
    final fixed = edition.isDedicated
        ? list.where((d) => d.id == edition.domainId).firstOrNull
        : (list.length == 1 ? list.first : null);
    if (fixed != null) {
      _choose(fixed, replace: true);
      return;
    }
    setState(() => _domains = list);
  }

  void _choose(Domain domain, {bool replace = false}) {
    OnboardingSession.instance.setGuest(domain: domain);
    if (replace) {
      context.goNamed(OnbRoutes.guestChurch);
    } else {
      context.pushNamed(OnbRoutes.guestChurch);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final list = _domains;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      icon: Icons.explore_outlined,
      title: tr(context, 'Browse as a guest', 'Tembelea kama mgeni'),
      subtitle: tr(
        context,
        'Choose a denomination, then a church, to see its sermons, Word of the '
            'Day and events. No account needed.',
        'Chagua dhehebu, kisha kanisa, uone mahubiri, Neno la Siku na matukio '
            'yake. Huhitaji akaunti.',
      ),
      bottom: SecondaryButton(
        icon: Icons.person_add_alt_1_rounded,
        label: tr(
            context, 'Create an account instead', 'Fungua akaunti badala yake'),
        onPressed: () => context.goNamed(AuthenticationRoute.routeName),
      ),
      children: [
        if (list == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          for (final domain in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => _choose(domain),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            domain.shortName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                domain.name,
                                style: TextStyle(
                                  color: c.text,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                domain.description,
                                style: TextStyle(color: c.muted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: c.muted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
