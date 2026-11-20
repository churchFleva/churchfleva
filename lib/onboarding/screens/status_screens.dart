import 'dart:async';

import 'package:flutter/material.dart';

import '/app/router.dart';
import '/routes/complete_profile_route.dart';
import '/routes/home_route.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_flow.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../vocabulary.dart';
import '../widgets/onboarding_ui.dart';

/// Partial link waiting for approval, then connected or not confirmed.
class LinkStatusScreen extends StatelessWidget {
  const LinkStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = OnboardingSession.instance;
    return _LiveStatus(
        child: ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final c = OnbColors.of(context);
        final record = session.claimedRecord;
        final church =
            record?.churchName ?? tr(context, 'your church', 'kanisa lako');
        final approver = record?.isChildRecord == true
            ? tr(context, 'Your parent or the church admin',
                'Mzazi wako au msimamizi wa kanisa')
            : tr(context, 'The church admin', 'Msimamizi wa kanisa');

        switch (session.linkStatus ?? RequestStatus.pending) {
          case RequestStatus.pending:
            return StatusView(
              icon: Icons.link_rounded,
              color: c.warn,
              title: tr(
                  context, 'Waiting for confirmation', 'Inasubiri uthibitisho'),
              body: tr(
                context,
                '$approver at $church will confirm it is you. Until then the '
                    "record's details stay hidden. We'll notify you.",
                '$approver wa $church atathibitisha kuwa ni wewe. Hadi hapo '
                    'taarifa za kumbukumbu zitabaki zimefichwa. Tutakujulisha.',
              ),
              details: [
                if (record != null && session.profile != null)
                  _SummaryCard(rows: [
                    (
                      tr(context, 'You entered', 'Uliandika'),
                      session.profile!.officialName
                    ),
                    (tr(context, 'Record', 'Kumbukumbu'), record.maskedName),
                    (tr(context, 'Church', 'Kanisa'), record.churchName),
                    (
                      tr(context, 'Check', 'Uhakiki'),
                      switch (record.check) {
                        ClaimCheck.dateOfBirth => tr(
                            context,
                            'Date of birth matched',
                            'Tarehe ya kuzaliwa imelingana'),
                        ClaimCheck.phoneLast4 => tr(
                            context,
                            'Phone digits matched',
                            'Tarakimu za simu zimelingana'),
                        ClaimCheck.none => tr(
                            context,
                            'No extra check possible',
                            'Hakuna uhakiki wa ziada'),
                      }
                    ),
                  ]),
                PreviewPanel(actions: {
                  'Approve': () =>
                      session.setLinkStatus(RequestStatus.approved),
                  'Decline': () =>
                      session.setLinkStatus(RequestStatus.declined),
                }),
              ],
              actions: [
                SecondaryButton(
                  icon: Icons.close_rounded,
                  label: tr(context, 'Cancel and continue as new member',
                      'Ghairi na uendelee kama mshirika mpya'),
                  onPressed: () => _continueAsNewMember(context),
                ),
              ],
            );
          case RequestStatus.approved:
            return StatusView(
              icon: Icons.verified_user_rounded,
              color: c.accent,
              title: tr(context, "You're connected!", 'Umeunganishwa!'),
              body: tr(
                context,
                'Your record at $church is now yours. Your membership, family '
                    'and history are all here.',
                'Kumbukumbu yako ya $church sasa ni yako. Ushirika, familia na '
                    'historia yako vyote vipo.',
              ),
              actions: [
                PrimaryButton(
                  icon: Icons.arrow_forward_rounded,
                  label:
                      tr(context, 'Review your profile', 'Pitia wasifu wako'),
                  onPressed: () async {
                    // The record already has a verified membership; carry
                    // its church into Complete profile.
                    if (!OnboardingRepository.instance.isSample) {
                      await session.sync();
                    } else {
                      final linked = session.claimedRecord;
                      final church = linked == null
                          ? null
                          : await OnboardingRepository.instance
                              .churchById(linked.churchId);
                      if (church != null) {
                        session.setMembership(church, RequestStatus.approved);
                      }
                    }
                    if (context.mounted) {
                      context.goNamed(CompleteProfileRoute.routeName);
                    }
                  },
                ),
              ],
            );
          case RequestStatus.declined:
            return StatusView(
              icon: Icons.person_off_rounded,
              color: c.danger,
              title: tr(context, "We couldn't confirm it's you",
                  'Hatukuweza kuthibitisha kuwa ni wewe'),
              body: tr(
                context,
                'You can continue as a new member. If the record really is '
                    'yours, your church admin can still connect it later.',
                'Unaweza kuendelea kama mshirika mpya. Ikiwa kumbukumbu ni yako '
                    'kweli, msimamizi wa kanisa bado anaweza kuiunganisha baadaye.',
              ),
              actions: [
                PrimaryButton(
                  label: tr(context, 'Continue as a new member',
                      'Endelea kama mshirika mpya'),
                  onPressed: () => _continueAsNewMember(context),
                ),
              ],
            );
        }
      },
    ));
  }
}

