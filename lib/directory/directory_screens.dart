import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '/app/router.dart';
import '/onboarding/l10n.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/onboarding_routes.dart';
import '/onboarding/onboarding_session.dart';
import '/leadership/leadership_history_screen.dart';
import '/leadership/leadership_screens.dart';
import '/members/member_screens.dart';
import '/teams/team_screens.dart';
import '/teams/teams_repository.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'directory_repository.dart';

/// The Directory (docs/directory.md): your church's leaders and members,
/// and your organisation's tree, from Home's Directory card or tab.
class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  static const routeName = 'directory';
  static const routePath = '/directory';

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

enum _Tab { leaders, members, churches }

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _repo = DirectoryRepository.instance;
  DirectoryHome? _home;
  _Tab _tab = _Tab.leaders;
  DirectoryUnit? _church;
  DirectoryUnit? _top;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final home = await runGuarded(context, _repo.home);
    if (!mounted) return;
    if (home == null) {
      setState(() => _failed = true);
      return;
    }
    setState(() {
      _home = home;
      // Without a church, start where there is something to see.
      if (home.churchUnitId == null) _tab = _Tab.churches;
    });
    if (home.churchUnitId != null) {
      final u = await runGuarded(context, () => _repo.unit(home.churchUnitId!));
      if (mounted) setState(() => _church = u);
    }
    if (home.topUnitId != null && mounted) {
      final u = await runGuarded(context, () => _repo.unit(home.topUnitId!));
      if (mounted) setState(() => _top = u);
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = _home;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Directory', 'Orodha'),
      subtitle: home?.churchName ??
          tr(context, 'Leaders and churches', 'Viongozi na makanisa'),
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "The directory couldn't load.",
                  'Orodha haikuweza kupakia.'))
        else if (home == null)
          const _Loading()
        else ...[
          SegmentedButton<_Tab>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                  value: _Tab.leaders,
                  label: Text(tr(context, 'Leaders', 'Viongozi'))),
              ButtonSegment(
                  value: _Tab.members,
                  label: Text(tr(context, 'Members', 'Washirika'))),
              ButtonSegment(
                  value: _Tab.churches,
                  label: Text(tr(context, 'Churches', 'Makanisa'))),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
          const SizedBox(height: 18),
          ...switch (_tab) {
            _Tab.leaders => _leaders(home),
            _Tab.members => [
                if (home.churchId == null)
                  _NoChurch()
                else if (!home.canSeeMembers)
                  InfoBanner(
                    text: tr(
                        context,
                        "Members see each other once their membership is "
                            'approved.',
                        'Washirika wanaonana baada ya ushirika wao '
                            'kukubaliwa.'),
                  )
                else
                  _MemberList(churchId: home.churchId!),
              ],
            _Tab.churches => [
                if (home.topUnitId == null)
                  _NoChurch()
                else if (_top == null)
                  const _Loading()
                else
                  _UnitBody(unit: _top!),
              ],
          },
        ],
      ],
    );
  }

  List<Widget> _leaders(DirectoryHome home) {
    if (home.churchUnitId == null) return [_NoChurch()];
    final u = _church;
    if (u == null) return const [_Loading()];
    return [
      _UnitBody(unit: u, compactChurch: true),
      if (u.path.isNotEmpty) ...[
        _Section(tr(context, 'Above your church', 'Juu ya kanisa lako')),
        for (final (id, name, level) in u.path.reversed)
          _NavRow(
            icon: Icons.account_tree_outlined,
            title: name,
            subtitle: level,
            onTap: () => _openUnit(context, id),
          ),
      ],
    ];
  }
}

/// A level node (province, national…) or a church page (?id=unit).
class DirectoryUnitScreen extends StatefulWidget {
  const DirectoryUnitScreen({super.key});

  static const routeName = 'directoryUnit';
  static const routePath = '/directory/unit';

  @override
  State<DirectoryUnitScreen> createState() => _DirectoryUnitScreenState();
}

