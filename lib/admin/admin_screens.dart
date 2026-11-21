import 'package:flutter/material.dart';

import '/app/router.dart';
import '/backend/supabase.dart';
import '/modules/church_modules_screen.dart';
import '/modules/modules.dart';
import '/modules/organisation_modules_screen.dart';
import '/onboarding/l10n.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import '/routes/authentication_route.dart';
import 'admin_repository.dart';
import 'church_people_screen.dart';
import '/leadership/leadership_screens.dart';
import '/teams/team_screens.dart';
import '/members/household_screens.dart';
import '/structure/structure_screens.dart';
import '/committees/committee_screens.dart';
import '/members/member_screens.dart';
import '/members/members_repository.dart';

/// Home → Admin panel: what this person may manage (docs/modules.md, "Admin
/// tools"). Church admins see their church's modules; organisation admins
/// verify their own churches and set their churches' settings; the
/// ChurchFleva team verifies new organisations, appoints organisations'
/// first admins, and handles module requests and special modules.
///
/// The ChurchFleva team belongs to no church, so for them this is home:
/// there is nothing to go back to, and they sign out from here.
class AdminHubScreen extends StatefulWidget {
  const AdminHubScreen({super.key});

  static const routeName = 'admin';
  static const routePath = '/admin';

  @override
  State<AdminHubScreen> createState() => _AdminHubScreenState();
}