/// Join request: waiting, declined, or welcome.
class MembershipStatusScreen extends StatelessWidget {
  const MembershipStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = OnboardingSession.instance;
    return _LiveStatus(
        child: ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final c = OnbColors.of(context);
        final church = session.church;
        final name = church?.name ?? tr(context, 'your church', 'kanisa lako');

        switch (session.membershipStatus ?? RequestStatus.pending) {
          case RequestStatus.pending:
            return StatusView(
              icon: Icons.hourglass_top_rounded,
              color: c.warn,
              title: tr(context, 'Request sent', 'Ombi limetumwa'),
              body: tr(
                context,
                'A leader at $name will confirm you shortly. We will notify you '
                    'as soon as you are approved.',
                'Kiongozi wa $name atakuthibitisha hivi karibuni. Tutakujulisha '
                    'mara tu utakapoidhinishwa.',
              ),
              details: [
                if (church != null && !church.isVerified)
                  InfoBanner(
                    icon: Icons.hourglass_top_rounded,
                    color: c.warn,
                    text: tr(
                      context,
                      'This church is still awaiting verification. Your request '
                          'will be approved once it is verified.',
                      'Kanisa hili bado linasubiri uthibitisho. Ombi lako '
                          'litaidhinishwa likishathibitishwa.',
                    ),
                  ),
                PreviewPanel(actions: {
                  'Approve': () =>
                      session.setMembership(church!, RequestStatus.approved),
                  'Decline': () => session.setMembership(
                        church!,
                        RequestStatus.declined,
                        reason: 'We could not find you in our member register. '
                            'Please see the church office after the service.',
                      ),
                }),
              ],
              actions: [
                PrimaryButton(
                  icon: Icons.explore_outlined,
                  label: tr(context, 'Explore $name while you wait',
                      'Tembelea $name wakati unasubiri'),
                  onPressed: () {
                    session.setGuest(church: church);
                    context.goNamed(OnbRoutes.guestHome);
                  },
                ),
                SecondaryButton(
                  label: tr(context, 'Choose a different church',
                      'Chagua kanisa lingine'),
                  onPressed: () => context.goNamed(OnbRoutes.findChurch),
                ),
              ],
            );
          case RequestStatus.declined:
            return StatusView(
              icon: Icons.block_rounded,
              color: c.danger,
              title:
                  tr(context, 'Request not approved', 'Ombi halikuidhinishwa'),
              body: tr(
                context,
                '$name could not approve your request.',
                '$name haikuweza kuidhinisha ombi lako.',
              ),
              details: [
                if (session.declineReason != null)
                  _SummaryCard(rows: [
                    (tr(context, 'Reason', 'Sababu'), session.declineReason!),
                    if (church?.phone != null)
                      (
                        tr(context, 'Church phone', 'Simu ya kanisa'),
                        church!.phone!
                      ),
                  ]),
              ],
              actions: [
                PrimaryButton(
                  label: tr(
                      context, 'Try another church', 'Jaribu kanisa lingine'),
                  onPressed: () => context.goNamed(OnbRoutes.findChurch),
                ),
              ],
            );
          case RequestStatus.approved:
            return StatusView(
              icon: Icons.check_circle_outline_rounded,
              color: c.accent,
              title: tr(context, 'Welcome to the $name family!',
                  'Karibu katika familia ya $name!'),
              body: tr(
                context,
                'You are now a verified member. Finish your profile so your '
                    'church can place you in ${vocab.aOrAn(context, Term.cell)} '
                    'and know how you can serve.',
                'Sasa wewe ni mshirika aliyethibitishwa. Kamilisha wasifu wako ili '
                    'kanisa likuweke kwenye ${vocab.inSentence(context, Term.cell)} '
                    'na kujua unavyoweza kutumika.',
              ),
              details: [
                _Checklist(items: [
                  tr(context, 'Complete your profile', 'Kamilisha wasifu wako'),
                  tr(context, 'Join ${vocab.aOrAn(context, Term.cell)}',
                      'Jiunge na ${vocab.inSentence(context, Term.cell)}'),
                  tr(context, 'Follow your pastor', 'Mfuate mchungaji wako'),
                  tr(context, 'Attend your first event',
                      'Hudhuria tukio lako la kwanza'),
                ]),
              ],
              actions: [
                PrimaryButton(
                  icon: Icons.arrow_forward_rounded,
                  label: tr(context, 'Complete your profile',
                      'Kamilisha wasifu wako'),
                  onPressed: () =>
                      context.goNamed(CompleteProfileRoute.routeName),
                ),
                SecondaryButton(
                  label: tr(context, 'Later', 'Baadaye'),
                  onPressed: () => context.goNamed(HomeRoute.routeName),
                ),
              ],
            );
        }
      },
    ));
  }
}

