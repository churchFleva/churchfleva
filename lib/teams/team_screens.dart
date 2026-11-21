import 'package:flutter/material.dart';

import '/app/router.dart';
import '/directory/directory_repository.dart';
import '/directory/directory_screens.dart';
import '/leadership/leadership_history_screen.dart';
import '/leadership/leadership_repository.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'teams_repository.dart';
import 'zones_screens.dart';

String? _q(BuildContext context, String name) {
  try {
    return GoRouterState.of(context).uri.queryParameters[name];
  } catch (_) {
    return null;
  }
}

String _kindName(BuildContext context, TeamKind k, {bool plural = false}) =>
    switch (k) {
      TeamKind.department => plural
          ? tr(context, 'Departments', 'Idara')
          : tr(context, 'Department', 'Idara'),
      TeamKind.group => plural
          ? tr(context, 'Groups', 'Vikundi')
          : tr(context, 'Group', 'Kikundi'),
      TeamKind.cell =>
        plural ? tr(context, 'Cells', 'Seli') : tr(context, 'Cell', 'Seli'),
    };

String _roleName(BuildContext context, String r) => switch (r) {
      'leader' || 'chairman' => tr(context, 'Leader', 'Kiongozi'),
      'vice' => tr(context, 'Vice', 'Makamu'),
      'secretary' => tr(context, 'Secretary', 'Katibu'),
      'treasurer' => tr(context, 'Treasurer', 'Mweka hazina'),
      _ => '',
    };

void _openTeam(BuildContext context, TeamKind kind, String id) =>
    context.pushNamed(TeamDetailScreen.routeName,
        queryParameters: {'kind': kind.name, 'id': id});