class _DirectoryUnitScreenState extends State<DirectoryUnitScreen> {
  DirectoryUnit? _unit;
  bool _started = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    String id = 'u-dar';
    try {
      id = GoRouterState.of(context).uri.queryParameters['id'] ?? id;
    } catch (_) {}
    _load(id);
  }

  Future<void> _load(String id) async {
    final u = await runGuarded(context, () => DirectoryRepository.instance.unit(id));
    if (!mounted) return;
    setState(() {
      _unit = u;
      _failed = u == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final u = _unit;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: u?.name ?? tr(context, 'Directory', 'Orodha'),
      subtitle: u == null
          ? null
          : [u.level, if (u.organisation.isNotEmpty) u.organisation].join(' · '),
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "This page couldn't load.",
                  'Ukurasa huu haukuweza kupakia.'))
        else if (u == null)
          const _Loading()
        else ...[
          if (u.path.isNotEmpty) _Breadcrumb(path: u.path),
          _UnitBody(unit: u),
        ],
      ],
    );
  }
}

/// A church's member list (?church=…), for its members and admins.
class DirectoryMembersScreen extends StatelessWidget {
  const DirectoryMembersScreen({super.key});

  static const routeName = 'directoryMembers';
  static const routePath = '/directory/members';

  @override
  Widget build(BuildContext context) {
    String church = 'c-boko';
    String? name;
    try {
      final q = GoRouterState.of(context).uri.queryParameters;
      church = q['church'] ?? church;
      name = q['name'];
    } catch (_) {}
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Members', 'Washirika'),
      subtitle: name,
      children: [_MemberList(churchId: church)],
    );
  }
}

/// A person's profile (?id=…), with only what the viewer may see.
class DirectoryPersonScreen extends StatefulWidget {
  const DirectoryPersonScreen({super.key});

  static const routeName = 'directoryPerson';
  static const routePath = '/directory/person';

  @override
  State<DirectoryPersonScreen> createState() => _DirectoryPersonScreenState();
}