/// A church someone asked to create: under review, verified, or rejected.
class ChurchStatusScreen extends StatelessWidget {
  const ChurchStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = OnboardingSession.instance;
    return _LiveStatus(
        child: ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final c = OnbColors.of(context);
        final draft = session.churchDraft;
        final name = (draft?.name.isNotEmpty ?? false)
            ? draft!.name
            : tr(context, 'Your church', 'Kanisa lako');

        switch (session.churchStatus ?? RequestStatus.pending) {
          case RequestStatus.pending:
            return StatusView(
              icon: Icons.fact_check_outlined,
              color: c.warn,
              title: tr(context, 'Church submitted', 'Kanisa limewasilishwa'),
              body: tr(
                context,
                '$name is waiting for verification, which usually takes 24 '
                    'to 48 hours. Set it up meanwhile; members can already '
                    'ask to join.',
                '$name linasubiri uthibitisho, ambao kwa kawaida huchukua saa '
                    '24 hadi 48. Liandae wakati huo; washirika wanaweza tayari '
                    'kuomba kujiunga.',
              ),
              details: [
                if (draft != null)
                  _SummaryCard(rows: [
                    (
                      tr(context, 'You are', 'Wewe ni'),
                      draft.isSeniorPastor
                          ? vocab.one(context, Term.seniorPastor)
                          : draft.applicantPosition.isEmpty
                              ? tr(
                                  context,
                                  'Authorised by the ${vocab.one(context, Term.seniorPastor)}',
                                  'Umeidhinishwa na ${vocab.one(context, Term.seniorPastor)}')
                              : draft.applicantPosition
                    ),
                    if (!draft.isSeniorPastor)
                      (
                        vocab.one(context, Term.seniorPastor),
                        '${draft.pastorFirstName} ${draft.pastorSurname} · ${draft.pastorPhone}'
                      ),
                    if (draft.address.isNotEmpty || draft.city.isNotEmpty)
                      (
                        tr(context, 'Location', 'Mahali'),
                        [draft.address, draft.city]
                            .where((p) => p.isNotEmpty)
                            .join(', ')
                      ),
                    if (draft.serviceTimes.isNotEmpty)
                      (
                        tr(context, 'Services', 'Ibada'),
                        draft.serviceTimes.join(', ')
                      ),
                    if (draft.cells.isNotEmpty || draft.departments.isNotEmpty)
                      (
                        tr(context, 'Set up', 'Imeandaliwa'),
                        tr(
                          context,
                          [
                            _count(
                                draft.cells.length,
                                vocab.inSentence(context, Term.cell),
                                vocab.inSentence(context, Term.cell,
                                    plural: true)),
                            _count(
                                draft.departments.length,
                                vocab.inSentence(context, Term.department),
                                vocab.inSentence(context, Term.department,
                                    plural: true)),
                            _count(
                                draft.groups.length,
                                vocab.inSentence(context, Term.group),
                                vocab.inSentence(context, Term.group,
                                    plural: true)),
                          ].join(' · '),
                          '${vocab.many(context, Term.cell)} ${draft.cells.length} · '
                              '${vocab.inSentence(context, Term.department, plural: true)} ${draft.departments.length} · '
                              '${vocab.inSentence(context, Term.group, plural: true)} ${draft.groups.length}',
                        )
                      ),
                  ]),
                if (draft != null && !draft.isSeniorPastor)
                  InfoBanner(
                    icon: Icons.sms_outlined,
                    text: tr(
                      context,
                      'We may contact the ${vocab.one(context, Term.seniorPastor)} '
                          'to confirm this request.',
                      'Tunaweza kuwasiliana na ${vocab.one(context, Term.seniorPastor)} '
                          'kuthibitisha ombi hili.',
                    ),
                  ),
                PreviewPanel(actions: {
                  'Verify church': () =>
                      session.setChurchDraft(draft!, RequestStatus.approved),
                  'Reject': () =>
                      session.setChurchDraft(draft!, RequestStatus.declined),
                }),
              ],
              actions: [
                PrimaryButton(
                  icon: Icons.tune_rounded,
                  label: draft?.isSetUp ?? false
                      ? tr(context, 'Edit church setup', 'Hariri maandalizi')
                      : tr(context, 'Set up your church', 'Andaa kanisa lako'),
                  onPressed: () => context.pushNamed(OnbRoutes.churchSetup),
                ),
                SecondaryButton(
                  icon: Icons.home_rounded,
                  label: tr(context, 'Go to home', 'Nenda nyumbani'),
                  onPressed: () => context.goNamed(HomeRoute.routeName),
                ),
              ],
            );
          case RequestStatus.approved:
            return StatusView(
              icon: Icons.verified_rounded,
              color: c.accent,
              title:
                  tr(context, '$name is verified!', '$name limethibitishwa!'),
              body: tr(
                context,
                'Your free trial has started. Approve the members who asked to '
                    'join, then finish your own profile.',
                'Kipindi chako cha majaribio bure kimeanza. Idhinisha washirika '
                    'walioomba kujiunga, kisha kamilisha wasifu wako.',
              ),
              actions: [
                PrimaryButton(
                  label: tr(context, 'Complete your profile',
                      'Kamilisha wasifu wako'),
                  onPressed: () =>
                      context.goNamed(CompleteProfileRoute.routeName),
                ),
              ],
            );
          case RequestStatus.declined:
            return StatusView(
              icon: Icons.report_gmailerrorred_rounded,
              color: c.danger,
              title: tr(
                  context, 'Church not verified', 'Kanisa halikuthibitishwa'),
              body: tr(
                context,
                'Your denomination could not verify $name. Check the details '
                    'and submit again, or contact your denomination office.',
                'Dhehebu lako halikuweza kuthibitisha $name. Hakiki taarifa na '
                    'uwasilishe tena, au wasiliana na ofisi ya dhehebu.',
              ),
              details: [
                if (session.serverState?.churchReason case final reason?)
                  _SummaryCard(
                      rows: [(tr(context, 'Reason', 'Sababu'), reason)]),
              ],
              actions: [
                PrimaryButton(
                  label: tr(context, 'Edit and resubmit',
                      'Hariri na uwasilishe tena'),
                  onPressed: () => context.goNamed(OnbRoutes.createChurch),
                ),
              ],
            );
        }
      },
    ));
  }
}