class _AdminHubScreenState extends State<AdminHubScreen> {
  AdminRoles? _roles;
  int? _toVerify;
  int? _peopleWaiting;
  int? _transfersWaiting;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = AdminRepository.instance;
    final roles = await runGuarded(context, repo.roles);
    if (!mounted || roles == null) return;
    setState(() => _roles = roles);
    if (roles.verifies) {
      final pending = await runGuarded(context, repo.pendingChurches);
      if (mounted) setState(() => _toVerify = pending?.length);
    }
    if (roles.organisations.isNotEmpty && mounted) {
      final t = await runGuarded(
          context,
          () => MembersRepository.instance
              .organisationTransfers(roles.organisations.first.$1));
      if (mounted)
        setState(() =>
            _transfersWaiting = t == null ? null : t.$1.length + t.$2.length);
    }
    final church = OnboardingSession.instance.church?.id ??
        (roles.churchIds.isEmpty ? null : roles.churchIds.first);
    if (church != null && mounted) {
      final people = await runGuarded(context, () => repo.churchPeople(church));
      if (mounted) setState(() => _peopleWaiting = people?.waiting);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = _roles;
    final session = OnboardingSession.instance;
    final ownChurch = session.serverState?.isChurchAdmin == true ||
        (roles?.churchIds.isNotEmpty ?? false);
    final isHome = !context.canPop();
    return OnboardingScaffold(
      onBack: isHome ? null : () => context.safePop(),
      headerTrailing: isHome
          ? TextButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(tr(context, 'Sign out', 'Toka')),
            )
          : null,
      title: roles?.staff == true
          ? tr(context, 'ChurchFleva admin', 'Usimamizi wa ChurchFleva')
          : tr(context, 'Admin', 'Usimamizi'),
      subtitle: tr(context, 'What you look after.', 'Unachosimamia.'),
      children: [
        if (roles == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if (ownChurch)
            _HubRow(
              icon: Icons.tune_rounded,
              title: tr(context, 'What your church uses',
                  'Kanisa lako linatumia nini'),
              subtitle: session.church?.name ?? '',
              onTap: () => context.pushNamed(ChurchModulesScreen.routeName),
            ),
          if (ownChurch)
            _HubRow(
              icon: Icons.groups_outlined,
              title: tr(context, 'People', 'Watu'),
              subtitle: _peopleWaiting == null || _peopleWaiting == 0
                  ? tr(context, 'Members, requests to join and admins',
                      'Washirika, maombi ya kujiunga na wasimamizi')
                  : tr(context, '$_peopleWaiting waiting',
                      '$_peopleWaiting wanasubiri'),
              badge: _peopleWaiting ?? 0,
              onTap: () async {
                await context.pushNamed(ChurchPeopleScreen.routeName);
                _load();
              },
            ),
          if (ownChurch)
            _HubRow(
              icon: Icons.groups_2_outlined,
              title: tr(context, 'Committees', 'Kamati'),
              subtitle: tr(context, 'Officers, members and their history',
                  'Viongozi, wajumbe na historia yao'),
              onTap: () => context.pushNamed(CommitteesScreen.routeName),
            ),
          if (ownChurch)
            _HubRow(
              icon: Icons.family_restroom_rounded,
              title: tr(context, 'Households', 'Familia'),
              subtitle: tr(context, 'Families, their heads and relatives',
                  'Familia, wakuu wake na ndugu'),
              onTap: () => context.pushNamed(HouseholdsScreen.routeName),
            ),
          if (roles.verifies)
            _HubRow(
              icon: Icons.verified_outlined,
              title: roles.organisations.isEmpty
                  ? tr(context, 'New churches and ministries',
                      'Makanisa na huduma mpya')
                  : tr(context, 'Churches to verify',
                      'Makanisa ya kuthibitisha'),
              subtitle: _toVerify == null
                  ? ''
                  : _toVerify == 0
                      ? tr(context, 'None waiting', 'Hakuna yanayosubiri')
                      : tr(context, '$_toVerify waiting',
                          '$_toVerify yanasubiri'),
              badge: _toVerify ?? 0,
              onTap: () async {
                await context.pushNamed(VerifyChurchesScreen.routeName);
                _load();
              },
            ),
          if (ownChurch)
            _HubRow(
              icon: Icons.diversity_3_outlined,
              title: tr(context, 'Teams', 'Timu'),
              subtitle: tr(context, 'Departments, groups and cells',
                  'Idara, vikundi na seli'),
              onTap: () => context.pushNamed(TeamsScreen.routeName),
            ),
          for (final (id, name) in roles.organisations)
            _HubRow(
              icon: Icons.swap_horiz_rounded,
              title: tr(context, 'Transfers needing $name',
                  'Uhamisho unaosubiri $name'),
              subtitle: (_transfersWaiting ?? 0) == 0
                  ? tr(context, 'Overdue and declined transfers',
                      'Uhamisho uliochelewa na uliokataliwa')
                  : tr(context, '$_transfersWaiting need you',
                      '$_transfersWaiting zinakusubiri'),
              badge: _transfersWaiting ?? 0,
              onTap: () async {
                await context.pushNamed(OrganisationTransfersScreen.routeName,
                    queryParameters: {'domain': id, 'name': name});
                _load();
              },
            ),
          for (final (id, name) in roles.organisations)
            _HubRow(
              icon: Icons.lan_outlined,
              title: tr(context, '$name structure', 'Muundo wa $name'),
              subtitle: tr(context, 'Levels, units, and where each church sits',
                  'Ngazi, vitengo, na mahali kila kanisa lilipo'),
              onTap: () => context.pushNamed(StructureScreen.routeName,
                  queryParameters: {'domain': id, 'name': name}),
            ),
          for (final (id, name, domain) in roles.units)
            _HubRow(
              icon: Icons.lan_outlined,
              title: name,
              subtitle: tr(context, 'Its units and churches',
                  'Vitengo na makanisa yake'),
              onTap: () => context.pushNamed(StructureScreen.routeName,
                  queryParameters: {'domain': domain, 'unit': id}),
            ),
          for (final (id, name) in roles.organisations)
            _HubRow(
              icon: Icons.hub_outlined,
              title: tr(context, '$name teams and ministries',
                  'Timu na huduma za $name'),
              subtitle: tr(context, 'Departments and groups at every level',
                  'Idara na vikundi katika kila ngazi'),
              onTap: () => context.pushNamed(TeamsScreen.routeName,
                  queryParameters: {'domain': id}),
            ),
          for (final (id, name) in roles.organisations)
            _HubRow(
              icon: Icons.account_tree_outlined,
              title: tr(context, 'Settings for all $name churches',
                  'Mipangilio ya makanisa yote ya $name'),
              subtitle: tr(context, 'Modules, rules and requests',
                  'Huduma, kanuni na maombi'),
              onTap: () => context.pushNamed(
                OrganisationModulesScreen.routeName,
                queryParameters: {'domain': id, 'name': name},
              ),
            ),
          if (ownChurch)
            _HubRow(
              icon: Icons.badge_outlined,
              title: tr(context, 'Leadership', 'Uongozi'),
              subtitle: tr(
                  context,
                  'Pastors, elders, officers and team leaders',
                  'Wachungaji, wazee, maafisa na viongozi wa timu'),
              onTap: () => context.pushNamed(LeadershipScreen.routeName),
            ),
          for (final (id, name) in roles.organisations)
            _HubRow(
              icon: Icons.account_tree_outlined,
              title: tr(context, '$name leadership', 'Uongozi wa $name'),
              subtitle: tr(
                  context,
                  'Bishops, officers and titles at every level',
                  'Maaskofu, maafisa na vyeo katika kila ngazi'),
              onTap: () => context.pushNamed(LeadershipScreen.routeName,
                  queryParameters: {'domain': id}),
            ),
          for (final (id, name) in roles.organisations)
            _HubRow(
              icon: Icons.manage_accounts_outlined,
              title: tr(context, '$name admins', 'Wasimamizi wa $name'),
              subtitle: tr(context, 'Who manages $name', 'Wanaosimamia $name'),
              onTap: () => context.pushNamed(
                OrganisationAdminsScreen.routeName,
                queryParameters: {'domain': id, 'name': name},
              ),
            ),
          if (roles.platform)
            _HubRow(
              icon: Icons.domain_rounded,
              title: tr(context, 'Organisations', 'Mashirika'),
              subtitle: tr(context, 'Their admins, and who has none yet',
                  'Wasimamizi wao, na wasio na msimamizi bado'),
              onTap: () => context.pushNamed(OrganisationsScreen.routeName),
            ),
          if (roles.platform)
            _HubRow(
              icon: Icons.support_agent_rounded,
              title: tr(context, 'ChurchFleva team', 'Timu ya ChurchFleva'),
              subtitle: tr(context, 'Module requests and special modules',
                  'Maombi ya huduma na huduma maalum'),
              onTap: () => context.pushNamed(TeamScreen.routeName),
            ),
          if (!roles.any && !ownChurch)
            InfoBanner(
              text: tr(context, 'You have no admin roles yet.',
                  'Bado huna jukumu la usimamizi.'),
            ),
        ],
      ],
    );
  }
}

