part of 'directory_screens.dart';

/// Reads the phone's position for distances; tests replace it.
Future<LatLng?> Function() directoryPosition = currentPosition;

/// The kinds of leader listed across part of the tree.
const directoryLeaderKinds = [
  'oversight_episcopal',
  'pastoral_position',
  'elder',
  'deacon',
  'administrative'
];

String directoryKindName(BuildContext context, String kind) => switch (kind) {
      'oversight_episcopal' => tr(context, 'Bishops', 'Maaskofu'),
      'pastoral_position' => tr(context, 'Pastors', 'Wachungaji'),
      'elder' => tr(context, 'Elders', 'Wazee wa kanisa'),
      'deacon' => tr(context, 'Deacons', 'Mashemasi'),
      _ => tr(context, 'Officers', 'Maafisa'),
    };

String _km(double km) => km < 1
    ? '${(km * 1000).round()} m'
    : km < 10
        ? '${km.toStringAsFixed(1)} km'
        : '${km.round()} km';

/// The units or churches below one, with "Nearest first" when they are
/// churches with known places.
class _ChildrenList extends StatefulWidget {
  const _ChildrenList({required this.children});

  final List<DirectoryChild> children;

  @override
  State<_ChildrenList> createState() => _ChildrenListState();
}

class _ChildrenListState extends State<_ChildrenList> {
  LatLng? _here;
  bool _locating = false;

  double? _distance(DirectoryChild x) =>
      _here == null || x.latitude == null || x.longitude == null
          ? null
          : kmBetween(_here!, LatLng(x.latitude!, x.longitude!));

  Future<void> _locate() async {
    setState(() => _locating = true);
    final here = await directoryPosition();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _here = here;
    });
    if (here == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(context, "Your location is off or wasn't allowed.",
              'Mahali ulipo pamezimwa au hapakuruhusiwa.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final all = widget.children;
    final churches = all.isNotEmpty && all.first.isChurch;
    final placed = all.any((x) => x.latitude != null);
    final list = [...all];
    if (_here != null) {
      list.sort((a, b) => (_distance(a) ?? double.infinity)
          .compareTo(_distance(b) ?? double.infinity));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
                child: _Section(churches
                    ? tr(context, 'Churches', 'Makanisa')
                    : all.first.level)),
            if (churches && placed)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _locating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton.icon(
                        onPressed: _here == null
                            ? _locate
                            : () => setState(() => _here = null),
                        icon: Icon(
                            _here == null
                                ? Icons.near_me_outlined
                                : Icons.sort_by_alpha_rounded,
                            size: 18),
                        label: Text(_here == null
                            ? tr(context, 'Nearest first', 'Karibu kwanza')
                            : tr(context, 'By name', 'Kwa jina')),
                      ),
              ),
          ],
        ),
        for (final x in list)
          _NavRow(
            icon: x.isChurch
                ? Icons.church_outlined
                : Icons.account_tree_outlined,
            title: x.name,
            subtitle: x.isChurch
                ? [
                    if (_distance(x) != null)
                      tr(context, '${_km(_distance(x)!)} away',
                          '${_km(_distance(x)!)} kutoka hapa'),
                    if (x.seniorPastor.isNotEmpty) x.seniorPastor,
                    if (x.city.isNotEmpty) x.city,
                  ].join(' · ')
                : x.churches == 1
                    ? tr(context, '1 church', 'Kanisa 1')
                    : tr(context, '${x.churches} churches',
                        'Makanisa ${x.churches}'),
            onTap: () => _openUnit(context, x.id),
          ),
        if (_here != null &&
            list.any((x) => x.isChurch && _distance(x) == null))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
                tr(context, "Churches without a place on the map are last.",
                    'Makanisa yasiyo na mahali kwenye ramani yako mwisho.'),
                style: TextStyle(color: c.muted, fontSize: 12.5)),
          ),
      ],
    );
  }
}

/// Chips that list leaders of one kind across a unit and everything below
/// it: "all pastors in a province".
class _LeaderKinds extends StatelessWidget {
  const _LeaderKinds({required this.unit});

