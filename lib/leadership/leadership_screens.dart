import 'package:flutter/material.dart';

import '/app/router.dart';
import '/committees/committee_screens.dart';
import '/directory/directory_repository.dart';
import '/directory/directory_screens.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'leadership_history_screen.dart';
import 'leadership_repository.dart';

/// Leadership management (docs/leadership.md): who leads a unit, adding and
/// ending terms, the officers of a church's teams, and going down the tree.
/// ?unit=… opens a unit; ?domain=… an organisation's top; neither, the
/// admin's own church.
class LeadershipScreen extends StatefulWidget {
  const LeadershipScreen({super.key});

  static const routeName = 'leadership';
  static const routePath = '/leadership';

  @override
  State<LeadershipScreen> createState() => _LeadershipScreenState();
}

class _LeadershipScreenState extends State<LeadershipScreen> {
  final _repo = LeadershipRepository.instance;
  String? _unitId;
  LeadershipOverview? _o;
  bool _started = false;
  bool _failed = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    Map<String, String> q = const {};
    try {
      q = GoRouterState.of(context).uri.queryParameters;
    } catch (_) {}
    _start(q['unit'], q['domain']);
  }

  Future<void> _start(String? unit, String? domain) async {
    final id = unit ??
        await runGuarded(context, () => _repo.homeUnit(domainId: domain));
    if (!mounted) return;
    if (id == null) {
      setState(() => _failed = true);
      return;
    }
    _unitId = id;
    await _load();
  }

  Future<void> _load() async {
    final o = await runGuarded(context, () => _repo.overview(_unitId!));
    if (!mounted) return;
    setState(() {
      _o = o ?? _o;
      _failed = o == null && _o == null;
    });
  }

  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  Future<void> _addLeader() async {
    final o = _o!;
    final title = await showModalBottomSheet<LeadershipTitle>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _TitlePicker(titles: o.titles),
    );
    if (title == null || !mounted) return;
    final pick = await Navigator.of(context).push<Object>(MaterialPageRoute(
      builder: (_) => _PersonPicker(overview: o, title: title),
    ));
    if (pick == null || !mounted) return;
    final personId = pick is LeaderCandidate ? pick.personId : null;
    final external = pick is ExternalOfficer ? pick : null;
    final name = pick is LeaderCandidate ? pick.name : external!.name;

    setState(() => _busy = true);
    var result = await runGuarded(
        context,
        () => _repo.assign(o.unitId, title.id,
            personId: personId, external: external));
    if (!mounted) return;
    if (result != null && result.needsConfirm) {
      setState(() => _busy = false);
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr(context, 'Replace ${result!.takenBy}?',
              'Mbadilishe ${result.takenBy}?')),
          content: Text(tr(
              context,
              '${result.takenBy} is ${title.title}. Their term ends today and '
                  'stays in the history.',
              '${result.takenBy} ni ${title.titleSw ?? title.title}. Muda wake '
                  'unaisha leo na unabaki kwenye historia.')),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(tr(context, 'Cancel', 'Ghairi'))),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(tr(context, 'Replace', 'Badilisha'))),
          ],
        ),
      );
      if (sure != true || !mounted) return;
      setState(() => _busy = true);
      result = await runGuarded(
          context,
          () => _repo.assign(o.unitId, title.id,
              personId: personId, external: external, replace: true));
      if (!mounted) return;
    }
    setState(() => _busy = false);
    if (result == null || result.needsConfirm) return;
    _say('$name is now ${title.title}.',
        '$name sasa ni ${title.titleSw ?? title.title}.');
    _load();
  }

  Future<void> _end(LeaderAssignment a) async {
    final note = TextEditingController();
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'End ${a.name}\'s term as ${a.title}?',
            'Maliza muda wa ${a.name} kama ${a.titleSw ?? a.title}?')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(context, 'It stays in the history.',
                'Inabaki kwenye historia.')),
            TextField(
              controller: note,
              decoration: InputDecoration(
                  labelText:
                      tr(context, 'Note (optional)', 'Maelezo (si lazima)')),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'End term', 'Maliza muda'))),
        ],
      ),
    );
    final text = note.text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) => note.dispose());
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    final ok = await runGuarded(
        context,
        () => _repo
            .end(a.assignmentId, note: text.isEmpty ? null : text)
            .then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    _say("${a.name}'s term has ended.", 'Muda wa ${a.name} umeisha.');
    _load();
  }

  Future<void> _team(TeamOfficers t) async {
    final o = _o!;
    final action = await showModalBottomSheet<(String, bool)>(
      context: context,
      showDragHandle: true,
      builder: (_) => _TeamSheet(team: t),
    );
    if (action == null || !mounted) return;
    final (role, set) = action;
    String? personId;
    String name = '';
    if (set) {
      final m =
          await Navigator.of(context).push<DirectoryMember>(MaterialPageRoute(
        builder: (_) => _MemberPicker(churchId: o.churchId!),
      ));
      if (m == null || !mounted) return;
      personId = m.personId;
      name = m.name;
    } else {
      final current = role == 'leader'
          ? t.leader
          : t.officers
              .where((x) => x.$3 == role)
              .map((x) => (x.$1, x.$2))
              .firstOrNull;
      if (current == null) return;
      personId = current.$1;
      name = current.$2;
    }
    setState(() => _busy = true);
    final ok = await runGuarded(
        context,
        () => _repo
            .setTeamOfficer(t.kind, t.id, personId!, set ? role : 'none')
            .then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    set
        ? _say(
            '$name is now ${_roleName(context, role).toLowerCase()} of ${t.name}.',
            '$name sasa ni ${_roleName(context, role).toLowerCase()} wa ${t.name}.')
        : _say(
            '$name is no longer ${_roleName(context, role).toLowerCase()} of ${t.name}.',
            '$name si ${_roleName(context, role).toLowerCase()} wa ${t.name} tena.');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final o = _o;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Leadership', 'Uongozi'),
      subtitle: o == null
          ? null
          : [o.unitName, o.level, if (o.organisation.isNotEmpty) o.organisation]
              .join(' · '),
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "You don't manage any leadership here.",
                  'Husimamii uongozi wowote hapa.'))
        else if (o == null)
          const _Loading()
        else ...[
          FilledButton.icon(
            onPressed: _busy || o.titles.isEmpty ? null : _addLeader,
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(tr(context, 'Add leader', 'Ongeza kiongozi')),
          ),
          if (o.titles.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  tr(
                      context,
                      'No titles can be given here yet. Add one under Titles.',
                      'Bado hakuna cheo kinachoweza kutolewa hapa. Ongeza kwenye Vyeo.'),
                  style: TextStyle(color: c.muted, fontSize: 13.5)),
            ),
          if (_busy)
            const Padding(
                padding: EdgeInsets.only(top: 10),
                child: LinearProgressIndicator()),
          _Section(tr(context, 'Leaders now', 'Viongozi sasa')),
          if (o.leaders.isEmpty)
            Text(tr(context, 'Nobody yet.', 'Bado hakuna.'),
                style: TextStyle(color: c.muted)),
          for (final a in o.leaders)
            _Row(
              title: a.name,
              onTap: a.personId == null
                  ? null
                  : () => context.pushNamed(DirectoryPersonScreen.routeName,
                      queryParameters: {'id': a.personId!}),
              subtitle: [
                tr(context, a.title, a.titleSw ?? a.title),
                if (a.external) tr(context, 'No account', 'Hana akaunti'),
                if (a.fromChurch != null) a.fromChurch!,
                if (a.since != null)
                  tr(context, 'since ${_date(a.since!)}',
                      'tangu ${_date(a.since!)}'),
              ].join(' · '),
              trailing: IconButton(
                tooltip: tr(context, 'End term', 'Maliza muda'),
                icon: Icon(Icons.event_busy_outlined, color: c.muted),
                onPressed: _busy ? null : () => _end(a),
              ),
            ),
          if (o.isChurch && o.teams.isNotEmpty) ...[
            _Section(tr(context, 'Departments, groups and cells',
                'Idara, vikundi na seli')),
            for (final t in o.teams)
              _Row(
                title: t.name,
                subtitle: [
                  _kindName(context, t.kind),
                  t.leader == null
                      ? tr(context, 'no leader', 'hakuna kiongozi')
                      : t.leader!.$2,
                  if (t.officers.isNotEmpty)
                    tr(context, '+${t.officers.length} officers',
                        '+maafisa ${t.officers.length}'),
                ].join(' · '),
                onTap: _busy ? null : () => _team(t),
              ),
          ],
          _Row(
            icon: Icons.groups_2_outlined,
            title: tr(context, 'Committees', 'Kamati'),
            subtitle: tr(context, 'Chairman, secretary, treasurer and members',
                'Mwenyekiti, katibu, mweka hazina na wajumbe'),
            onTap: () => context.pushNamed(CommitteesScreen.routeName,
                queryParameters: {'unit': o.unitId}),
          ),
          if (o.children.isNotEmpty) ...[
            _Section(tr(context, 'Below', 'Chini')),
            for (final (id, name, level, isChurch) in o.children)
              _Row(
                icon: isChurch
                    ? Icons.church_outlined
                    : Icons.account_tree_outlined,
                title: name,
                subtitle: level,
                onTap: () => context.pushNamed(LeadershipScreen.routeName,
                    queryParameters: {'unit': id}),
              ),
          ],
          _Section(tr(context, 'Titles', 'Vyeo')),
          _Row(
            icon: Icons.badge_outlined,
            title: o.canManageTitles
                ? tr(context, '${o.organisation} titles',
                    'Vyeo vya ${o.organisation}')
                : tr(context, 'This church\'s titles', 'Vyeo vya kanisa hili'),
            subtitle: tr(context, 'Add, rename or remove titles',
                'Ongeza, badilisha au ondoa vyeo'),
            onTap: () async {
              await context.pushNamed(LeadershipTitlesScreen.routeName,
                  queryParameters: {
                    'domain': o.domainId,
                    if (o.isChurch) 'church_unit': o.unitId,
                  });
              if (mounted) _load();
            },
          ),
          if (o.history.isNotEmpty) ...[
            _Section(tr(context, 'Past leaders', 'Viongozi waliopita')),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.pushNamed(
                    LeadershipHistoryScreen.routeName,
                    queryParameters: {'unit': o.unitId}),
                icon: const Icon(Icons.history_rounded, size: 18),
                label: Text(
                    tr(context, 'See the full history', 'Ona historia yote')),
              ),
            ),
            for (final (name, title, since, until) in o.history)
              _Row(
                title: name,
                subtitle: [
                  title,
                  if (since != null || until != null)
                    '${since == null ? '…' : _date(since)} – ${until == null ? '…' : _date(until)}',
                ].join(' · '),
              ),
          ],
        ],
      ],
    );
  }
}