class _DirectoryPersonScreenState extends State<DirectoryPersonScreen> {
  DirectoryPerson? _person;
  bool _started = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    String id = 'p-grace';
    try {
      id = GoRouterState.of(context).uri.queryParameters['id'] ?? id;
    } catch (_) {}
    _load(id);
  }

  Future<void> _load(String id) async {
    final p = await runGuarded(context, () => DirectoryRepository.instance.person(id));
    if (!mounted) return;
    setState(() {
      _person = p;
      _failed = p == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _person;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: p == null
          ? tr(context, 'Profile', 'Wasifu')
          : p.isMe
              ? tr(context, '${p.name} (you)', '${p.name} (wewe)')
              : p.name,
      subtitle: p?.churchName,
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "This profile isn't available.",
                  'Wasifu huu haupatikani.'))
        else if (p == null)
          const _Loading()
        else ...[
          Row(
            children: [
              _Avatar(name: p.name, url: p.avatarUrl, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (title, unitId, unit) in p.titles)
                      InkWell(
                        onTap: () => _openUnit(context, unitId),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text.rich(TextSpan(children: [
                            TextSpan(
                                text: title,
                                style: TextStyle(
                                    color: c.text,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15)),
                            TextSpan(
                                text: ' · $unit',
                                style: TextStyle(color: c.primary, fontSize: 14)),
                          ])),
                        ),
                      ),
                    if (p.titles.isEmpty)
                      Text(tr(context, 'Member', 'Mshirika'),
                          style: TextStyle(color: c.muted, fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
          if (p.isMe) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.pushNamed(PrivacyScreen.routeName),
              icon: const Icon(Icons.lock_outline_rounded),
              label: Text(tr(context, 'Who sees my details', 'Nani anaona taarifa zangu')),
            ),
          ],
          if (p.bio.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(p.bio, style: TextStyle(color: c.text, fontSize: 14.5, height: 1.4)),
          ],
          if (p.phone != null || p.email != null) ...[
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (p.phone != null)
                  _ActionButton(
                      icon: Icons.call_outlined,
                      label: tr(context, 'Call', 'Piga'),
                      onTap: () => _launch(context, Uri(scheme: 'tel', path: p.phone))),
                if (p.whatsapp != null)
                  _ActionButton(
                      icon: Icons.chat_outlined,
                      label: 'WhatsApp',
                      onTap: () => _launch(context,
                          Uri.parse('https://wa.me/${p.whatsapp!.replaceAll(RegExp(r'\D'), '')}'))),
                if (p.email != null)
                  _ActionButton(
                      icon: Icons.mail_outline_rounded,
                      label: tr(context, 'Email', 'Barua pepe'),
                      onTap: () => _launch(context, Uri(scheme: 'mailto', path: p.email))),
              ],
            ),
          ],
          const SizedBox(height: 10),
          if (p.phone != null)
            _Detail(Icons.phone_outlined, tr(context, 'Phone', 'Simu'), p.phone!),
          if (p.email != null)
            _Detail(Icons.alternate_email_rounded, tr(context, 'Email', 'Barua pepe'), p.email!),
          if (p.birthday != null)
            _Detail(Icons.cake_outlined, tr(context, 'Birthday', 'Siku ya kuzaliwa'), p.birthday!),
          if (p.area != null)
            _Detail(Icons.place_outlined, tr(context, 'Lives in', 'Anaishi'), p.area!),
          if (p.churchUnitId != null)
            _NavRow(
              icon: Icons.church_outlined,
              title: p.churchName ?? '',
              subtitle: tr(context, 'Church', 'Kanisa'),
              onTap: () => _openUnit(context, p.churchUnitId!),
            ),
          if (p.socials.isNotEmpty) ...[
            _Section(tr(context, 'Social media', 'Mitandao ya kijamii')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in p.socials.entries)
                  ActionChip(
                    label: Text('${_socialName(e.key)}: ${e.value}'),
                    onPressed: () => _launch(context, _socialUrl(e.key, e.value)),
                  ),
              ],
            ),
          ],
          if (p.pastRoles.isNotEmpty) ...[
            _Section(tr(context, 'Past roles', 'Majukumu ya awali')),
            for (final (title, where, since, until) in p.pastRoles)
              _Bullet([
                '$title · $where',
                if (since != null || until != null)
                  '${since?.year ?? '…'}–${until?.year ?? '…'}',
              ].join('  ')),
          ],
          if (p.leads.isNotEmpty) ...[
            _Section(tr(context, 'Leads', 'Anaongoza')),
            for (final x in p.leads) _Bullet(x),
          ],
          if (p.belongsTo.isNotEmpty) ...[
            _Section(tr(context, 'Belongs to', 'Ni mshiriki wa')),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final x in p.belongsTo) Chip(label: Text(x)),
            ]),
          ],
          if (p.family != null && p.family!.isNotEmpty) ...[
            _Section(tr(context, 'Family', 'Familia')),
            for (final (id, name, rel) in p.family!)
              _NavRow(
                icon: Icons.family_restroom_rounded,
                title: name,
                subtitle: _relationship(context, rel),
                onTap: id == null ? null : () => _openPerson(context, id),
              ),
          ],
          if (p.hidden > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: c.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    p.hidden == 1
                        ? tr(context, '1 detail is private.', 'Taarifa 1 ni ya faragha.')
                        : tr(context, '${p.hidden} details are private.',
                            'Taarifa ${p.hidden} ni za faragha.'),
                    style: TextStyle(color: c.muted, fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

// ─── Shared pieces ─────────────────────────────────────────────────────────

void _openUnit(BuildContext context, String id) =>
    context.pushNamed(DirectoryUnitScreen.routeName, queryParameters: {'id': id});

void _openPerson(BuildContext context, String id) =>
    context.pushNamed(DirectoryPersonScreen.routeName, queryParameters: {'id': id});

Future<void> _launch(BuildContext context, Uri uri) async {
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(context, "Couldn't open that on this phone.",
            'Imeshindikana kufungua kwenye simu hii.'))));
  }
}

