import 'package:flutter/material.dart';

import '/app/router.dart';
import '/directory/directory_repository.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'team_screens.dart';
import 'teams_repository.dart';

String? _q(BuildContext context, String name) {
  try {
    return GoRouterState.of(context).uri.queryParameters[name];
  } catch (_) {
    return null;
  }
}

/// A church's zones and their cells (?church=…; without it, the viewer's
/// own church). Its admins add, rename and close zones, name their leaders
/// and move cells between them (docs/teams.md, "Cells and zones").
class ZonesScreen extends StatefulWidget {
  const ZonesScreen({super.key});

  static const routeName = 'churchZones';
  static const routePath = '/church/zones';

  @override
  State<ZonesScreen> createState() => _ZonesScreenState();
}

class _ZonesScreenState extends State<ZonesScreen> {
  final _repo = TeamsRepository.instance;
  late String _church;
  ChurchZones? _z;
  bool _started = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _church = _q(context, 'church') ??
        OnboardingSession.instance.church?.id ??
        'c-boko';
    _load();
  }

  Future<void> _load() async {
    final z = await runGuarded(context, () => _repo.zones(_church));
    if (mounted) setState(() => _z = z ?? const ChurchZones());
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
      _load();
    }
  }

  Future<String?> _askName(String title, {String initial = ''}) async {
    final ctrl = TextEditingController(text: initial);
    final r = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: tr(context, 'Name', 'Jina')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(ctrl.text.trim()),
              child: Text(tr(context, 'Save', 'Hifadhi'))),
        ],
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => ctrl.dispose());
    return r == null || r.isEmpty ? null : r;
  }

  Future<void> _zoneMenu(ZoneInfo z) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(z.name,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text(z.leader == null
                  ? tr(context, 'Name a leader', 'Weka kiongozi')
                  : tr(context, 'Change the leader', 'Badilisha kiongozi')),
              onTap: () => Navigator.of(context).pop('leader'),
            ),
            if (z.leader != null)
              ListTile(
                leading: const Icon(Icons.person_off_outlined),
                title: Text(tr(context, 'No leader', 'Bila kiongozi')),
                onTap: () => Navigator.of(context).pop('no_leader'),
              ),
            ListTile(
              leading: const Icon(Icons.add_home_work_outlined),
              title: Text(tr(context, 'Add cells to this zone',
                  'Ongeza seli kwenye kanda hii')),
              onTap: () => Navigator.of(context).pop('cells'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(tr(context, 'Rename', 'Badilisha jina')),
              onTap: () => Navigator.of(context).pop('rename'),
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: Text(tr(context, 'Close the zone (its cells stay)',
                  'Funga kanda (seli zake zinabaki)')),
              onTap: () => Navigator.of(context).pop('close'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case 'leader':
        final m =
            await Navigator.of(context).push<DirectoryMember>(MaterialPageRoute(
          builder: (_) => ChurchMemberPicker(churchId: _church),
        ));
        if (m == null || !mounted) return;
        await _run(
            () => _repo.setZoneLeader(z.id, m.personId),
            '${m.name} now leads ${z.name}.',
            '${m.name} sasa anaongoza ${z.name}.');
      case 'no_leader':
        await _run(() => _repo.setZoneLeader(z.id, null),
            '${z.name} has no leader now.', '${z.name} haina kiongozi sasa.');
      case 'cells':
        final cells = await showModalBottomSheet<List<ZoneCell>>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (_) => _CellChooser(cells: [
            ..._z!.unzoned,
            for (final other in _z!.zones)
              if (other.id != z.id) ...other.cells,
          ]),
        );
        if (cells == null || cells.isEmpty || !mounted) return;
        await _run(() async {
          for (final c in cells) {
            await _repo.setCellZone(c.id, z.id);
          }
        }, 'Added to ${z.name}.', 'Zimeongezwa kwenye ${z.name}.');
      case 'rename':
        final name = await _askName(
            tr(context, 'Rename the zone', 'Badilisha jina la kanda'),
            initial: z.name);
        if (name == null || !mounted) return;
        await _run(
            () => _repo
                .saveZone(_church, z.id, name, description: z.description)
                .then((_) {}),
            'Saved.',
            'Imehifadhiwa.');
      case 'close':
        await _run(
            () => _repo.closeZone(z.id),
            '${z.name} is closed. Its cells are in no zone now.',
            '${z.name} imefungwa. Seli zake hazina kanda sasa.');
    }
  }

  Future<void> _cellMenu(ZoneCell cell, String? zoneId) async {
    final zones = _z!.zones;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(
                    tr(context, 'Move ${cell.name} to…',
                        'Hamisha ${cell.name} kwenda…'),
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            for (final z in zones)
              if (z.id != zoneId)
                ListTile(
                    leading: const Icon(Icons.layers_outlined),
                    title: Text(z.name),
                    onTap: () => Navigator.of(context).pop(z.id)),
            if (zoneId != null)
              ListTile(
                  leading: const Icon(Icons.layers_clear_outlined),
                  title: Text(tr(context, 'No zone', 'Bila kanda')),
                  onTap: () => Navigator.of(context).pop('')),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    await _run(() => _repo.setCellZone(cell.id, choice.isEmpty ? null : choice),
        'Moved.', 'Imehamishwa.');
  }

  Widget _cellRow(ZoneCell c, String? zoneId, bool manage) {
    final col = OnbColors.of(context);
    return InkWell(
      onTap: () => context.pushNamed(TeamDetailScreen.routeName,
          queryParameters: {'kind': 'cell', 'id': c.id}),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration:
            BoxDecoration(border: Border(bottom: BorderSide(color: col.line))),
        child: Row(
          children: [
            Icon(Icons.home_work_outlined, color: col.primary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name,
                      style: TextStyle(
                          color: col.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  Text(
                    [
                      if (c.leader != null) c.leader!,
                      tr(context, '${c.members} members',
                          'washirika ${c.members}'),
                      if (c.schedule.isNotEmpty) c.schedule,
                    ].join(' · '),
                    style: TextStyle(color: col.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (manage)
              IconButton(
                tooltip: tr(context, 'Move', 'Hamisha'),
                icon: Icon(Icons.drive_file_move_outline, color: col.muted),
                onPressed: _busy ? null : () => _cellMenu(c, zoneId),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final z = _z;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Zones', 'Kanda'),
      subtitle: tr(
          context,
          'Cells grouped into zones, each with a leader who looks after its cells.',
          'Seli zilizopangwa katika kanda, kila moja na kiongozi anayesimamia seli zake.'),
      children: [
        if (z == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_busy) const LinearProgressIndicator(),
          if (z.canManage)
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () async {
                      final name =
                          await _askName(tr(context, 'New zone', 'Kanda mpya'));
                      if (name == null || !mounted) return;
                      await _run(
                          () =>
                              _repo.saveZone(_church, null, name).then((_) {}),
                          '$name is ready. Add cells to it.',
                          '$name iko tayari. Ongeza seli.');
                    },
              icon: const Icon(Icons.add_rounded),
              label: Text(tr(context, 'New zone', 'Kanda mpya')),
            ),
          if (z.zones.isEmpty && z.unzoned.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(tr(context, 'No cells yet.', 'Bado hakuna seli.'),
                  style: TextStyle(color: c.muted)),
            ),
          for (final zone in z.zones) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(zone.name,
                          style: TextStyle(
                              color: c.text,
                              fontSize: 17,
                              fontWeight: FontWeight.w700)),
                      Text(
                        [
                          zone.leader == null
                              ? tr(context, 'No leader', 'Hakuna kiongozi')
                              : tr(context, 'Led by ${zone.leader!.$2}',
                                  'Inaongozwa na ${zone.leader!.$2}'),
                          (zone.cells.length == 1
                              ? tr(context, '1 cell', 'seli 1')
                              : tr(context, '${zone.cells.length} cells',
                                  'seli ${zone.cells.length}')),
                        ].join(' · '),
                        style: TextStyle(color: c.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (z.canManage)
                  IconButton(
                    tooltip: tr(
                        context, 'Manage ${zone.name}', 'Simamia ${zone.name}'),
                    icon: const Icon(Icons.more_horiz_rounded),
                    onPressed: _busy ? null : () => _zoneMenu(zone),
                  ),
              ],
            ),
            for (final cell in zone.cells) _cellRow(cell, zone.id, z.canManage),
          ],
          if (z.unzoned.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(tr(context, 'In no zone', 'Bila kanda'),
                style: TextStyle(
                    color: c.text, fontSize: 17, fontWeight: FontWeight.w700)),
            for (final cell in z.unzoned) _cellRow(cell, null, z.canManage),
          ],
        ],
      ],
    );
  }
}

/// Splits a cell that has grown (?id=…): a name, the members who move, and
/// their leader.
class SplitCellScreen extends StatefulWidget {
  const SplitCellScreen({super.key});

  static const routeName = 'splitCell';
  static const routePath = '/cell/split';

  @override
  State<SplitCellScreen> createState() => _SplitCellScreenState();
}

class _SplitCellScreenState extends State<SplitCellScreen> {
  final _repo = TeamsRepository.instance;
  final _name = TextEditingController();
  late String _id;
  TeamDetail? _cell;
  final Set<String> _chosen = {};
  String? _leader;
  bool _started = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _id = _q(context, 'id') ?? 'x-bethany';
    runGuarded(context, () => _repo.team(TeamKind.cell, _id)).then((t) {
      if (mounted) setState(() => _cell = t);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _split() async {
    final name = _name.text.trim();
    if (name.isEmpty || _chosen.isEmpty || _leader == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(
              context,
              'Give it a name, choose who moves, and their leader.',
              'Ipe jina, chagua wanaohamia, na kiongozi wao.'))));
      return;
    }
    setState(() => _saving = true);
    final id = await runGuarded(
        context, () => _repo.splitCell(_id, name, _chosen.toList(), _leader!));
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
            context,
            '$name is a new cell with ${_chosen.length} members.',
            '$name ni seli mpya yenye washirika ${_chosen.length}.'))));
    context.pushReplacementNamed(TeamDetailScreen.routeName,
        queryParameters: {'kind': 'cell', 'id': id});
  }

  @override
  Widget build(BuildContext context) {
    final t = _cell;
    final c = OnbColors.of(context);
    final members = [
      for (final m in t?.members ?? const <(String, String, String, bool)>[])
        if (m.$1 != t?.leader?.$1) m
    ];
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Split ${t?.name ?? 'the cell'}',
          'Gawa ${t?.name ?? 'seli'}'),
      subtitle: tr(
          context,
          'A new cell in the same zone, with the same joining rules. Choose who moves and who leads it.',
          'Seli mpya katika kanda hiyo hiyo, yenye kanuni zile zile. Chagua wanaohamia na atakayeiongoza.'),
      bottom: FilledButton(
        onPressed: _saving || t == null ? null : _split,
        child: Text(tr(context, 'Split', 'Gawa')),
      ),
      children: [
        if (t == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
                labelText:
                    tr(context, 'Name of the new cell', 'Jina la seli mpya')),
          ),
          const SizedBox(height: 16),
          Text(tr(context, 'Who moves', 'Wanaohamia'),
              style: TextStyle(
                  color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
          if (members.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  tr(context, 'Only its leader is in this cell.',
                      'Kiongozi wake pekee yuko kwenye seli hii.'),
                  style: TextStyle(color: c.muted)),
            ),
          for (final m in members)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _chosen.contains(m.$1),
              title: Text(m.$2),
              onChanged: (v) => setState(() {
                v == true ? _chosen.add(m.$1) : _chosen.remove(m.$1);
                if (!_chosen.contains(_leader)) _leader = null;
              }),
            ),
          if (_chosen.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(tr(context, 'Their leader', 'Kiongozi wao'),
                style: TextStyle(
                    color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
            RadioGroup<String>(
              groupValue: _leader,
              onChanged: (v) => setState(() => _leader = v),
              child: Column(
                children: [
                  for (final m in members)
                    if (_chosen.contains(m.$1))
                      RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          value: m.$1,
                          title: Text(m.$2)),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _CellChooser extends StatefulWidget {
  const _CellChooser({required this.cells});

  final List<ZoneCell> cells;

  @override
  State<_CellChooser> createState() => _CellChooserState();
}

class _CellChooserState extends State<_CellChooser> {
  final Set<String> _picked = {};

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(tr(context, 'Which cells?', 'Seli zipi?'),
                  style: TextStyle(
                      color: c.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
            ),
            if (widget.cells.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                    tr(context, 'Every cell is in this zone already.',
                        'Seli zote tayari ziko kwenye kanda hii.'),
                    style: TextStyle(color: c.muted)),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final cell in widget.cells)
                    CheckboxListTile(
                      value: _picked.contains(cell.id),
                      title: Text(cell.name),
                      subtitle: cell.leader == null ? null : Text(cell.leader!),
                      onChanged: (v) => setState(() => v == true
                          ? _picked.add(cell.id)
                          : _picked.remove(cell.id)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop([
                    for (final x in widget.cells)
                      if (_picked.contains(x.id)) x
                  ]),
                  child: Text(tr(context, 'Add', 'Ongeza')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks a member of a church (pops a [DirectoryMember]).
class ChurchMemberPicker extends StatefulWidget {
  const ChurchMemberPicker({super.key, required this.churchId});

  final String churchId;

  @override
  State<ChurchMemberPicker> createState() => ChurchMemberPickerState();
}

class ChurchMemberPickerState extends State<ChurchMemberPicker> {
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
            const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()))
          else
            for (final m in _all!)
              if (q.isEmpty || m.name.toLowerCase().contains(q))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(m.name),
                  subtitle: m.titles.isEmpty ? null : Text(m.titles.join(', ')),
                  onTap: () => Navigator.of(context).pop(m),
                ),
        ],
      ),
    );
  }
}