  final DirectoryUnit unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(tr(context, 'Everyone across ${unit.name}',
            'Wote katika ${unit.name}')),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final k in directoryLeaderKinds)
              ActionChip(
                avatar: const Icon(Icons.badge_outlined, size: 18),
                label: Text(directoryKindName(context, k)),
                onPressed: () => context.pushNamed(
                    DirectoryLeadersScreen.routeName,
                    queryParameters: {
                      'unit': unit.id,
                      'kind': k,
                      'name': unit.name
                    }),
              ),
          ],
        ),
      ],
    );
  }
}

/// Leaders of one kind at a unit and below (?unit=…&kind=…&name=…),
/// grouped by where they serve, with a search.
class DirectoryLeadersScreen extends StatefulWidget {
  const DirectoryLeadersScreen({super.key});

  static const routeName = 'directoryLeaders';
  static const routePath = '/directory/leaders';

  @override
  State<DirectoryLeadersScreen> createState() => _DirectoryLeadersScreenState();
}

class _DirectoryLeadersScreenState extends State<DirectoryLeadersScreen> {
  final _search = TextEditingController();
  String _unit = 'u-national';
  String _kind = 'pastoral_position';
  String _name = '';
  List<DirectoryRoleHolder>? _list;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    try {
      final q = GoRouterState.of(context).uri.queryParameters;
      _unit = q['unit'] ?? _unit;
      _kind = q['kind'] ?? _kind;
      _name = q['name'] ?? '';
    } catch (_) {}
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _list = null);
    final r = await runGuarded(context,
        () => DirectoryRepository.instance.leadersOfKind(_unit, _kind));
    if (mounted) setState(() => _list = r ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final q = _search.text.trim().toLowerCase();
    final shown = [
      for (final l in _list ?? const <DirectoryRoleHolder>[])
        if (q.isEmpty ||
            l.name.toLowerCase().contains(q) ||
            l.unit.toLowerCase().contains(q))
          l
    ];
    final byPlace = <String, List<DirectoryRoleHolder>>{};
    for (final l in shown) {
      (byPlace[l.unit] ??= []).add(l);
    }
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: _name.isEmpty
          ? directoryKindName(context, _kind)
          : tr(context, '${directoryKindName(context, _kind)} in $_name',
              '${directoryKindName(context, _kind)} wa $_name'),
      subtitle: _list == null
          ? null
          : shown.length == 1
              ? tr(context, '1 person', 'mtu 1')
              : tr(context, '${shown.length} people', 'watu ${shown.length}'),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final k in directoryLeaderKinds)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(directoryKindName(context, k)),
                    selected: k == _kind,
                    onSelected: (_) {
                      if (k == _kind) return;
                      _kind = k;
                      _load();
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: tr(context, 'Name or place', 'Jina au mahali')),
        ),
        if (_list == null)
          const _Loading()
        else if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
                tr(context, 'No one listed.', 'Hakuna aliyeorodheshwa.'),
                style: TextStyle(color: c.muted)),
          )
        else
          for (final e in byPlace.entries) ...[
            InkWell(
              onTap: () => _openUnit(context, e.value.first.unitId),
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Row(
                  children: [
                    Icon(
                        e.value.first.churchId == null
                            ? Icons.account_tree_outlined
                            : Icons.church_outlined,
                        size: 18,
                        color: c.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(e.key,
                          style: TextStyle(
                              color: c.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                    ),
                    Text(e.value.first.level,
                        style: TextStyle(color: c.muted, fontSize: 12.5)),
                  ],
                ),
              ),
            ),
            for (final l in e.value)
              _NavRow(
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: c.primary.withValues(alpha: 0.12),
                  child: Text(
                      l.name.isEmpty
                          ? '?'
                          : l.name.characters.first.toUpperCase(),
                      style: TextStyle(
                          color: c.primary, fontWeight: FontWeight.w700)),
                ),
                title: l.name,
                subtitle: [
                  tr(context, l.title, l.titleSw ?? l.title),
                  if (l.external) tr(context, 'No account', 'Hana akaunti'),
                ].join(' · '),
                onTap: l.personId == null
                    ? null
                    : () => _openPerson(context, l.personId!),
              ),
          ],
      ],
    );
  }
}