extension on _AdminHubScreenState {
  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}
    OnboardingSession.instance.reset();
    if (mounted) context.goNamed(AuthenticationRoute.routeName);
  }
}

class _HubRow extends StatelessWidget {
  const _HubRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration:
            BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: c.isDark ? 0.2 : 0.09),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 21, color: c.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: c.text,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        style: TextStyle(color: c.muted, fontSize: 13)),
                ],
              ),
            ),
            if (badge > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: c.warn,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text('$badge',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

/// Asks for an optional reason when declining. Null when cancelled.
Future<(bool, String?)?> confirmDecline(BuildContext context, String what) =>
    showDialog<(bool, String?)>(
      context: context,
      builder: (_) => _DeclineDialog(what: what),
    );

/// Owns its text field, so it is disposed only when the dialog has gone.
class _DeclineDialog extends StatefulWidget {
  const _DeclineDialog({required this.what});

  final String what;

  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(
            tr(context, 'Decline ${widget.what}?', 'Kataa ${widget.what}?')),
        content: TextField(
          controller: _reason,
          maxLines: 2,
          decoration: InputDecoration(
            labelText:
                tr(context, 'Reason (they will see it)', 'Sababu (wataiona)'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr(context, 'Cancel', 'Ghairi')),
          ),
          FilledButton(
            onPressed: () {
              final text = _reason.text.trim();
              Navigator.of(context).pop((false, text.isEmpty ? null : text));
            },
            child: Text(tr(context, 'Decline', 'Kataa')),
          ),
        ],
      );
}

/// Churches waiting for verification that this admin may decide.
class VerifyChurchesScreen extends StatefulWidget {
  const VerifyChurchesScreen({super.key});

  static const routeName = 'verifyChurches';
  static const routePath = '/admin/churches';

  @override
  State<VerifyChurchesScreen> createState() => _VerifyChurchesScreenState();
}

class _VerifyChurchesScreenState extends State<VerifyChurchesScreen> {
  final _repo = AdminRepository.instance;
  List<PendingChurch>? _list;
  AdminRoles? _roles;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _roles ??= await runGuarded(context, _repo.roles);
    if (!mounted) return;
    final list = await runGuarded(context, _repo.pendingChurches);
    if (mounted) setState(() => _list = list ?? const []);
  }

  Future<void> _decide(PendingChurch p, bool approve) async {
    String? reason;
    if (!approve) {
      final answer = await confirmDecline(context, p.churchName);
      if (answer == null) return;
      reason = answer.$2;
    }
    if (!mounted) return;
    setState(() => _busy.add(p.requestId));
    final done = await runGuarded(
        context,
        () => _repo
            .decideChurch(p.requestId, approve, reason: reason)
            .then((_) => true));
    if (!mounted) return;
    setState(() => _busy.remove(p.requestId));
    if (done == true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(approve
            ? tr(context, '${p.churchName} is verified.',
                '${p.churchName} limethibitishwa.')
            : tr(context, '${p.churchName} was declined.',
                '${p.churchName} limekataliwa.')),
      ));
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final list = _list;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Churches to verify', 'Makanisa ya kuthibitisha'),
      subtitle: tr(
        context,
        'Check who registered each church before it goes live. Call the pastor '
            'if anything is unclear.',
        'Hakiki aliyesajili kila kanisa kabla halijaanza. Mpigie mchungaji '
            'kama kuna jambo halieleweki.',
      ),
      children: [
        if (_roles?.verifiesNew == true)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InfoBanner(
              text: tr(
                context,
                'ChurchFleva verifies new independent churches and ministries '
                    'only. A church in a denomination, or a branch of a '
                    'verified church, is verified by its own organisation.',
                'ChurchFleva inathibitisha makanisa huru na huduma mpya tu. '
                    'Kanisa lililo ndani ya dhehebu, au tawi la kanisa '
                    'lililothibitishwa, linathibitishwa na uongozi wake.',
              ),
            ),
          ),
        if (list == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Icon(Icons.verified_outlined, size: 44, color: c.muted),
                const SizedBox(height: 8),
                Text(tr(context, 'Nothing waiting.', 'Hakuna kinachosubiri.'),
                    style: TextStyle(color: c.muted)),
              ],
            ),
          )
        else
          for (final p in list) _churchCard(p),
      ],
    );
  }

  Widget _churchCard(PendingChurch p) {
    final c = OnbColors.of(context);
    final busy = _busy.contains(p.requestId);
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 16, color: c.muted),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(text,
                      style: TextStyle(color: c.text, fontSize: 14))),
            ],
          ),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.churchName,
              style: TextStyle(
                  color: c.text, fontSize: 17, fontWeight: FontWeight.w700)),
          Text(
            [p.organisation, p.city].where((s) => s.isNotEmpty).join(' · '),
            style: TextStyle(color: c.muted, fontSize: 13.5),
          ),
          if (p.newOrganisation) ...[
            const SizedBox(height: 8),
            InfoBanner(
              icon: Icons.new_releases_outlined,
              text: tr(
                context,
                'A new independent church or ministry. Approving it also '
                    'verifies the organisation and makes ${p.applicant} its admin.',
                'Kanisa huru au huduma mpya. Ukikubali, unathibitisha pia '
                    'uongozi wake na ${p.applicant} anakuwa msimamizi wake.',
              ),
            ),
          ],
          line(
            Icons.person_outline_rounded,
            p.isSeniorPastor
                ? tr(context, '${p.applicant}, the Senior Pastor',
                    '${p.applicant}, Mchungaji Kiongozi')
                : tr(
                    context,
                    '${p.applicant} (${p.applicantPosition}) for ${p.pastorName}',
                    '${p.applicant} (${p.applicantPosition}) kwa niaba ya ${p.pastorName}'),
          ),
          if (p.applicantPhone.isNotEmpty)
            line(Icons.phone_outlined, p.applicantPhone),
          if (!p.isSeniorPastor && p.pastorPhone.isNotEmpty)
            line(
                Icons.phone_in_talk_outlined,
                tr(context, 'Pastor: ${p.pastorPhone}',
                    'Mchungaji: ${p.pastorPhone}')),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: tr(context, 'Decline', 'Kataa'),
                  onPressed: busy ? null : () => _decide(p, false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: tr(context, 'Verify', 'Thibitisha'),
                  loading: busy,
                  onPressed: busy ? null : () => _decide(p, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The ChurchFleva team: module requests that reached ChurchFleva, and
/// special modules, which they can open to other organisations.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  static const routeName = 'team';
  static const routePath = '/admin/team';

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final _repo = AdminRepository.instance;
  List<FeatureRequest>? _requests;
  List<SpecialModule>? _special;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final requests = await runGuarded(context, _repo.teamRequests);
    final special =
        mounted ? await runGuarded(context, _repo.specialModules) : null;
    if (!mounted) return;
    setState(() {
      _requests = requests ?? const [];
      _special = special ?? const [];
    });
  }

  Future<void> _decide(FeatureRequest r, bool approve) async {
    String? reason;
    if (!approve) {
      final answer = await confirmDecline(
          context, r.title ?? r.featureKey ?? tr(context, 'this', 'hili'));
      if (answer == null) return;
      reason = answer.$2;
    }
    if (!mounted) return;
    setState(() => _busy.add(r.id));
    await runGuarded(
        context, () => _repo.decideTeamRequest(r.id, approve, reason: reason));
    if (!mounted) return;
    setState(() => _busy.remove(r.id));
    _load();
  }

  Future<void> _openTo(SpecialModule m) async {
    final c = OnbColors.of(context);
    final domains = await runGuarded(
        context, () => OnboardingRepository.instance.domains());
    if (!mounted || domains == null) return;
    final picked = await showModalBottomSheet<Domain>(
      context: context,
      backgroundColor: c.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              Text(
                tr(ctx, 'Open ${m.nameEn} to…', 'Fungua ${m.nameSw} kwa…'),
                style: TextStyle(
                    color: c.text, fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final d
                  in domains.where((d) => !m.access.contains(d.shortName)))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(d.shortName,
                      style: TextStyle(
                          color: c.text, fontWeight: FontWeight.w600)),
                  subtitle: Text(d.name, style: TextStyle(color: c.muted)),
                  onTap: () => Navigator.of(ctx).pop(d),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _busy.add(m.key));
    await runGuarded(context, () => _repo.grant(m.key, picked.id));
    if (!mounted) return;
    setState(() => _busy.remove(m.key));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final requests = _requests;
    final special = _special;
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 6),
          child: Text(text.toUpperCase(),
              style: TextStyle(
                  color: c.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6)),
        );
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'ChurchFleva team', 'Timu ya ChurchFleva'),
      subtitle: tr(context, 'Requests that reached us, and special modules.',
          'Maombi yaliyotufikia, na huduma maalum.'),
      children: [
        if (requests == null || special == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          heading(tr(context, 'Module requests', 'Maombi ya huduma')),
          if (requests.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                  tr(context, 'Nothing waiting.', 'Hakuna kinachosubiri.'),
                  style: TextStyle(color: c.muted)),
            ),
          for (final r in requests)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.warn.withValues(alpha: c.isDark ? 0.14 : 0.07),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [r.organisation, r.churchName]
                        .whereType<String>()
                        .join(' · '),
                    style: TextStyle(color: c.muted, fontSize: 13),
                  ),
                  Text(
                    r.kind == FeatureRequestKind.newModule
                        ? tr(context, 'Something new: ${r.title ?? ''}',
                            'Kitu kipya: ${r.title ?? ''}')
                        : tr(context, 'Wants ${r.featureKey ?? ''}',
                            'Wanataka ${r.featureKey ?? ''}'),
                    style: TextStyle(
                        color: c.text,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600),
                  ),
                  if ((r.details ?? '').isNotEmpty)
                    Text(r.details!,
                        style: TextStyle(color: c.muted, fontSize: 13.5)),
                  if ((r.reason ?? '').isNotEmpty)
                    Text(
                        tr(context, 'Their organisation: ${r.reason}',
                            'Uongozi wao: ${r.reason}'),
                        style: TextStyle(color: c.muted, fontSize: 13)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: tr(context, 'Decline', 'Kataa'),
                          onPressed: _busy.contains(r.id)
                              ? null
                              : () => _decide(r, false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: r.kind == FeatureRequestKind.newModule
                              ? tr(context, 'Take it on', 'Tutalifanya')
                              : tr(context, 'Grant', 'Ruhusu'),
                          loading: _busy.contains(r.id),
                          onPressed: _busy.contains(r.id)
                              ? null
                              : () => _decide(r, true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          heading(tr(context, 'Special modules', 'Huduma maalum')),
          if (special.isEmpty)
            Text(tr(context, 'None yet.', 'Bado hakuna.'),
                style: TextStyle(color: c.muted)),
          for (final m in special)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.line))),
              child: Row(
                children: [
                  Icon(moduleIcon(m.icon), color: c.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr(context, m.nameEn, m.nameSw),
                            style: TextStyle(
                                color: c.text, fontWeight: FontWeight.w600)),
                        Text(
                          [
                            tr(context, 'Made for ${m.owner}',
                                'Kwa ${m.owner}'),
                            if (m.access.isNotEmpty)
                              tr(context, 'also ${m.access.join(', ')}',
                                  'pia ${m.access.join(', ')}'),
                          ].join(' · '),
                          style: TextStyle(color: c.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.4),
                    child: _busy.contains(m.key)
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : TextButton(
                            onPressed: () => _openTo(m),
                            child: Text(tr(context, 'Open to…', 'Fungua kwa…')),
                          ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Every organisation and its admins (ChurchFleva team). An organisation
/// verifies its own churches; one with no admin yet can't, so ChurchFleva
/// appoints its first admin here.
class OrganisationsScreen extends StatefulWidget {
  const OrganisationsScreen({super.key});

  static const routeName = 'organisations';
  static const routePath = '/admin/organisations';

  @override
  State<OrganisationsScreen> createState() => _OrganisationsScreenState();
}

class _OrganisationsScreenState extends State<OrganisationsScreen> {
  final _repo = AdminRepository.instance;
  List<OrganisationSummary>? _list;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await runGuarded(context, _repo.organisations);
    if (mounted) setState(() => _list = list ?? const []);
  }

  Future<void> _appoint(OrganisationSummary o) async {
    if (await _appointAdmin(context, o.id, o.shortName)) _load();
  }

  Future<void> _openAdmins(OrganisationSummary o) async {
    await context.pushNamed(OrganisationAdminsScreen.routeName,
        queryParameters: {'domain': o.id, 'name': o.shortName});
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final list = _list;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Organisations', 'Mashirika'),
      subtitle: tr(
        context,
        'Each organisation verifies its own churches. One without an admin '
            "can't, so give it its first admin.",
        'Kila shirika linathibitisha makanisa yake. Lisilo na msimamizi '
            'haliwezi, hivyo mpe msimamizi wake wa kwanza.',
      ),
      children: [
        if (list == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (list.isEmpty)
          Text(tr(context, 'No organisations yet.', 'Bado hakuna mashirika.'),
              style: TextStyle(color: c.muted))
        else
          for (final o in list)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.line))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.shortName,
                            style: TextStyle(
                                color: c.text,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600)),
                        Text(o.name,
                            style: TextStyle(color: c.muted, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          o.admins.isEmpty
                              ? tr(context, 'No admin yet', 'Hakuna msimamizi')
                              : tr(context, 'Admins: ${o.admins.join(', ')}',
                                  'Wasimamizi: ${o.admins.join(', ')}'),
                          style: TextStyle(
                              color: o.admins.isEmpty ? c.warn : c.text,
                              fontSize: 13.5,
                              fontWeight: o.admins.isEmpty
                                  ? FontWeight.w600
                                  : FontWeight.w400),
                        ),
                        if (o.waiting > 0)
                          Text(
                            o.admins.isEmpty
                                ? tr(
                                    context,
                                    '${o.waiting} churches waiting for an admin',
                                    'Makanisa ${o.waiting} yanasubiri msimamizi')
                                : tr(context, '${o.waiting} churches waiting',
                                    'Makanisa ${o.waiting} yanasubiri'),
                            style: TextStyle(color: c.muted, fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.4),
                    child: TextButton(
                      onPressed: () =>
                          o.admins.isEmpty ? _appoint(o) : _openAdmins(o),
                      child: Text(o.admins.isEmpty
                          ? tr(context, 'Appoint admin', 'Weka msimamizi')
                          : tr(context, 'Admins', 'Wasimamizi')),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

/// Asks for the new admin's email or phone and appoints them. Shows who was
/// appointed, and returns whether anyone was.
Future<bool> _appointAdmin(
    BuildContext context, String domainId, String shortName) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _AppointDialog(domainId: domainId, shortName: shortName),
  );
  if (name == null || !context.mounted) return false;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(tr(context, '$name is now an admin of $shortName.',
        '$name sasa ni msimamizi wa $shortName.')),
  ));
  return true;
}

/// One organisation's admins: add or remove them. For ChurchFleva and the
/// organisation's own admins (?domain=…&name=…). The organisation's own
/// admins can't remove the last one; the server says so (`last_admin`).
class OrganisationAdminsScreen extends StatefulWidget {
  const OrganisationAdminsScreen({super.key});

  static const routeName = 'organisationAdmins';
  static const routePath = '/organisation/admins';

  @override
  State<OrganisationAdminsScreen> createState() =>
      _OrganisationAdminsScreenState();
}

class _OrganisationAdminsScreenState extends State<OrganisationAdminsScreen> {
  final _repo = AdminRepository.instance;
  Map<String, String> _params = const {};
  bool _started = false;
  List<OrganisationAdmin>? _list;
  final Set<String> _busy = {};

  String get _domainId => _params['domain'] ?? 'preview';
  String get _name => _params['name'] ?? 'KLPT';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    try {
      _params = GoRouterState.of(context).uri.queryParameters;
    } catch (_) {}
    _load();
  }

  Future<void> _load() async {
    final list =
        await runGuarded(context, () => _repo.organisationAdmins(_domainId));
    if (mounted) setState(() => _list = list ?? const []);
  }

  Future<void> _add() async {
    if (await _appointAdmin(context, _domainId, _name)) _load();
  }

  Future<void> _remove(OrganisationAdmin a) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(a.isMe
            ? tr(context, 'Stop being an admin of $_name?',
                'Uache kuwa msimamizi wa $_name?')
            : tr(context, 'Remove ${a.name}?', 'Mwondoe ${a.name}?')),
        content: Text(a.isMe
            ? tr(
                context,
                "You keep your account and your church, but you won't manage "
                    '$_name any more.',
                'Unabaki na akaunti na kanisa lako, lakini hutasimamia '
                    '$_name tena.')
            : tr(
                context,
                'They keep their account and their church, but stop managing '
                    '$_name.',
                'Anabaki na akaunti na kanisa lake, lakini anaacha kusimamia '
                    '$_name.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr(context, 'Cancel', 'Ghairi')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr(context, 'Remove', 'Ondoa')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy.add(a.id));
    final ok = await runGuarded(context, () async {
      await _repo.removeAdmin(_domainId, a.id);
      return true;
    });
    if (!mounted) return;
    setState(() => _busy.remove(a.id));
    if (ok != true) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(context, '${a.name} is no longer an admin of $_name.',
          '${a.name} si msimamizi wa $_name tena.')),
    ));
    // Someone who removed themselves can't manage this any more.
    if (a.isMe) {
      context.safePop();
    } else {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final list = _list;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, '$_name admins', 'Wasimamizi wa $_name'),
      subtitle: tr(
        context,
        'They verify $_name churches and set the settings for all of them.',
        'Wanathibitisha makanisa ya $_name na kuweka mipangilio yake yote.',
      ),
      children: [
        if (list == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if (list.isEmpty)
            InfoBanner(
              text: tr(
                  context,
                  '$_name has no admin, so nobody can verify its churches.',
                  '$_name haina msimamizi, hivyo hakuna anayeweza '
                      'kuthibitisha makanisa yake.'),
            ),
          for (final a in list)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.line))),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.isMe
                              ? tr(context, '${a.name} (you)',
                                  '${a.name} (wewe)')
                              : a.name,
                          style: TextStyle(
                              color: c.text,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600),
                        ),
                        if (a.contact.isNotEmpty)
                          Text(a.contact,
                              style: TextStyle(color: c.muted, fontSize: 13)),
                      ],
                    ),
                  ),
                  if (_busy.contains(a.id))
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else
                    IconButton(
                      tooltip: tr(context, 'Remove', 'Ondoa'),
                      onPressed: () => _remove(a),
                      icon: Icon(Icons.person_remove_outlined, color: c.muted),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(tr(context, 'Add admin', 'Ongeza msimamizi')),
          ),
        ],
      ],
    );
  }
}