String _socialName(String key) => switch (key) {
      'instagram' => 'Instagram',
      'facebook' => 'Facebook',
      'tiktok' => 'TikTok',
      'x' => 'X',
      'youtube' => 'YouTube',
      _ => key,
    };

Uri _socialUrl(String key, String handle) {
  final h = handle.startsWith('@') ? handle.substring(1) : handle;
  if (h.startsWith('http')) return Uri.parse(h);
  return Uri.parse(switch (key) {
    'instagram' => 'https://instagram.com/$h',
    'facebook' => 'https://facebook.com/$h',
    'tiktok' => 'https://tiktok.com/@$h',
    'x' => 'https://x.com/$h',
    'youtube' => 'https://youtube.com/@$h',
    _ => 'https://$h',
  });
}

String _relationship(BuildContext context, String code) => switch (code) {
      'head' => tr(context, 'Head of the family', 'Kiongozi wa familia'),
      'spouse' => tr(context, 'Spouse', 'Mwenzi'),
      'child' => tr(context, 'Child', 'Mtoto'),
      'parent' => tr(context, 'Parent', 'Mzazi'),
      _ => tr(context, 'Family', 'Familia'),
    };

/// What a unit shows: leaders, then its churches or provinces, or, for a
/// church, its page.
class _UnitBody extends StatelessWidget {
  const _UnitBody({required this.unit, this.compactChurch = false});

  final DirectoryUnit unit;

  /// In the Leaders tab: skip the church's own details (its name is the
  /// screen subtitle already).
  final bool compactChurch;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final church = u.church;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (church != null && !compactChurch) _ChurchDetails(church: church),
        if (u.canManageLeaders) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.pushNamed(LeadershipScreen.routeName,
                queryParameters: {'unit': u.id}),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: Text(tr(context, 'Manage leadership', 'Simamia uongozi')),
          ),
        ],
        if (church != null)
          ..._churchLeaders(context, u.leaders)
        else if (u.leaders.isNotEmpty) ...[
          _Section(tr(context, 'Leadership', 'Uongozi')),
          for (final l in u.leaders) _LeaderRow(leader: l),
        ],
        // Departments and groups at any level; cells at a church.
        if (u.departments.isNotEmpty) ...[
          _Section(tr(context, 'Departments', 'Idara')),
          for (final t in u.departments) _TeamCard(team: t, kind: TeamKind.department),
        ],
        if (u.groups.isNotEmpty) ...[
          _Section(tr(context, 'Groups', 'Vikundi')),
          for (final t in u.groups) _TeamCard(team: t, kind: TeamKind.group),
        ],
        if (u.cells.isNotEmpty) ...[
          _Section(tr(context, 'Cells', 'Seli')),
          for (final t in u.cells) _TeamCard(team: t, kind: TeamKind.cell, cell: true),
        ],
        _NavRow(
          icon: Icons.history_rounded,
          title: tr(context, 'Leadership history', 'Historia ya uongozi'),
          subtitle: tr(context, 'Who led here, and when', 'Waliongoza hapa, na lini'),
          onTap: () => context.pushNamed(LeadershipHistoryScreen.routeName,
              queryParameters: {'unit': u.id}),
        ),
        _NavRow(
          icon: Icons.diversity_3_outlined,
          title: tr(context, 'Teams', 'Timu'),
          subtitle: tr(context, 'Join a department, group or cell', 'Jiunge na idara, kikundi au seli'),
          onTap: () => context.pushNamed(TeamsScreen.routeName, queryParameters: {'unit': u.id}),
        ),
        if (church != null) ...[
          if (church.canSeeMembers && !compactChurch)
            _NavRow(
              icon: Icons.groups_outlined,
              title: tr(context, 'Members', 'Washirika'),
              subtitle: church.memberCount == null
                  ? ''
                  : tr(context, '${church.memberCount} members',
                      'Washirika ${church.memberCount}'),
              onTap: () => context.pushNamed(DirectoryMembersScreen.routeName,
                  queryParameters: {'church': church.id, 'name': church.name}),
            ),
        ] else if (u.children.isNotEmpty) ...[
          _Section(u.children.first.isChurch
              ? tr(context, 'Churches', 'Makanisa')
              : u.children.first.level),
          for (final x in u.children)
            _NavRow(
              icon: x.isChurch ? Icons.church_outlined : Icons.account_tree_outlined,
              title: x.name,
              subtitle: x.isChurch
                  ? [
                      if (x.seniorPastor.isNotEmpty) x.seniorPastor,
                      if (x.city.isNotEmpty) x.city,
                    ].join(' · ')
                  : x.churches == 1
                      ? tr(context, '1 church', 'Kanisa 1')
                      : tr(context, '${x.churches} churches',
                          'Makanisa ${x.churches}'),
              onTap: () => _openUnit(context, x.id),
            ),
        ] else if (u.leaders.isEmpty)
          InfoBanner(
              text: tr(context, 'Nothing listed here yet.',
                  'Bado hakuna kilichoorodheshwa hapa.')),
      ],
    );
  }

  /// A church's leaders, grouped: pastors, elders, deacons, officers.
  List<Widget> _churchLeaders(BuildContext context, List<DirectoryLeader> all) {
    if (all.isEmpty) return const [];
    String group(DirectoryLeader l) => switch (l.category) {
          'pastoral_position' || 'pastoral_certified' => tr(context, 'Pastors', 'Wachungaji'),
          'elder' => tr(context, 'Elders', 'Wazee wa kanisa'),
          'deacon' => tr(context, 'Deacons', 'Mashemasi'),
          'administrative' => tr(context, 'Officers', 'Maafisa'),
          _ => tr(context, 'Leaders', 'Viongozi'),
        };
    final groups = <String, List<DirectoryLeader>>{};
    for (final l in all) {
      (groups[group(l)] ??= []).add(l);
    }
    return [
      for (final e in groups.entries) ...[
        _Section(e.key),
        for (final l in e.value) _LeaderRow(leader: l),
      ],
    ];
  }
}

