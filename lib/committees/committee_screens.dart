import 'package:flutter/material.dart';

import '/app/router.dart';
import '/directory/directory_screens.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'committees_repository.dart';

String? _q(BuildContext context, String name) {
  try {
    return GoRouterState.of(context).uri.queryParameters[name];
  } catch (_) {
    return null;
  }
}

const _types = [
  'general',
  'finance',
  'pastoral',
  'disciplinary',
  'evangelism',
  'education',
  'women',
  'men',
  'youth'
];

String _typeName(BuildContext context, String t) => switch (t) {
      'finance' => tr(context, 'Finance', 'Fedha'),
      'pastoral' => tr(context, 'Pastoral', 'Kichungaji'),
      'disciplinary' => tr(context, 'Discipline', 'Nidhamu'),
      'evangelism' => tr(context, 'Evangelism', 'Uinjilisti'),
      'education' => tr(context, 'Education', 'Elimu'),
      'women' => tr(context, 'Women', 'Wanawake'),
      'men' => tr(context, 'Men', 'Wanaume'),
      'youth' => tr(context, 'Youth', 'Vijana'),
      _ => tr(context, 'General', 'Jumla'),
    };

IconData _typeIcon(String t) => switch (t) {
      'finance' => Icons.account_balance_wallet_outlined,
      'pastoral' => Icons.volunteer_activism_outlined,
      'disciplinary' => Icons.gavel_rounded,
      'evangelism' => Icons.campaign_outlined,
      'education' => Icons.school_outlined,
      'women' || 'men' || 'youth' => Icons.groups_outlined,
      _ => Icons.groups_2_outlined,
    };