/// Asks for the email or phone the new admin signed in with. Pops their
/// name once appointed.
class _AppointDialog extends StatefulWidget {
  const _AppointDialog({required this.domainId, required this.shortName});

  final String domainId;
  final String shortName;

  @override
  State<_AppointDialog> createState() => _AppointDialogState();
}

class _AppointDialogState extends State<_AppointDialog> {
  final _contact = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final name = await runGuarded(
        context,
        () => AdminRepository.instance
            .appointAdmin(widget.domainId, _contact.text.trim()));
    if (!mounted) return;
    setState(() => _busy = false);
    if (name != null) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(tr(context, 'Admin for ${widget.shortName}',
            'Msimamizi wa ${widget.shortName}')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                context,
                'The email or phone they signed in with. They must have '
                    'opened the app and saved their name.',
                'Barua pepe au simu aliyoingia nayo. Lazima awe amefungua '
                    'programu na kuhifadhi jina lake.',
              ),
              style: const TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _contact,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: InputDecoration(
                labelText: tr(context, 'Email or phone', 'Barua pepe au simu'),
              ),
              onSubmitted: (_) => _busy ? null : _submit(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(tr(context, 'Cancel', 'Ghairi')),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(tr(context, 'Make admin', 'Mfanye msimamizi')),
          ),
        ],
      );
}