class _ChurchDetails extends StatefulWidget {
  const _ChurchDetails({required this.church});

  final DirectoryChurch church;

  @override
  State<_ChurchDetails> createState() => _ChurchDetailsState();
}

class _ChurchDetailsState extends State<_ChurchDetails> {
  bool _sending = false;

  /// Someone without a church asks to join this one.
  Future<void> _join() async {
    setState(() => _sending = true);
    final repo = OnboardingRepository.instance;
    final church = await runGuarded(context, () => repo.churchById(widget.church.id));
    if (!mounted) return;
    if (church == null) {
      setState(() => _sending = false);
      return;
    }
    final sent = await runGuarded(context, () => repo.requestToJoin(church).then((_) => true));
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent != true) return;
    OnboardingSession.instance.setMembership(church, RequestStatus.pending);
    context.goNamed(OnbRoutes.membership);
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.church;
    final c = OnbColors.of(context);
    final session = OnboardingSession.instance;
    final hasChurch = session.church != null ||
        session.serverState?.membershipStatus == RequestStatus.approved;
    final mapQuery = ch.latitude != null && ch.longitude != null
        ? '${ch.latitude},${ch.longitude}'
        : [ch.address, ch.city].where((s) => s.isNotEmpty).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (ch.isVerified)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, size: 18, color: c.primary),
                  const SizedBox(width: 6),
                  Text(tr(context, 'Verified', 'Imethibitishwa'),
                      style: TextStyle(color: c.primary, fontWeight: FontWeight.w600)),
                ],
              ),
            if (ch.memberCount != null)
              Text(tr(context, '${ch.memberCount} members', 'Washirika ${ch.memberCount}'),
                  style: TextStyle(color: c.muted)),
          ],
        ),
        if (ch.address.isNotEmpty || ch.city.isNotEmpty)
          _Detail(Icons.place_outlined, tr(context, 'Address', 'Anwani'),
              [ch.address, ch.city].where((s) => s.isNotEmpty).toSet().join(', ')),
        if (ch.serviceTimes.isNotEmpty)
          _Detail(Icons.schedule_rounded, tr(context, 'Services', 'Ibada'),
              ch.serviceTimes.join('\n')),
        if (ch.about.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(ch.about, style: TextStyle(color: c.text, fontSize: 14.5, height: 1.4)),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (ch.phone.isNotEmpty)
              _ActionButton(
                  icon: Icons.call_outlined,
                  label: tr(context, 'Call', 'Piga'),
                  onTap: () => _launch(context, Uri(scheme: 'tel', path: ch.phone))),
            if (mapQuery.isNotEmpty)
              _ActionButton(
                  icon: Icons.map_outlined,
                  label: tr(context, 'Map', 'Ramani'),
                  onTap: () => _launch(
                      context,
                      Uri.https('www.google.com', '/maps/search/',
                          {'api': '1', 'query': mapQuery}))),
            if (ch.email.isNotEmpty)
              _ActionButton(
                  icon: Icons.mail_outline_rounded,
                  label: tr(context, 'Email', 'Barua pepe'),
                  onTap: () => _launch(context, Uri(scheme: 'mailto', path: ch.email))),
            if (ch.website.isNotEmpty)
              _ActionButton(
                  icon: Icons.language_rounded,
                  label: tr(context, 'Website', 'Tovuti'),
                  onTap: () => _launch(
                      context,
                      Uri.parse(ch.website.startsWith('http')
                          ? ch.website
                          : 'https://${ch.website}'))),
          ],
        ),
        if (!ch.isMember && ch.myStatus == null && !hasChurch) ...[
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _sending ? null : _join,
            icon: const Icon(Icons.how_to_reg_outlined),
            label: Text(tr(context, 'Request to join', 'Omba kujiunga')),
          ),
        ] else if (ch.myStatus == 'unverified' || ch.myStatus == 'pending') ...[
          const SizedBox(height: 12),
          InfoBanner(
              text: tr(context, 'Your request to join is waiting.',
                  'Ombi lako la kujiunga linasubiri.')),
        ],
      ],
    );
  }
}