/// An organisation's titles, and a church's own (?domain=…&church_unit=…).
class LeadershipTitlesScreen extends StatefulWidget {
  const LeadershipTitlesScreen({super.key});

  static const routeName = 'leadershipTitles';
  static const routePath = '/leadership/titles';

  @override
  State<LeadershipTitlesScreen> createState() => _LeadershipTitlesScreenState();
}

class _LeadershipTitlesScreenState extends State<LeadershipTitlesScreen> {
  final _repo = LeadershipRepository.instance;
  String _domain = 'preview';
  String? _churchUnit;
  TitleList? _list;
  List<LeadershipCategory> _categories = const [];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    try {
      final q = GoRouterState.of(context).uri.queryParameters;
      _domain = q['domain'] ?? _domain;
      _churchUnit = q['church_unit'];
    } catch (_) {}
    _load();
  }

  Future<void> _load() async {
    final list = await runGuarded(
        context, () => _repo.titles(_domain, churchUnitId: _churchUnit));
    if (!mounted) return;
    if (_categories.isEmpty) {
      final cats = await runGuarded(context, _repo.categories);
      if (!mounted) return;
      _categories = cats ?? const [];
    }
    setState(() => _list = list ?? const TitleList());
  }

  Future<void> _edit([LeadershipTitle? t]) async {
    final list = _list!;
    // A church admin adds the church's own titles; the organisation's admin
    // adds shared ones.
    final churchOwn = t?.churchOnly ?? !list.canEditShared;
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => _TitleDialog(
        title: t,
        categories: _categories,
        churchOwn: churchOwn,
      ),
    );
    if (result == null || !mounted) return;
    if (result == 'remove' && t != null) {
      final ok = await runGuarded(
          context, () => _repo.retireTitle(t.id).then((_) => true));
      if (ok == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(tr(context, '${t.title} was removed.',
                '${t.title} kimeondolewa.'))));
        _load();
      }
      return;
    }
    if (result is! TitleDraft) return;
    final ok = await runGuarded(
        context,
        () => _repo
            .saveTitle(result,
                domainId: _domain, churchUnitId: churchOwn ? _churchUnit : null)
            .then((_) => true));
    if (ok == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    final c = OnbColors.of(context);
    List<Widget> group(String heading, bool Function(LeadershipTitle) where) {
      final ts = list!.titles.where(where).toList();
      if (ts.isEmpty) return const [];
      return [
        _Section(heading),
        for (final t in ts)
          _Row(
            title: t.titleSw == null || t.titleSw == t.title
                ? t.title
                : '${t.title} · ${t.titleSw}',
            subtitle: [
              t.categoryLabel,
              if (t.singular) tr(context, 'one at a time', 'mmoja kwa wakati'),
              if (t.holders > 0)
                tr(context, '${t.holders} holding', 'wanaoshika ${t.holders}'),
            ].where((s) => s.isNotEmpty).join(' · '),
            trailing: t.editable
                ? Icon(Icons.edit_outlined, color: c.muted, size: 20)
                : null,
            onTap: t.editable ? () => _edit(t) : null,
          ),
      ];
    }

    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Titles', 'Vyeo'),
      subtitle: tr(
          context,
          'What leaders are called. Each title belongs to a fixed category, so '
              'reports can count all pastors or all elders, whatever they are called.',
          'Viongozi wanavyoitwa. Kila cheo kiko kwenye kundi maalum, ili ripoti '
              'ziweze kuhesabu wachungaji au wazee wote, kwa jina lolote.'),
      children: [
        if (list == null)
          const _Loading()
        else ...[
          OutlinedButton.icon(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add_rounded),
            label: Text(list.canEditShared
                ? tr(context, 'Add title', 'Ongeza cheo')
                : tr(context, "Add this church's own title",
                    'Ongeza cheo cha kanisa hili')),
          ),
          ...group(tr(context, 'Above the church', 'Juu ya kanisa'),
              (t) => !t.churchOnly && t.scope == 'above_church'),
          ...group(tr(context, 'In every church', 'Katika kila kanisa'),
              (t) => !t.churchOnly && t.scope != 'above_church'),
          ...group(tr(context, "This church's own", 'Vya kanisa hili'),
              (t) => t.churchOnly),
        ],
      ],
    );
  }
}