/// A unit's departments, groups and cells (?unit=…; without it, the
/// viewer's own church).
class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  static const routeName = 'teams';
  static const routePath = '/teams';

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final _repo = TeamsRepository.instance;
  String? _unit;
  UnitTeams? _u;
  bool _started = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _unit = _q(context, 'unit');
    _start();
  }

  Future<void> _start() async {
    final domain = _q(context, 'domain');
    if (_unit == null && domain != null) {
      _unit = await runGuarded(context,
          () => LeadershipRepository.instance.homeUnit(domainId: domain));
      if (!mounted) return;
    }
    if (_unit == null) {
      final home = await runGuarded(context, DirectoryRepository.instance.home);
      if (!mounted) return;
      _unit = home?.churchUnitId;
      if (_unit == null) {
        setState(() => _failed = true);
        return;
      }
    }
    await _load();
  }

  Future<void> _load() async {
    final u = await runGuarded(context, () => _repo.unitTeams(_unit!));
    if (!mounted) return;
    setState(() {
      _u = u ?? _u;
      _failed = u == null && _u == null;
    });
  }

  Future<void> _new() async {
    final u = _u!;
    final kind = await showModalBottomSheet<TeamKind>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final k in TeamKind.values)
              if (k != TeamKind.cell || u.isChurch)
                ListTile(
                  leading: Icon(switch (k) {
                    TeamKind.department => Icons.handshake_outlined,
                    TeamKind.group => Icons.groups_2_outlined,
                    TeamKind.cell => Icons.home_work_outlined,
                  }),
                  title: Text(_kindName(context, k)),
                  subtitle: Text(switch (k) {
                    TeamKind.department => tr(
                        context,
                        'People who serve: worship, ushering, media…',
                        'Wanaohudumu: kusifu, wakaribishaji, media…'),
                    TeamKind.group => tr(
                        context,
                        'Fellowship: youth, women, men…',
                        'Ushirika: vijana, wanawake, wanaume…'),
                    TeamKind.cell =>
                      tr(context, 'A home fellowship', 'Ushirika wa nyumbani'),
                  }),
                  onTap: () => Navigator.of(context).pop(k),
                ),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;
    await context.pushNamed(TeamFormScreen.routeName, queryParameters: {
      'unit': u.unitId,
      'domain': u.domainId,
      'kind': kind.name
    });
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final u = _u;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Teams', 'Timu'),
      subtitle: u == null ? null : '${u.unitName} · ${u.level}',
      children: [
        if (_failed)
          InfoBanner(
              text: tr(
                  context, "Teams couldn't load.", 'Timu hazikuweza kupakia.'))
        else if (u == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (u.canCreate)
            FilledButton.icon(
              onPressed: _new,
              icon: const Icon(Icons.add_rounded),
              label: Text(tr(context, 'New team', 'Timu mpya')),
            ),
          if (u.canCreate)
            TextButton.icon(
              onPressed: () => context.pushNamed(MinistriesScreen.routeName,
                  queryParameters: {'domain': u.domainId}),
              icon: const Icon(Icons.hub_outlined),
              label: Text(tr(context, 'Ministries across the organisation',
                  'Huduma za shirika lote')),
            ),
          if (u.teams.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                  tr(context, 'No teams here yet.', 'Bado hakuna timu hapa.'),
                  style: TextStyle(color: c.muted)),
            ),
          if (u.isChurch)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.pushNamed(ZonesScreen.routeName,
                    queryParameters: {'church': u.churchId!}),
                icon: const Icon(Icons.layers_outlined),
                label: Text(tr(context, 'Cells by zone', 'Seli kwa kanda')),
              ),
            ),
          for (final kind in TeamKind.values)
            if (u.teams.any((t) => t.kind == kind)) ...[
              _Section(_kindName(context, kind, plural: true)),
              for (final t in u.teams.where((t) => t.kind == kind))
                _Row(
                  title: tr(context, t.name, t.nameSw ?? t.name),
                  subtitle: [
                    if (t.ministry != null && t.ministry != t.name) t.ministry!,
                    if (t.leader != null) t.leader!,
                    tr(context, '${t.members} members',
                        'washirika ${t.members}'),
                  ].join(' · '),
                  badge: t.mine
                      ? tr(context, 'Member', 'Mshirika')
                      : t.requested
                          ? tr(context, 'Asked', 'Umeomba')
                          : (t.selfJoin && u.canJoin
                              ? tr(context, 'Open', 'Wazi')
                              : null),
                  onTap: () async {
                    _openTeam(context, t.kind, t.id);
                  },
                ),
            ],
        ],
      ],
    );
  }
}

/// One team (?kind=…&id=…): join, leave, members, requests and officers.
class TeamDetailScreen extends StatefulWidget {
  const TeamDetailScreen({super.key});