class _MemberList extends StatefulWidget {
  const _MemberList({required this.churchId});

  final String churchId;

  @override
  State<_MemberList> createState() => _MemberListState();
}

class _MemberListState extends State<_MemberList> {
  final _search = TextEditingController();
  List<DirectoryMember>? _all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await runGuarded(
        context, () => DirectoryRepository.instance.members(widget.churchId));
    if (mounted) setState(() => _all = list ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) return const _Loading();
    final q = _search.text.trim().toLowerCase();
    final shown = [
      for (final m in all)
        if (q.isEmpty ||
            m.name.toLowerCase().contains(q) ||
            m.titles.any((t) => t.toLowerCase().contains(q)))
          m
    ];
    final c = OnbColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: tr(context, 'Find by name or title', 'Tafuta kwa jina au cheo'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(context, '${shown.length} of ${all.length}', '${shown.length} kati ya ${all.length}'),
          style: TextStyle(color: c.muted, fontSize: 13),
        ),
        for (final m in shown)
          _NavRow(
            leading: _Avatar(name: m.name, url: m.avatarUrl),
            title: m.isMe ? tr(context, '${m.name} (you)', '${m.name} (wewe)') : m.name,
            subtitle: m.titles.join(', '),
            onTap: () => _openPerson(context, m.personId),
          ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(tr(context, 'Nobody matches.', 'Hakuna anayelingana.'),
                textAlign: TextAlign.center, style: TextStyle(color: c.muted)),
          ),
      ],
    );
  }
}