// ─── Pickers and sheets ─────────────────────────────────────────────────────

class _TitlePicker extends StatelessWidget {
  const _TitlePicker({required this.titles});

  final List<LeadershipTitle> titles;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          children: [
            Text(tr(context, 'Which title?', 'Cheo gani?'),
                style: TextStyle(
                    color: c.text, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final t in titles)
              _Row(
                title: tr(context, t.title, t.titleSw ?? t.title),
                subtitle: [
                  t.categoryLabel,
                  if (t.singular)
                    t.holders > 0
                        ? tr(context, 'held: replaces the current one',
                            'kinashikiliwa: kitambadilisha')
                        : tr(context, 'one at a time', 'mmoja kwa wakati'),
                ].where((s) => s.isNotEmpty).join(' · '),
                onTap: () => Navigator.of(context).pop(t),
              ),
          ],
        ),
      ),
    );
  }
}

/// Picks who gets a title: a member of this church, someone else in the
/// organisation, or (officer titles) someone without an account.
class _PersonPicker extends StatefulWidget {
  const _PersonPicker({required this.overview, required this.title});

  final LeadershipOverview overview;
  final LeadershipTitle title;

  @override
  State<_PersonPicker> createState() => _PersonPickerState();
}

class _PersonPickerState extends State<_PersonPicker> {
  final _search = TextEditingController();
  List<LeaderCandidate>? _results;
  int _seq = 0;
  bool _external = false;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();