String _date(DateTime d) {
  const m = [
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
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

/// A unit's committees (?unit=…; without it, the viewer's church): formal
/// bodies with titled seats that its admins appoint (docs/committees.md).
class CommitteesScreen extends StatefulWidget {
  const CommitteesScreen({super.key});

  static const routeName = 'unitCommittees';
  static const routePath = '/unit/committees';

  @override
  State<CommitteesScreen> createState() => _CommitteesScreenState();
}

class _CommitteesScreenState extends State<CommitteesScreen> {
  final _repo = CommitteesRepository.instance;
  late String _unit;
  UnitCommittees? _u;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final own = OnboardingSession.instance.church?.unitId ?? '';
    _unit = _q(context, 'unit') ?? (own.isEmpty ? 'u-boko' : own);
    _load();
  }

  Future<void> _load() async {
    final u = await runGuarded(context, () => _repo.unitCommittees(_unit));
    if (mounted && u != null) setState(() => _u = u);
  }

  Future<void> _new() async {
    final r = await showModalBottomSheet<(String, String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _CommitteeForm(),
    );
    if (r == null || !mounted) return;
    final id = await runGuarded(context,
        () => _repo.save(_unit, name: r.$1, type: r.$2, description: r.$3));
    if (id == null || !mounted) return;
    await context
        .pushNamed(CommitteeScreen.routeName, queryParameters: {'id': id});
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final u = _u;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Committees', 'Kamati'),
      subtitle: u == null || u.unit.isEmpty
          ? null
          : tr(context, '${u.unit}. Members are appointed by its admins.',
              '${u.unit}. Wajumbe huteuliwa na wasimamizi wake.'),
      bottom: u?.canManage == true
          ? FilledButton.icon(
              onPressed: _new,
              icon: const Icon(Icons.add_rounded),
              label: Text(tr(context, 'New committee', 'Kamati mpya')),
            )
          : null,
      children: [
        if (u == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else if (u.committees.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
                tr(context, 'No committees yet.', 'Bado hakuna kamati.'),
                style: TextStyle(color: c.muted)),
          )
        else
          for (final m in u.committees)
            InkWell(
              onTap: () async {
                await context.pushNamed(CommitteeScreen.routeName,
                    queryParameters: {'id': m.id});
                if (mounted) _load();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.line))),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor:
                          c.primary.withValues(alpha: m.isActive ? 0.12 : 0.05),
                      child: Icon(_typeIcon(m.type),
                          color: m.isActive ? c.primary : c.muted, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.name,
                              style: TextStyle(
                                  color: m.isActive ? c.text : c.muted,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          Text(
                            [
                              if (!m.isActive)
                                tr(context, 'Closed', 'Imefungwa'),
                              if (m.chair != null)
                                tr(context, 'Chair: ${m.chair}',
                                    'Mwenyekiti: ${m.chair}'),
                              m.members == 1
                                  ? tr(context, '1 member', 'mjumbe 1')
                                  : tr(context, '${m.members} members',
                                      'wajumbe ${m.members}'),
                            ].join(' · '),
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
      ],
    );
  }
}

/// One committee (?id=…): its officers and members, and who sat before.
class CommitteeScreen extends StatefulWidget {
  const CommitteeScreen({super.key});

  static const routeName = 'committee';
  static const routePath = '/committee';

  @override
  State<CommitteeScreen> createState() => _CommitteeScreenState();
}

class _CommitteeScreenState extends State<CommitteeScreen> {
  final _repo = CommitteesRepository.instance;
  late String _id;
  Committee? _c;
  bool _started = false;
  bool _busy = false;
  bool _showHistory = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _id = _q(context, 'id') ?? 'cm-finance';
    _load();
  }

  Future<void> _load() async {
    final c = await runGuarded(context, () => _repo.committee(_id));
    if (mounted && c != null) setState(() => _c = c);
  }

  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  Future<void> _run(
      Future<void> Function() action, String en, String sw) async {
    setState(() => _busy = true);
    final ok = await runGuarded(context, () async {
      await action();
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      _say(en, sw);
      await _load();
    }
  }

  String _titleName(CommitteeTitle t) =>
      tr(context, t.name, t.nameSw.isEmpty ? t.name : t.nameSw);

  Future<CommitteeTitle?> _chooseTitle(String title) {
    final c = _c!;
    return showModalBottomSheet<CommitteeTitle>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              for (final t in c.titles)
                ListTile(
                  title: Text(_titleName(t)),
                  subtitle: () {
                    final holder = c.seats
                        .where((s) =>
                            s.category == t.category && s.title == t.name)
                        .firstOrNull;
                    return t.isOfficer && holder != null
                        ? Text(tr(context, 'Now ${holder.name}',
                            'Sasa ${holder.name}'))
                        : null;
                  }(),
                  onTap: () => Navigator.of(context).pop(t),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _appoint() async {
    final c = _c!;
    final person = await Navigator.of(context)
        .push<(String, String, String)>(MaterialPageRoute(
      builder: (_) => _CandidatePicker(committeeId: c.id),
    ));
    if (person == null || !mounted) return;
    final t = await _chooseTitle(
        tr(context, '${person.$2} as…', '${person.$2} kama…'));
    if (t == null || !mounted) return;
    await _run(() => _repo.setSeat(c.id, person.$1, t.id),
        '${person.$2} is ${t.name}.', '${person.$2} ni ${_titleName(t)}.');
  }

  Future<void> _seatMenu(CommitteeSeat s) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(s.name,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            if (s.personId != null)
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: Text(
                    tr(context, 'Open their profile', 'Fungua wasifu wake')),
                onTap: () => Navigator.of(context).pop('open'),
              ),
            ListTile(
              leading: const Icon(Icons.swap_horiz_rounded),
              title: Text(
                  tr(context, 'Change their seat', 'Badilisha nafasi yake')),
              onTap: () => Navigator.of(context).pop('title'),
            ),
            ListTile(
              leading: const Icon(Icons.event_busy_outlined),
              title: Text(tr(context, 'End their seat', 'Maliza nafasi yake')),
              subtitle: Text(tr(context, 'It stays in the history.',
                  'Inabaki kwenye historia.')),
              onTap: () => Navigator.of(context).pop('end'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case 'open':
        context.pushNamed(DirectoryPersonScreen.routeName,
            queryParameters: {'id': s.personId!});
      case 'title':
        final t =
            await _chooseTitle(tr(context, '${s.name} as…', '${s.name} kama…'));
        if (t == null || !mounted) return;
        await _run(() => _repo.setSeat(_c!.id, s.personId!, t.id),
            '${s.name} is ${t.name}.', '${s.name} ni ${_titleName(t)}.');
      case 'end':
        await _run(() => _repo.endSeat(s.seatId!),
            "${s.name}'s seat has ended.", 'Nafasi ya ${s.name} imemalizika.');
    }
  }

  Future<void> _edit() async {
    final c = _c!;
    final r = await showModalBottomSheet<(String, String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CommitteeForm(
          name: c.name, type: c.type, description: c.description),
    );
    if (r == null || !mounted) return;
    await _run(
        () => _repo
            .save(c.unitId, id: c.id, name: r.$1, type: r.$2, description: r.$3)
            .then((_) {}),
        'Saved.',
        'Imehifadhiwa.');
  }

  Future<void> _setActive(bool active) async {
    final c = _c!;
    if (!active) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr(context, 'Close ${c.name}?', 'Funga ${c.name}?')),
          content: Text(tr(
              context,
              'Every seat ends. They stay in its history.',
              'Nafasi zote zinamalizika. Zinabaki kwenye historia yake.')),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(tr(context, 'Cancel', 'Ghairi'))),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(tr(context, 'Close', 'Funga'))),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    await _run(
        () => _repo.setActive(c.id, active),
        active ? '${c.name} is open again.' : '${c.name} is closed.',
        active ? '${c.name} imefunguliwa tena.' : '${c.name} imefungwa.');
  }

  Widget _seatRow(CommitteeSeat s, bool manage) {
    final c = OnbColors.of(context);
    final officer = s.category != 'custom';
    return InkWell(
      onTap: _busy
          ? null
          : manage
              ? () => _seatMenu(s)
              : s.personId == null
                  ? null
                  : () => context.pushNamed(DirectoryPersonScreen.routeName,
                      queryParameters: {'id': s.personId!}),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration:
            BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor:
                  officer ? c.primary : c.primary.withValues(alpha: 0.12),
              child: Text(
                s.name.isEmpty ? '?' : s.name.characters.first.toUpperCase(),
                style: TextStyle(
                    color: officer ? Colors.white : c.primary,
                    fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name,
                      style: TextStyle(
                          color: c.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  Text(
                    [
                      tr(context, s.title,
                          s.titleSw.isEmpty ? s.title : s.titleSw),
                      if (s.since != null)
                        tr(context, 'since ${_date(s.since!)}',
                            'tangu ${_date(s.since!)}'),
                    ].join(' · '),
                    style: TextStyle(color: c.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (manage) Icon(Icons.more_horiz_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = _c;
    final c = OnbColors.of(context);
    final officers =
        m?.seats.where((s) => s.category != 'custom').toList() ?? const [];
    final members =
        m?.seats.where((s) => s.category == 'custom').toList() ?? const [];
    final manage = (m?.canManage ?? false) && (m?.isActive ?? false);
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 2),
          child: Text(text,
              style: TextStyle(
                  color: c.text, fontSize: 17, fontWeight: FontWeight.w700)),
        );
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: m?.name ?? tr(context, 'Committee', 'Kamati'),
      subtitle: m == null
          ? null
          : [
              _typeName(context, m.type),
              m.unit,
              if (!m.isActive) tr(context, 'Closed', 'Imefungwa'),
            ].where((x) => x.isNotEmpty).join(' · '),
      children: [
        if (m == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_busy) const LinearProgressIndicator(),
          if (m.description.isNotEmpty)
            Text(m.description,
                style: TextStyle(color: c.text, fontSize: 14.5)),
          heading(tr(context, 'Officers', 'Viongozi')),
          if (officers.isEmpty)
            Text(tr(context, 'No officers yet.', 'Bado hakuna viongozi.'),
                style: TextStyle(color: c.muted)),
          for (final s in officers) _seatRow(s, manage),
          heading(members.isEmpty
              ? tr(context, 'Members', 'Wajumbe')
              : tr(context, 'Members (${members.length})',
                  'Wajumbe (${members.length})')),
          if (members.isEmpty)
            Text(tr(context, 'No members yet.', 'Bado hakuna wajumbe.'),
                style: TextStyle(color: c.muted)),
          for (final s in members) _seatRow(s, manage),
          if (manage) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _appoint,
              icon: const Icon(Icons.person_add_alt_rounded, size: 18),
              label: Text(tr(context, 'Appoint someone', 'Teua mtu')),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  tr(
                      context,
                      'A new Chairman, Secretary or Treasurer takes over from the one before.',
                      'Mwenyekiti, Katibu au Mweka hazina mpya anachukua nafasi ya aliyekuwepo.'),
                  style: TextStyle(color: c.muted, fontSize: 12.5)),
            ),
          ],
          if (m.history.isNotEmpty) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => setState(() => _showHistory = !_showHistory),
              icon: Icon(
                  _showHistory
                      ? Icons.expand_less_rounded
                      : Icons.history_rounded,
                  size: 18),
              label: Text(_showHistory
                  ? tr(context, 'Hide history', 'Ficha historia')
                  : tr(context, 'History (${m.history.length})',
                      'Historia (${m.history.length})')),
            ),
            if (_showHistory)
              for (final h in m.history)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.history_toggle_off_rounded,
                          size: 18, color: c.muted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${h.name} · ${h.title}',
                                style: TextStyle(
                                    color: c.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                            Text(
                              [
                                if (h.since != null) _date(h.since!),
                                if (h.until != null) _date(h.until!),
                              ].join(' – '),
                              style: TextStyle(color: c.muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ],
          if (m.canManage) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 4,
              children: [
                if (m.isActive)
                  TextButton.icon(
                    onPressed: _busy ? null : _edit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(tr(context, 'Edit', 'Hariri')),
                  ),
                TextButton.icon(
                  onPressed: _busy ? null : () => _setActive(!m.isActive),
                  icon: Icon(
                      m.isActive
                          ? Icons.archive_outlined
                          : Icons.unarchive_outlined,
                      size: 18),
                  label: Text(m.isActive
                      ? tr(context, 'Close the committee', 'Funga kamati')
                      : tr(context, 'Reopen', 'Fungua tena')),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// A committee's name, kind and purpose; pops (name, type, description).
class _CommitteeForm extends StatefulWidget {
  const _CommitteeForm(
      {this.name = '', this.type = 'general', this.description = ''});

  final String name;
  final String type;
  final String description;

  @override
  State<_CommitteeForm> createState() => _CommitteeFormState();
}

class _CommitteeFormState extends State<_CommitteeForm> {
  late final _name = TextEditingController(text: widget.name);
  late final _about = TextEditingController(text: widget.description);
  late String _type = widget.type;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              autofocus: widget.name.isEmpty,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                  labelText: tr(context, 'Name', 'Jina'),
                  hintText: tr(context, 'e.g. Finance committee',
                      'mf. Kamati ya fedha')),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration:
                  InputDecoration(labelText: tr(context, 'Kind', 'Aina')),
              items: [
                for (final t in _types)
                  DropdownMenuItem(
                      value: t, child: Text(_typeName(context, t))),
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _about,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                  labelText: tr(context, 'What it does (optional)',
                      'Inachofanya (si lazima)')),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final name = _name.text.trim();
                if (name.isEmpty) return;
                Navigator.of(context).pop((name, _type, _about.text.trim()));
              },
              child: Text(tr(context, 'Save', 'Hifadhi')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks someone of the committee's unit who has no seat yet.
class _CandidatePicker extends StatefulWidget {
  const _CandidatePicker({required this.committeeId});

  final String committeeId;

  @override
  State<_CandidatePicker> createState() => _CandidatePickerState();
}

class _CandidatePickerState extends State<_CandidatePicker> {
  final _search = TextEditingController();
  List<(String, String, String)>? _list;
  int _asked = 0;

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
    final ask = ++_asked;
    final q = _search.text.trim();
    final r = await runGuarded(
        context,
        () => CommitteesRepository.instance
            .candidates(widget.committeeId, query: q.isEmpty ? null : q));
    if (mounted && ask == _asked) setState(() => _list = r ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
          title: Text(tr(context, 'Choose someone', 'Chagua mtu')),
          backgroundColor: c.bg),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => _load(),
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
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                  tr(context, 'No one matches.', 'Hakuna anayelingana.'),
                  style: TextStyle(color: c.muted)),
            )
          else
            for (final p in _list!)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.$2),
                subtitle: p.$3.isEmpty ? null : Text(p.$3),
                onTap: () => Navigator.of(context).pop(p),
              ),
        ],
      ),
    );
  }
}