  static const routeName = 'teamDetail';
  static const routePath = '/team';

  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  final _repo = TeamsRepository.instance;
  late TeamKind _kind;
  late String _id;
  TeamDetail? _t;
  bool _started = false;
  bool _failed = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _kind = TeamKind.fromCode(_q(context, 'kind') ?? 'group');
    _id = _q(context, 'id') ?? 'g-boko-youth';
    _load();
  }

  Future<void> _load() async {
    final t = await runGuarded(context, () => _repo.team(_kind, _id));
    if (!mounted) return;
    setState(() {
      _t = t ?? _t;
      _failed = t == null && _t == null;
    });
  }

  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  Future<T?> _run<T>(Future<T> Function() action) async {
    setState(() => _busy = true);
    final r = await runGuarded(context, action);
    if (!mounted) return r;
    setState(() => _busy = false);
    await _load();
    return r;
  }

  Future<void> _join() async {
    final t = _t!;
    final joined = await _run(() => _repo.join(_kind, _id));
    if (joined == null) return;
    joined
        ? _say('You joined ${t.name}.', 'Umejiunga na ${t.name}.')
        : _say('Asked to join ${t.name}. Its leaders will decide.',
            'Umeomba kujiunga na ${t.name}. Viongozi wataamua.');
  }

  Future<void> _leave() async {
    final t = _t!;
    final ok = await _run(() => _repo.leave(_kind, _id).then((_) => true));
    if (ok == true) _say('You left ${t.name}.', 'Umeondoka ${t.name}.');
  }

  Future<void> _cancel() async {
    final ok =
        await _run(() => _repo.cancelRequest(_kind, _id).then((_) => true));
    if (ok == true) _say('Request withdrawn.', 'Ombi limeondolewa.');
  }

  Future<void> _decide((String, String, String, String) r, bool approve) async {
    final ok =
        await _run(() => _repo.decideRequest(r.$1, approve).then((_) => true));
    if (ok != true) return;
    approve
        ? _say('${r.$3} is in.', '${r.$3} ameingia.')
        : _say('Declined.', 'Imekataliwa.');
  }

  Future<void> _add() async {
    final pick = await Navigator.of(context)
        .push<(String, String, String)>(MaterialPageRoute(
      builder: (_) => _PersonPicker(kind: _kind, teamId: _id),
    ));
    if (pick == null || !mounted) return;
    final ok = await _run(
        () => _repo.setMember(_kind, _id, pick.$1, true).then((_) => true));
    if (ok == true) _say('${pick.$2} added.', '${pick.$2} ameongezwa.');
  }

  Future<void> _memberMenu((String, String, String, bool) m) async {
    final roles = _kind == TeamKind.cell
        ? const ['leader']
        : const ['leader', 'vice', 'secretary', 'treasurer'];
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(m.$2,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            for (final r in roles)
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: Text(tr(
                    context,
                    'Make ${_roleName(context, r).toLowerCase()}',
                    'Mfanye ${_roleName(context, r).toLowerCase()}')),
                onTap: () => Navigator.of(context).pop(r),
              ),
            if (m.$3 != 'member' && m.$3 != 'leader' && m.$3 != 'chairman')
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: Text(tr(
                    context,
                    'No longer ${_roleName(context, m.$3).toLowerCase()}',
                    'Si ${_roleName(context, m.$3).toLowerCase()} tena')),
                onTap: () => Navigator.of(context).pop('none'),
              ),
            ListTile(
              leading: const Icon(Icons.person_remove_outlined),
              title:
                  Text(tr(context, 'Take out of the team', 'Mtoe kwenye timu')),
              onTap: () => Navigator.of(context).pop('remove'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 'remove') {
      final ok = await _run(
          () => _repo.setMember(_kind, _id, m.$1, false).then((_) => true));
      if (ok == true) _say('${m.$2} was taken out.', '${m.$2} ametolewa.');
    } else {
      final ok = await _run(
          () => _repo.setOfficer(_kind, _id, m.$1, action).then((_) => true));
      if (ok == true) _say('Saved.', 'Imehifadhiwa.');
    }
  }

  Future<void> _close() async {
    final t = _t!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Close ${t.name}?', 'Funga ${t.name}?')),
        content: Text(tr(
            context,
            'It disappears from the lists. Its history stays.',
            'Inaondoka kwenye orodha. Historia yake inabaki.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'Close team', 'Funga timu'))),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    final ok = await runGuarded(
        context, () => _repo.close(_kind, _id).then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      _say('${t.name} is closed.', '${t.name} imefungwa.');
      context.safePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: t == null
          ? tr(context, 'Team', 'Timu')
          : tr(context, t.name, t.nameSw ?? t.name),
      subtitle:
          t == null ? null : '${_kindName(context, t.kind)} · ${t.unitName}',
      headerTrailing: t != null && t.canManage
          ? IconButton(
              tooltip: tr(context, 'Edit', 'Badilisha'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: _busy
                  ? null
                  : () async {
                      await context.pushNamed(TeamFormScreen.routeName,
                          queryParameters: {
                            'kind': t.kind.name,
                            'id': t.id,
                            'unit': t.unitId
                          });
                      if (mounted) _load();
                    },
            )
          : null,
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "This team couldn't load.",
                  'Timu hii haikuweza kupakia.'))
        else if (t == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_busy) const LinearProgressIndicator(),
          if (t.ministryName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (t.above != null)
                    ActionChip(
                      avatar: const Icon(Icons.north_rounded, size: 16),
                      label: Text(tr(
                          context,
                          'Part of ${t.above!.$4} ${t.above!.$3}',
                          'Sehemu ya ${t.above!.$3} ${t.above!.$4}')),
                      onPressed: () =>
                          _openTeam(context, t.above!.$1, t.above!.$2),
                    ),
                  if (t.below > 0)
                    Chip(
                      avatar: const Icon(Icons.south_rounded, size: 16),
                      label: Text(t.below == 1
                          ? tr(context, '1 ${t.ministryName} team below',
                              'Timu 1 ya ${t.ministryName} chini')
                          : tr(
                              context,
                              '${t.below} ${t.ministryName} teams below',
                              'Timu ${t.below} za ${t.ministryName} chini')),
                    ),
                ],
              ),
            ),
          if (t.description.isNotEmpty)
            Text(t.description,
                style: TextStyle(color: c.text, fontSize: 14.5, height: 1.4)),
          if (t.schedule.isNotEmpty || t.place.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 18, color: c.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        [t.schedule, t.place]
                            .where((s) => s.isNotEmpty)
                            .join(' · '),
                        style: TextStyle(color: c.text, fontSize: 14)),
                  ),
                ],
              ),
            ),
          if (t.zone != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InkWell(
                onTap: t.churchId == null
                    ? null
                    : () => context.pushNamed(ZonesScreen.routeName,
                        queryParameters: {'church': t.churchId!}),
                child: Row(
                  children: [
                    Icon(Icons.layers_outlined, size: 18, color: c.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        [
                          tr(context, 'Zone: ${t.zone!.$2}',
                              'Kanda: ${t.zone!.$2}'),
                          if (t.zone!.$3 != null)
                            tr(context, 'led by ${t.zone!.$3}',
                                'inaongozwa na ${t.zone!.$3}'),
                        ].join(' · '),
                        style: TextStyle(color: c.text, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          // The viewer's place in the team.
          if (t.mine)
            Row(
              children: [
                Icon(Icons.check_circle_outline, color: c.primary, size: 20),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(
                        tr(context, "You're a member.", 'Wewe ni mshirika.'))),
                if (t.canLeave)
                  TextButton(
                      onPressed: _busy ? null : _leave,
                      child: Text(tr(context, 'Leave', 'Ondoka'))),
              ],
            )
          else if (t.requested)
            Row(
              children: [
                Icon(Icons.hourglass_top_rounded, color: c.muted, size: 20),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(tr(
                        context, 'You asked to join.', 'Umeomba kujiunga.'))),
                TextButton(
                    onPressed: _busy ? null : _cancel,
                    child: Text(tr(context, 'Withdraw', 'Ondoa ombi'))),
              ],
            )
          else if (t.canJoin)
            FilledButton.icon(
              onPressed: _busy ? null : _join,
              icon: const Icon(Icons.group_add_outlined),
              label: Text(t.approval
                  ? tr(context, 'Ask to join', 'Omba kujiunga')
                  : tr(context, 'Join', 'Jiunge')),
            )
          else if (!t.selfJoin)
            Text(
                tr(context, 'Its leaders add members.',
                    'Viongozi wake huongeza washirika.'),
                style: TextStyle(color: c.muted, fontSize: 13.5)),
          if (t.requests != null && t.requests!.isNotEmpty) ...[
            _Section(tr(context, 'Asking to join (${t.requests!.length})',
                'Wanaomba kujiunga (${t.requests!.length})')),
            for (final r in t.requests!)
              _Row(
                title: r.$3,
                subtitle: r.$4,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        tooltip: tr(context, 'Decline', 'Kataa'),
                        onPressed: _busy ? null : () => _decide(r, false),
                        icon: const Icon(Icons.close_rounded)),
                    IconButton(
                        tooltip: tr(context, 'Accept', 'Kubali'),
                        onPressed: _busy ? null : () => _decide(r, true),
                        icon: Icon(Icons.check_rounded, color: c.primary)),
                  ],
                ),
              ),
          ],
          _Section(tr(context, 'Leaders', 'Viongozi')),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.pushNamed(
                  LeadershipHistoryScreen.routeName,
                  queryParameters: {'kind': t.kind.name, 'team': t.id}),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: Text(
                  tr(context, 'Leadership history', 'Historia ya uongozi')),
            ),
          ),
          if (t.leader == null && t.officers.isEmpty)
            Text(tr(context, 'No leader yet.', 'Bado hakuna kiongozi.'),
                style: TextStyle(color: c.muted)),
          if (t.leader != null)
            _Row(
                title: t.leader!.$2,
                subtitle: tr(context, 'Leader', 'Kiongozi')),
          for (final o in t.officers)
            _Row(title: o.$2, subtitle: _roleName(context, o.$3)),
          _Section(tr(context, 'Members (${t.memberCount})',
              'Washirika (${t.memberCount})')),
          if (t.canManage)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _busy ? null : _add,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: Text(tr(context, 'Add a member', 'Ongeza mshirika')),
              ),
            ),
          if (t.members == null)
            Text(
                tr(context, 'Members see who is in the team.',
                    'Washirika wanaona waliomo kwenye timu.'),
                style: TextStyle(color: c.muted, fontSize: 13.5))
          else
            for (final m in t.members!)
              _Row(
                title: m.$4
                    ? tr(context, '${m.$2} (you)', '${m.$2} (wewe)')
                    : m.$2,
                subtitle: _roleName(context, m.$3),
                onTap: () => context.pushNamed(DirectoryPersonScreen.routeName,
                    queryParameters: {'id': m.$1}),
                trailing: t.canManage && !m.$4
                    ? IconButton(
                        tooltip: tr(context, 'Options', 'Chaguo'),
                        icon: Icon(Icons.more_vert_rounded, color: c.muted),
                        onPressed: _busy ? null : () => _memberMenu(m))
                    : null,
              ),
          if (t.canManage) ...[
            _Section(tr(context, 'Joining', 'Kujiunga')),
            Text(
              [
                t.selfJoin
                    ? (t.approval
                        ? tr(context, 'Members ask to join; leaders approve.',
                            'Washirika huomba; viongozi huidhinisha.')
                        : tr(context, 'Members join themselves.',
                            'Washirika hujiunga wenyewe.'))
                    : tr(context, 'Only leaders add members.',
                        'Viongozi pekee huongeza washirika.'),
                t.selfLeave
                    ? tr(context, 'Members can leave themselves.',
                        'Washirika wanaweza kuondoka wenyewe.')
                    : tr(context, 'Only leaders take members out.',
                        'Viongozi pekee huwatoa washirika.'),
              ].join(' '),
              style: TextStyle(color: c.muted, fontSize: 13.5),
            ),
            const SizedBox(height: 16),
            if (t.kind == TeamKind.cell && t.memberCount > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () async {
                          await context.pushNamed(SplitCellScreen.routeName,
                              queryParameters: {'id': t.id});
                          if (mounted) _load();
                        },
                  icon: const Icon(Icons.call_split_rounded),
                  label: Text(tr(context, 'Split this cell', 'Gawa seli hii')),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _close,
              icon: const Icon(Icons.archive_outlined),
              label: Text(tr(context, 'Close team', 'Funga timu')),
            ),
          ],
        ],
      ],
    );
  }
}

