import 'package:flutter/material.dart';

import '/app/router.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'structure_repository.dart';

String? _q(BuildContext context, String name) {
  try {
    return GoRouterState.of(context).uri.queryParameters[name];
  } catch (_) {
    return null;
  }
}

/// An organisation's tree, one step at a time (?domain=…&unit=…&name=…;
/// without a unit, the top). Its admins rename levels; they and a unit's
/// admins add units below, rename, move and close them, and move churches
/// between units (docs/org-structure.md, "Managing the tree").
class StructureScreen extends StatefulWidget {
  const StructureScreen({super.key});

  static const routeName = 'organisationStructure';
  static const routePath = '/organisation/structure';

  @override
  State<StructureScreen> createState() => _StructureScreenState();
}

class _StructureScreenState extends State<StructureScreen> {
  final _repo = StructureRepository.instance;
  late String _domain;
  String? _unit;
  String _org = '';
  OrgStructure? _s;
  bool _started = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _domain = _q(context, 'domain') ?? 'preview';
    _unit = _q(context, 'unit');
    _org = _q(context, 'name') ?? '';
    _load();
  }

  Future<void> _load() async {
    final s = await runGuarded(
        context, () => _repo.structure(_domain, unitId: _unit));
    if (mounted && s != null) setState(() => _s = s);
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

  Future<void> _open(String unitId) async {
    await context.pushNamed(StructureScreen.routeName, queryParameters: {
      'domain': _domain,
      'unit': unitId,
      if (_org.isNotEmpty) 'name': _org
    });
    if (mounted) _load();
  }

  String _levelName(OrgLevel l) =>
      tr(context, l.label, l.labelSw.isEmpty ? l.label : l.labelSw);

  Future<void> _renameLevel(OrgLevel l) async {
    final r = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NameForm(
        title: tr(context, 'Rename the level', 'Badilisha jina la ngazi'),
        first: (tr(context, 'Name in English', 'Jina kwa Kiingereza'), l.label),
        second: (
          tr(context, 'Name in Swahili', 'Jina kwa Kiswahili'),
          l.labelSw
        ),
      ),
    );
    if (r == null || !mounted) return;
    await _run(
        () => _repo.renameLevel(l.id, r.$1, r.$2),
        'Every ${l.label} is now called ${r.$1}.',
        'Kila ${l.label} sasa inaitwa ${r.$1}.');
  }

  Future<void> _addUnit(OrgLevel level) async {
    final r = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NameForm(
        title: tr(context, 'New ${level.label}', '${_levelName(level)} mpya'),
        first: (tr(context, 'Name', 'Jina'), ''),
        second: (tr(context, 'Where (optional)', 'Mahali (si lazima)'), ''),
      ),
    );
    if (r == null || !mounted) return;
    await _run(
        () => _repo
            .saveUnit(_domain, parentId: _unit, name: r.$1, location: r.$2)
            .then((_) {}),
        '${r.$1} is added.',
        '${r.$1} imeongezwa.');
  }

  Future<void> _edit(OrgUnitInfo u) async {
    final r = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NameForm(
        title: tr(context, 'Edit ${u.name}', 'Hariri ${u.name}'),
        first: (tr(context, 'Name', 'Jina'), u.name),
        second: (
          tr(context, 'Where (optional)', 'Mahali (si lazima)'),
          u.location
        ),
      ),
    );
    if (r == null || !mounted) return;
    await _run(
        () => _repo
            .saveUnit(_domain,
                unitId: u.id, name: r.$1, location: r.$2, code: u.code)
            .then((_) {}),
        'Saved.',
        'Imehifadhiwa.');
  }

  Future<void> _move(String unitId, String name) async {
    setState(() => _busy = true);
    final targets = await runGuarded(context, () => _repo.moveTargets(unitId));
    if (!mounted) return;
    setState(() => _busy = false);
    if (targets == null) return;
    final to = await showModalBottomSheet<(String, String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                  title: Text(
                      tr(context, 'Move $name to…', 'Hamisha $name kwenda…'),
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              if (targets.isEmpty)
                ListTile(
                    title: Text(tr(
                        context,
                        'There is nowhere else you run to move it to.',
                        'Hakuna sehemu nyingine unayoisimamia ya kulihamishia.'))),
              for (final t in targets)
                ListTile(
                  leading: const Icon(Icons.account_tree_outlined),
                  title: Text(t.$2),
                  subtitle: t.$3.isEmpty ? null : Text(t.$3),
                  onTap: () => Navigator.of(context).pop(t),
                ),
            ],
          ),
        ),
      ),
    );
    if (to == null || !mounted) return;
    await _run(() => _repo.moveUnit(unitId, to.$1),
        '$name is now under ${to.$2}.', '$name sasa iko chini ya ${to.$2}.');
  }

  Future<void> _childMenu(OrgChild c) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(c.name,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            ListTile(
              leading: const Icon(Icons.drive_file_move_outline),
              title: Text(tr(context, 'Move', 'Hamisha')),
              onTap: () => Navigator.of(context).pop('move'),
            ),
            if (!c.isChurch && c.isActive)
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(tr(context, 'Close', 'Funga')),
                subtitle: Text(tr(context, 'Only when nothing is below it.',
                    'Pale tu ambapo hakuna kitu chini yake.')),
                onTap: () => Navigator.of(context).pop('close'),
              ),
            if (!c.isChurch && !c.isActive)
              ListTile(
                leading: const Icon(Icons.unarchive_outlined),
                title: Text(tr(context, 'Reopen', 'Fungua tena')),
                onTap: () => Navigator.of(context).pop('reopen'),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case 'move':
        await _move(c.id, c.name);
      case 'close':
        await _run(() => _repo.closeUnit(c.id), '${c.name} is closed.',
            '${c.name} imefungwa.');
      case 'reopen':
        await _run(() => _repo.reopenUnit(c.id), '${c.name} is open again.',
            '${c.name} imefunguliwa tena.');
    }
  }

  Widget _levels(OrgStructure s) {
    final c = OnbColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr(context, 'Levels', 'Ngazi'),
              style: TextStyle(
                  color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          for (final l in s.levels)
            InkWell(
              onTap: s.canRenameLevels && !_busy ? () => _renameLevel(l) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: c.primary, shape: BoxShape.circle),
                      child: Text('${l.number}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_levelName(l),
                          style: TextStyle(
                              color: c.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                    Text('${l.units}',
                        style: TextStyle(color: c.muted, fontSize: 13)),
                    if (s.canRenameLevels) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.edit_outlined, size: 16, color: c.muted),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _childRow(OrgChild ch) {
    final c = OnbColors.of(context);
    final facts = [
      if (ch.isChurch && ch.location.isNotEmpty) ch.location,
      if (!ch.isChurch && ch.units > ch.churches)
        tr(context, '${ch.units - ch.churches} below',
            '${ch.units - ch.churches} chini yake'),
      if (!ch.isChurch)
        ch.churches == 1
            ? tr(context, '1 church', 'kanisa 1')
            : tr(context, '${ch.churches} churches', 'makanisa ${ch.churches}'),
      if (!ch.isActive) tr(context, 'Closed', 'Imefungwa'),
    ];
    return InkWell(
      onTap: _busy ? null : () => _open(ch.id),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration:
            BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          children: [
            Icon(
                ch.isChurch
                    ? Icons.church_outlined
                    : Icons.account_tree_outlined,
                color: ch.isActive ? c.primary : c.muted,
                size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ch.name,
                      style: TextStyle(
                          color: ch.isActive ? c.text : c.muted,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  if (facts.isNotEmpty)
                    Text(facts.join(' · '),
                        style: TextStyle(color: c.muted, fontSize: 13)),
                ],
              ),
            ),
            IconButton(
              tooltip: tr(context, 'Manage ${ch.name}', 'Simamia ${ch.name}'),
              icon: Icon(Icons.more_horiz_rounded, color: c.muted),
              onPressed: _busy ? null : () => _childMenu(ch),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final c = OnbColors.of(context);
    final u = s?.unit;
    final below = s?.childLevel;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: u?.name ??
          (_org.isEmpty
              ? tr(context, 'Structure', 'Muundo')
              : tr(context, '$_org structure', 'Muundo wa $_org')),
      subtitle: u == null
          ? tr(
              context,
              'Levels and units, from the top down. Tap a unit to open it.',
              'Ngazi na vitengo, kutoka juu kwenda chini. Gusa kitengo kukifungua.')
          : [
              u.level,
              if (u.location.isNotEmpty) u.location,
              if (!u.isActive) tr(context, 'Closed', 'Imefungwa')
            ].join(' · '),
      children: [
        if (s == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_busy) const LinearProgressIndicator(),
          if (s.path.isNotEmpty)
            Wrap(
              spacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (id, name, canOpen) in s.path) ...[
                  ActionChip(
                    label: Text(name, style: const TextStyle(fontSize: 12.5)),
                    visualDensity: VisualDensity.compact,
                    onPressed: canOpen && !_busy ? () => _open(id) : null,
                  ),
                  Icon(Icons.chevron_right_rounded, size: 16, color: c.muted),
                ],
              ],
            ),
          if (u == null) _levels(s),
          if (u != null)
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : () => _edit(u),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(tr(context, 'Edit', 'Hariri')),
                ),
                if (u.canMove)
                  TextButton.icon(
                    onPressed: _busy ? null : () => _move(u.id, u.name),
                    icon: const Icon(Icons.drive_file_move_outline, size: 18),
                    label: Text(tr(context, 'Move', 'Hamisha')),
                  ),
              ],
            ),
          if (below != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(_levelName(below),
                      style: TextStyle(
                          color: c.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w700)),
                ),
                Text('${s.children.where((x) => x.isActive).length}',
                    style: TextStyle(color: c.muted)),
              ],
            ),
            if (s.children.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    tr(context, 'Nothing here yet.', 'Bado hakuna kitu hapa.'),
                    style: TextStyle(color: c.muted)),
              ),
            for (final ch in s.children) _childRow(ch),
            const SizedBox(height: 12),
            if (below.isChurchLevel)
              Text(
                  tr(
                      context,
                      'Churches join through a church request. Move them here between units.',
                      'Makanisa yanajiunga kwa ombi la kanisa. Yahamishe hapa kati ya vitengo.'),
                  style: TextStyle(color: c.muted, fontSize: 12.5))
            else if (u == null || u.isActive)
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _addUnit(below),
                icon: const Icon(Icons.add_rounded),
                label: Text(tr(context, 'Add a ${below.label}',
                    'Ongeza ${_levelName(below)}')),
              ),
          ],
        ],
      ],
    );
  }
}

/// Two fields; pops (first, second).
class _NameForm extends StatefulWidget {
  const _NameForm(
      {required this.title, required this.first, required this.second});

  final String title;
  final (String, String) first;
  final (String, String) second;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _a = TextEditingController(text: widget.first.$2);
  late final _b = TextEditingController(text: widget.second.$2);

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: _a,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: widget.first.$1),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _b,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: widget.second.$1),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final a = _a.text.trim();
              if (a.isEmpty) return;
              Navigator.of(context).pop((a, _b.text.trim()));
            },
            child: Text(tr(context, 'Save', 'Hifadhi')),
          ),
        ],
      ),
    );
  }
}