  @override
  void initState() {
    super.initState();
    _find();
  }

  @override
  void dispose() {
    _search.dispose();
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final seq = ++_seq;
    final q = _search.text.trim();
    final r = await runGuarded(
        context,
        () => LeadershipRepository.instance.candidates(
            widget.overview.unitId, widget.title.id,
            query: q.isEmpty ? null : q));
    if (!mounted || seq != _seq) return;
    setState(() => _results = r ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final t = widget.title;
    final canExternal = t.origins == TitleOrigins.domainOrExternal;
    final hint = switch (t.origins) {
      TitleOrigins.church =>
        tr(context, 'Members of this church', 'Washirika wa kanisa hili'),
      _ => tr(context, 'Anyone in ${widget.overview.organisation}',
          'Yeyote katika ${widget.overview.organisation}'),
    };
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        title: Text(tr(context, t.title, t.titleSw ?? t.title)),
        backgroundColor: c.bg,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (canExternal)
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false,
                    label: Text(tr(context, 'In the app', 'Kwenye programu'))),
                ButtonSegment(
                    value: true,
                    label: Text(tr(context, 'No account', 'Hana akaunti'))),
              ],
              selected: {_external},
              onSelectionChanged: (s) => setState(() => _external = s.first),
            ),
          if (canExternal) const SizedBox(height: 14),
          if (_external) ...[
            Text(
                tr(
                    context,
                    'For an officer who doesn\'t use the app. They appear in the directory only.',
                    'Kwa afisa asiyetumia programu. Ataonekana kwenye orodha tu.'),
                style: TextStyle(color: c.muted, fontSize: 13.5)),
            TextField(
                controller: _name,
                decoration: InputDecoration(
                    labelText: tr(context, 'Full name', 'Jina kamili'))),
            TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                    labelText:
                        tr(context, 'Phone (optional)', 'Simu (si lazima)'))),
            TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                    labelText: tr(context, 'Email (optional)',
                        'Barua pepe (si lazima)'))),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (_name.text.trim().isEmpty) return;
                Navigator.of(context).pop(ExternalOfficer(
                    name: _name.text.trim(),
                    phone: _phone.text.trim(),
                    email: _email.text.trim()));
              },
              child: Text(tr(context, 'Continue', 'Endelea')),
            ),
          ] else ...[
            TextField(
              controller: _search,
              autofocus: false,
              onChanged: (_) => _find(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: tr(context, 'Name or phone', 'Jina au simu'),
                helperText: hint,
              ),
            ),
            const SizedBox(height: 8),
            if (_results == null)
              const _Loading()
            else if (_results!.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                    t.origins == TitleOrigins.church ||
                            _search.text.trim().isNotEmpty
                        ? tr(context, 'Nobody matches.', 'Hakuna anayelingana.')
                        : tr(context, 'Type a name to search.',
                            'Andika jina kutafuta.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.muted)),
              )
            else
              for (final p in _results!)
                _Row(
                  title: p.name,
                  subtitle: p.sameChurch ? '' : p.church,
                  onTap: () => Navigator.of(context).pop(p),
                ),
          ],
        ],
      ),
    );
  }
}