/// Creates (?unit=…&kind=…) or edits (&id=…) a team, with its joining rules.
class TeamFormScreen extends StatefulWidget {
  const TeamFormScreen({super.key});

  static const routeName = 'teamForm';
  static const routePath = '/team/edit';

  @override
  State<TeamFormScreen> createState() => _TeamFormScreenState();
}

class _TeamFormScreenState extends State<TeamFormScreen> {
  final _repo = TeamsRepository.instance;
  late TeamKind _kind;
  late String _unit;
  String? _id;
  String? _domain;
  bool _started = false;
  bool _loading = false;
  bool _saving = false;
  List<Ministry> _ministries = const [];
  String? _ministry;
  final _name = TextEditingController();
  final _nameSw = TextEditingController();
  final _about = TextEditingController();
  final _schedule = TextEditingController();
  final _place = TextEditingController();
  bool _selfJoin = false;
  bool _approval = true;
  bool _selfLeave = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _kind = TeamKind.fromCode(_q(context, 'kind') ?? 'group');
    _unit = _q(context, 'unit') ?? 'u-boko';
    _id = _q(context, 'id');
    _domain = _q(context, 'domain');
    // Fellowship groups are open by default; departments and cells are not.
    _selfJoin = _kind == TeamKind.group;
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _nameSw, _about, _schedule, _place]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    if (_id != null) {
      final t = await runGuarded(context, () => _repo.team(_kind, _id!));
      if (!mounted) return;
      if (t != null) {
        _name.text = t.name;
        _nameSw.text = t.nameSw == t.name ? '' : (t.nameSw ?? '');
        _about.text = t.description;
        _schedule.text = t.schedule;
        _place.text = t.place;
        _selfJoin = t.selfJoin;
        _approval = t.approval;
        _selfLeave = t.selfLeave;
        _ministry = t.ministryId;
      }
    }
    if (_kind != TeamKind.cell) {
      _domain ??=
          (await runGuarded(context, () => _repo.unitTeams(_unit)))?.domainId;
      if (!mounted) return;
      if (_domain != null) {
        final m = await runGuarded(context, () => _repo.ministries(_domain!));
        if (!mounted) return;
        _ministries = m?.$2 ?? const [];
      }
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final draft = TeamDraft(
      id: _id,
      kind: _kind,
      name: _name.text.trim(),
      nameSw: _nameSw.text.trim(),
      description: _about.text.trim(),
      ministryId: _ministry,
      schedule: _schedule.text.trim(),
      place: _place.text.trim(),
      selfJoin: _selfJoin,
      approval: _approval,
      selfLeave: _selfLeave,
    );
    if (draft.name.isEmpty && draft.ministryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'Give it a name.', 'Ipe jina.'))));
      return;
    }
    setState(() => _saving = true);
    final id = await runGuarded(context, () => _repo.save(_unit, draft));
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    if (_id == null) {
      context.pushReplacementNamed(TeamDetailScreen.routeName,
          queryParameters: {'kind': _kind.name, 'id': id});
    } else {
      context.safePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    Widget field(TextEditingController ctrl, String label, {int lines = 1}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            controller: ctrl,
            maxLines: lines,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: label),
          ),
        );
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: _id == null
          ? tr(context, 'New ${_kindName(context, _kind).toLowerCase()}',
              '${_kindName(context, _kind)} mpya')
          : tr(context, 'Edit ${_kindName(context, _kind).toLowerCase()}',
              'Badilisha ${_kindName(context, _kind).toLowerCase()}'),
      bottom: FilledButton(
        onPressed: _saving || _loading ? null : _save,
        child: Text(tr(context, 'Save', 'Hifadhi')),
      ),
      children: [
        if (_loading)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_kind != TeamKind.cell && _ministries.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              initialValue: _ministry,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: tr(context, 'Part of a ministry (optional)',
                    'Sehemu ya huduma (si lazima)'),
                helperText: tr(
                    context,
                    'Links it with the same ministry at other levels.',
                    'Inaiunganisha na huduma hiyo katika ngazi nyingine.'),
              ),
              items: [
                DropdownMenuItem(
                    value: null,
                    child: Text(tr(context, 'None: our own team',
                        'Hakuna: timu yetu wenyewe'))),
                for (final m in _ministries)
                  DropdownMenuItem(
                      value: m.id,
                      child: Text(tr(context, m.name, m.nameSw ?? m.name))),
              ],
              onChanged: (v) => setState(() => _ministry = v),
            ),
            const SizedBox(height: 10),
          ],
          field(
              _name,
              _ministry == null
                  ? tr(context, 'Name', 'Jina')
                  : tr(context, 'Name (optional)', 'Jina (si lazima)')),
          if (_kind != TeamKind.cell)
            field(
                _nameSw,
                tr(context, 'In Swahili (optional)',
                    'Kwa Kiswahili (si lazima)')),
          field(_about, tr(context, 'About (optional)', 'Kuhusu (si lazima)'),
              lines: 2),
          field(
              _schedule,
              tr(context, 'When it meets (optional)',
                  'Inapokutana (si lazima)')),
          field(
              _place,
              tr(context, 'Where it meets (members only)',
                  'Mahali inapokutana (washirika tu)')),
          const SizedBox(height: 6),
          Text(tr(context, 'Joining and leaving', 'Kujiunga na kuondoka'),
              style: TextStyle(
                  color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr(context, 'Members can join themselves',
                'Washirika wanaweza kujiunga wenyewe')),
            subtitle: Text(tr(context, 'Off: only its leaders add people.',
                'Imezimwa: viongozi wake pekee huongeza watu.')),
            value: _selfJoin,
            onChanged: (v) => setState(() => _selfJoin = v),
          ),
          if (_selfJoin)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, 'Leaders approve each request',
                  'Viongozi huidhinisha kila ombi')),
              subtitle: Text(tr(context, 'Off: people join straight away.',
                  'Imezimwa: watu hujiunga papo hapo.')),
              value: _approval,
              onChanged: (v) => setState(() => _approval = v),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr(context, 'Members can leave themselves',
                'Washirika wanaweza kuondoka wenyewe')),
            subtitle: Text(tr(context, 'Off: only its leaders take people out.',
                'Imezimwa: viongozi wake pekee huwatoa watu.')),
            value: _selfLeave,
            onChanged: (v) => setState(() => _selfLeave = v),
          ),
        ],
      ],
    );
  }
}