/// Ends a claim (or after a rejected one) and continues as a new member
/// with the names already typed.
Future<void> _continueAsNewMember(BuildContext context) async {
  final session = OnboardingSession.instance;
  final profile = session.profile;
  if (profile == null) {
    context.goNamed(OnbRoutes.basicProfile);
    return;
  }
  final saved = await runGuarded(context, () async {
    await OnboardingRepository.instance.createMyProfile(profile);
    return true;
  });
  if (saved != true || !context.mounted) return;
  session.setLinkStatus(RequestStatus.declined);
  context.goNamed(session.intent == OnboardingIntent.registerChurch
      ? OnbRoutes.createChurch
      : OnbRoutes.findChurch);
}

/// Keeps a status screen current: checks the server every 15 seconds and
/// whenever the app comes back to the foreground, so an approval shows up
/// without a restart. Does nothing on sample data.
class _LiveStatus extends StatefulWidget {
  const _LiveStatus({required this.child});

  final Widget child;

  @override
  State<_LiveStatus> createState() => _LiveStatusState();
}

class _LiveStatusState extends State<_LiveStatus> with WidgetsBindingObserver {
  Timer? _timer;

  bool get _live => !OnboardingRepository.instance.isSample;

  @override
  void initState() {
    super.initState();
    if (!_live) return;
    WidgetsBinding.instance.addObserver(this);
    OnboardingSession.instance.sync();
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => OnboardingSession.instance.sync(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) OnboardingSession.instance.sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(label,
                        style: TextStyle(color: c.muted, fontSize: 13)),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(items[i], style: TextStyle(color: c.text)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _count(int n, String one, String many) => '$n ${n == 1 ? one : many}';