/// Picks a verified member of the church (for a team's officers).
class _MemberPicker extends StatefulWidget {
  const _MemberPicker({required this.churchId});

  final String churchId;

  @override
  State<_MemberPicker> createState() => _MemberPickerState();
}

class _MemberPickerState extends State<_MemberPicker> {
  final _search = TextEditingController();
  List<DirectoryMember>? _all;

  @override
  void initState() {
    super.initState();
    runGuarded(context,
        () => DirectoryRepository.instance.members(widget.churchId)).then((r) {
      if (mounted) setState(() => _all = r ?? const []);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final q = _search.text.trim().toLowerCase();
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
          title: Text(tr(context, 'Choose a member', 'Chagua mshirika')),
          backgroundColor: c.bg),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: tr(context, 'Name', 'Jina')),
          ),
          if (_all == null)
            const _Loading()
          else
            for (final m in _all!)
              if (q.isEmpty || m.name.toLowerCase().contains(q))
                _Row(
                  title: m.name,
                  subtitle: m.titles.join(', '),
                  onTap: () => Navigator.of(context).pop(m),
                ),
        ],
      ),
    );
  }
}

/// A team's officers: change or remove each. Pops (role, set) — set false
/// removes the current holder.
class _TeamSheet extends StatelessWidget {
  const _TeamSheet({required this.team});