/// The organisation's ministries (?domain=…), which link teams across
/// levels.
class MinistriesScreen extends StatefulWidget {
  const MinistriesScreen({super.key});

  static const routeName = 'ministries';
  static const routePath = '/ministries';

  @override
  State<MinistriesScreen> createState() => _MinistriesScreenState();
}

class _MinistriesScreenState extends State<MinistriesScreen> {
  final _repo = TeamsRepository.instance;
  late String _domain;
  (bool, List<Ministry>)? _list;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _domain = _q(context, 'domain') ?? 'preview';
    _load();
  }

  Future<void> _load() async {
    final l = await runGuarded(context, () => _repo.ministries(_domain));
    if (mounted) setState(() => _list = l ?? (false, const <Ministry>[]));
  }

  Future<void> _edit([Ministry? m]) async {
    final name = TextEditingController(text: m?.name ?? '');
    final sw = TextEditingController(text: m?.nameSw ?? '');
    var kind = m?.kind ?? TeamKind.group;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(m == null
              ? tr(context, 'New ministry', 'Huduma mpya')
              : tr(context, 'Edit ministry', 'Badilisha huduma')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: name,
                  decoration:
                      InputDecoration(labelText: tr(context, 'Name', 'Jina'))),
              TextField(
                  controller: sw,
                  decoration: InputDecoration(
                      labelText: tr(context, 'In Swahili (optional)',
                          'Kwa Kiswahili (si lazima)'))),
              const SizedBox(height: 10),
              if (m == null)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final k in const [TeamKind.group, TeamKind.department])
                      ChoiceChip(
                        label: Text(_kindName(context, k)),
                        selected: kind == k,
                        onSelected: (_) => set(() => kind = k),
                      ),
                  ],
                ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(tr(context, 'Cancel', 'Ghairi'))),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(tr(context, 'Save', 'Hifadhi'))),
          ],
        ),
      ),
    );
    final n = name.text.trim();
    final s = sw.text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      name.dispose();
      sw.dispose();
    });
    if (saved != true || n.isEmpty || !mounted) return;
    final ok = await runGuarded(
        context,
        () => _repo
            .saveMinistry(
                _domain,
                Ministry(
                    id: m?.id ?? '',
                    name: n,
                    nameSw: s.isEmpty ? null : s,
                    kind: kind),
                isNew: m == null)
            .then((_) => true));
    if (ok == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = _list;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Ministries', 'Huduma'),
      subtitle: tr(
          context,
          'Defined once for the whole organisation. Each level or church can have its own team in a ministry, and they stay linked.',
          'Huwekwa mara moja kwa shirika lote. Kila ngazi au kanisa linaweza kuwa na timu yake katika huduma, nazo zinaunganishwa.'),
      children: [
        if (l == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (l.$1)
            OutlinedButton.icon(
              onPressed: () => _edit(),
              icon: const Icon(Icons.add_rounded),
              label: Text(tr(context, 'Add ministry', 'Ongeza huduma')),
            ),
          if (l.$2.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                  tr(context, 'No ministries yet.', 'Bado hakuna huduma.'),
                  style: TextStyle(color: c.muted)),
            ),
          for (final m in l.$2)
            _Row(
              title: m.nameSw == null || m.nameSw == m.name
                  ? m.name
                  : '${m.name} · ${m.nameSw}',
              subtitle: [
                _kindName(context, m.kind),
                tr(context, '${m.teams} teams', 'timu ${m.teams}'),
              ].join(' · '),
              onTap: l.$1 ? () => _edit(m) : null,
            ),
        ],
      ],
    );
  }
}