class _NoChurch extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoBanner(
            text: tr(context, 'Join a church to see its leaders and members.',
                'Jiunge na kanisa kuona viongozi na washirika wake.'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.pushNamed(OnbRoutes.findChurch),
            child: Text(tr(context, 'Find your church', 'Tafuta kanisa lako')),
          ),
        ],
      );
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.path});

  final List<(String, String, String)> path;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (i, (id, name, _)) in path.indexed) ...[
            if (i > 0) Icon(Icons.chevron_right_rounded, size: 18, color: c.muted),
            InkWell(
              onTap: () => _openUnit(context, id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(name, style: TextStyle(color: c.primary, fontSize: 14)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({required this.leader});

  final DirectoryLeader leader;

  @override
  Widget build(BuildContext context) {
    final l = leader;
    return _NavRow(
      leading: _Avatar(name: l.name, url: l.avatarUrl),
      title: l.name,
      subtitle: tr(context, l.title, l.titleSw ?? l.title),
      onTap: l.personId == null ? null : () => _openPerson(context, l.personId!),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({required this.team, required this.kind, this.cell = false});

  final DirectoryTeam team;
  final TeamKind kind;
  final bool cell;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final t = team;
    return GestureDetector(
      onTap: () => context.pushNamed(TeamDetailScreen.routeName,
          queryParameters: {'kind': kind.name, 'id': t.id}),
      child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.name,
                    style: TextStyle(color: c.text, fontSize: 15.5, fontWeight: FontWeight.w700)),
              ),
              if (t.members > 0)
                Text(tr(context, '${t.members}', '${t.members}'),
                    style: TextStyle(color: c.muted, fontSize: 13)),
              if (t.members > 0) Icon(Icons.person_outline_rounded, size: 16, color: c.muted),
            ],
          ),
          if (cell && t.schedule.isNotEmpty)
            Text(t.schedule, style: TextStyle(color: c.muted, fontSize: 13.5)),
          if (cell && t.address.isNotEmpty)
            Text(t.address, style: TextStyle(color: c.muted, fontSize: 13.5)),
          if (t.leaders.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Text(tr(context, 'No leader listed', 'Hakuna kiongozi aliyeorodheshwa'),
                  style: TextStyle(color: c.muted, fontSize: 13.5)),
            ),
          for (final l in t.leaders)
            InkWell(
              onTap: l.personId == null ? null : () => _openPerson(context, l.personId!),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _Avatar(name: l.name, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: l.name, style: TextStyle(color: c.text, fontSize: 14.5)),
                        TextSpan(
                            text: '  ${_role(context, l.title)}',
                            style: TextStyle(color: c.muted, fontSize: 13)),
                      ])),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }

  String _role(BuildContext context, String role) => switch (role.toLowerCase()) {
        'leader' => tr(context, 'Leader', 'Kiongozi'),
        'chairman' => tr(context, 'Chairman', 'Mwenyekiti'),
        'secretary' => tr(context, 'Secretary', 'Katibu'),
        'treasurer' => tr(context, 'Treasurer', 'Mweka hazina'),
        _ => role,
      };
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.url, this.size = 40});

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final initials = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: c.isDark ? 0.22 : 0.10),
        shape: BoxShape.circle,
      ),
      child: Text(initials,
          style: TextStyle(color: c.primary, fontWeight: FontWeight.w700, fontSize: size * 0.36)),
    );
    if (url == null || url!.isEmpty) return fallback;
    return ClipOval(
      child: Image.network(url!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    this.icon,
    this.leading,
    required this.title,
    this.subtitle = '',
    this.onTap,
  });

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          children: [
            leading ??
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: c.isDark ? 0.2 : 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon ?? Icons.circle_outlined, size: 20, color: c.primary),
                ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w600)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: TextStyle(color: c.muted, fontSize: 13)),
                ],
              ),
            ),
            if (onTap != null) Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(text,
          style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: c.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: c.muted, fontSize: 12.5)),
                Text(value, style: TextStyle(color: c.text, fontSize: 14.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text('•  $text', style: TextStyle(color: c.text, fontSize: 14.5)),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
}