  final TeamOfficers team;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final roles = team.kind == 'cell'
        ? const ['leader']
        : const ['leader', 'vice', 'secretary', 'treasurer'];
    String? holder(String role) => role == 'leader'
        ? team.leader?.$2
        : team.officers.where((o) => o.$3 == role).map((o) => o.$2).firstOrNull;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(team.name,
                style: TextStyle(
                    color: c.text, fontSize: 18, fontWeight: FontWeight.w700)),
            Text(_kindName(context, team.kind),
                style: TextStyle(color: c.muted)),
            const SizedBox(height: 8),
            for (final role in roles)
              _Row(
                title: _roleName(context, role),
                subtitle: holder(role) ?? tr(context, 'Not set', 'Hajawekwa'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (holder(role) != null)
                      IconButton(
                        tooltip: tr(context, 'Remove', 'Ondoa'),
                        icon: Icon(Icons.close_rounded, color: c.muted),
                        onPressed: () =>
                            Navigator.of(context).pop((role, false)),
                      ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop((role, true)),
                      child: Text(holder(role) == null
                          ? tr(context, 'Set', 'Weka')
                          : tr(context, 'Change', 'Badilisha')),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Adds or edits a title. Pops a [TitleDraft], or 'remove'.
class _TitleDialog extends StatefulWidget {
  const _TitleDialog(
      {this.title, required this.categories, required this.churchOwn});

  final LeadershipTitle? title;
  final List<LeadershipCategory> categories;
  final bool churchOwn;

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  late final _name = TextEditingController(text: widget.title?.title ?? '');
  late final _sw = TextEditingController(text: widget.title?.titleSw ?? '');
  late String? _category = widget.title?.category;
  late bool _above = widget.title?.scope == 'above_church';
  late bool _singular = widget.title?.singular ?? false;

  @override
  void dispose() {
    _name.dispose();
    _sw.dispose();
    super.dispose();
  }

  LeadershipCategory? get _cat =>
      widget.categories.where((x) => x.code == _category).firstOrNull;

  /// Whether the title is used above the church: fixed by some categories.
  bool? get _fixedAbove {
    if (widget.churchOwn) return false;
    final s = _cat?.scope ?? '';
    if (s == 'above_church') return true;
    if (s == 'local_church' || s == 'cell_zone') return false;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final fixed = _fixedAbove;
    return AlertDialog(
      title: Text(widget.title == null
          ? tr(context, 'New title', 'Cheo kipya')
          : tr(context, 'Edit title', 'Badilisha cheo')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
                controller: _name,
                decoration:
                    InputDecoration(labelText: tr(context, 'Title', 'Cheo'))),
            TextField(
                controller: _sw,
                decoration: InputDecoration(
                    labelText: tr(context, 'In Swahili (optional)',
                        'Kwa Kiswahili (si lazima)'))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration:
                  InputDecoration(labelText: tr(context, 'Category', 'Kundi')),
              items: [
                for (final cat in widget.categories)
                  if (!widget.churchOwn || cat.scope != 'above_church')
                    DropdownMenuItem(
                        value: cat.code,
                        child: Text(tr(context, cat.label, cat.labelSw),
                            overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(
                  context, 'Used above the church', 'Hutumika juu ya kanisa')),
              subtitle:
                  Text(tr(context, 'Province, national…', 'Jimbo, taifa…')),
              value: fixed ?? _above,
              onChanged:
                  fixed != null ? null : (v) => setState(() => _above = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                  tr(context, 'One person at a time', 'Mtu mmoja kwa wakati')),
              value: _singular,
              onChanged: (v) => setState(() => _singular = v),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.title != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop('remove'),
            child: Text(tr(context, 'Remove', 'Ondoa')),
          ),
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr(context, 'Cancel', 'Ghairi'))),
        FilledButton(
          onPressed: () {
            if (_name.text.trim().isEmpty || _category == null) return;
            Navigator.of(context).pop(TitleDraft(
              id: widget.title?.id,
              title: _name.text.trim(),
              titleSw: _sw.text.trim(),
              category: _category!,
              aboveChurch: fixed ?? _above,
              singular: _singular,
            ));
          },
          child: Text(tr(context, 'Save', 'Hifadhi')),
        ),
      ],
    );
  }
}

// ─── Small pieces ───────────────────────────────────────────────────────────

String _date(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

String _kindName(BuildContext context, String kind) => switch (kind) {
      'department' => tr(context, 'Department', 'Idara'),
      'group' => tr(context, 'Group', 'Kikundi'),
      _ => tr(context, 'Cell', 'Seli'),
    };

String _roleName(BuildContext context, String role) => switch (role) {
      'leader' => tr(context, 'Leader', 'Kiongozi'),
      'vice' => tr(context, 'Vice', 'Makamu'),
      'secretary' => tr(context, 'Secretary', 'Katibu'),
      _ => tr(context, 'Treasurer', 'Mweka hazina'),
    };

class _Row extends StatelessWidget {
  const _Row(
      {this.icon,
      required this.title,
      this.subtitle = '',
      this.trailing,
      this.onTap});

  final IconData? icon;
  final String title;
  final String subtitle;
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
            if (icon != null) ...[
              Icon(icon, color: c.primary, size: 22),
              const SizedBox(width: 12),
            ],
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

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
}