class _PersonPicker extends StatefulWidget {
  const _PersonPicker({required this.kind, required this.teamId});

  final TeamKind kind;
  final String teamId;

  @override
  State<_PersonPicker> createState() => _PersonPickerState();
}

class _PersonPickerState extends State<_PersonPicker> {
  final _search = TextEditingController();
  List<(String, String, String)>? _list;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _find();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final seq = ++_seq;
    final q = _search.text.trim();
    final r = await runGuarded(
        context,
        () => TeamsRepository.instance.candidates(widget.kind, widget.teamId,
            query: q.isEmpty ? null : q));
    if (mounted && seq == _seq) setState(() => _list = r ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
          title: Text(tr(context, 'Add a member', 'Ongeza mshirika')),
          backgroundColor: c.bg),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => _find(),
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: tr(context, 'Name', 'Jina')),
          ),
          if (_list == null)
            const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()))
          else if (_list!.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                  tr(context, 'Type a name to search.',
                      'Andika jina kutafuta.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.muted)),
            )
          else
            for (final p in _list!)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.$2),
                subtitle: Text(p.$3),
                onTap: () => Navigator.of(context).pop(p),
              ),
        ],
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
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Text(text,
          style: TextStyle(
              color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
      {required this.title,
      this.subtitle = '',
      this.badge,
      this.trailing,
      this.onTap});

  final String title;
  final String subtitle;
  final String? badge;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration:
            BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: c.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        style: TextStyle(color: c.muted, fontSize: 13)),
                ],
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: c.isDark ? 0.25 : 0.1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(badge!,
                    style: TextStyle(
                        color: c.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}
