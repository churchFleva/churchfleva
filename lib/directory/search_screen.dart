part of 'directory_screens.dart';

/// Searches the Directory (`/directory/search`): churches by name or town,
/// places in the tree, leaders by name, title or where they serve
/// ("pastor boko"), and the people of the viewer's own church. Every word
/// must match, in any order. What the viewer may not see never arrives.
class DirectorySearchScreen extends StatefulWidget {
  const DirectorySearchScreen({super.key});

  static const routeName = 'directorySearch';
  static const routePath = '/directory/search';

  @override
  State<DirectorySearchScreen> createState() => _DirectorySearchScreenState();
}

class _DirectorySearchScreenState extends State<DirectorySearchScreen> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  Timer? _wait;
  DirectorySearchResult? _result;
  bool _searching = false;
  int _asked = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_query.text.isNotEmpty) return;
    try {
      final q = GoRouterState.of(context).uri.queryParameters['q'];
      if (q != null && q.isNotEmpty) {
        _query.text = q;
        _search();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _wait?.cancel();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 300), _search);
    setState(() {});
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    final ask = ++_asked;
    if (q.replaceAll(RegExp(r'\s'), '').length < 2) {
      setState(() {
        _result = null;
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final r =
        await runGuarded(context, () => DirectoryRepository.instance.search(q));
    if (!mounted || ask != _asked) return;
    setState(() {
      _searching = false;
      _result = r ?? DirectorySearchResult(query: q);
    });
  }

  void _try(String q) {
    _query.text = q;
    _query.selection = TextSelection.collapsed(offset: q.length);
    _search();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final r = _result;
    final typed = _query.text.trim().isNotEmpty;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Search', 'Tafuta'),
      subtitle: tr(
          context, 'Churches, places and people', 'Makanisa, maeneo na watu'),
      children: [
        TextField(
          key: const Key('directorySearchField'),
          controller: _query,
          focusNode: _focus,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _changed,
          onSubmitted: (_) {
            _wait?.cancel();
            _search();
          },
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: tr(context, 'A church, a town, a name or a title',
                'Kanisa, mji, jina au cheo'),
            suffixIcon: typed
                ? IconButton(
                    tooltip: tr(context, 'Clear', 'Futa'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _query.clear();
                      _changed('');
                      _focus.requestFocus();
                    },
                  )
                : null,
          ),
        ),
        if (_searching) const LinearProgressIndicator(minHeight: 2),
        if (r == null) ...[
          const SizedBox(height: 18),
          Text(tr(context, 'Try', 'Jaribu'),
              style: TextStyle(
                  color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final (en, sw) in const [
                ('pastor', 'mchungaji'),
                ('bishop', 'askofu'),
                ('elder', 'mzee'),
                ('Dar es Salaam', 'Dar es Salaam'),
              ])
                ActionChip(
                    label: Text(tr(context, en, sw)),
                    onPressed: () => _try(en)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
              tr(
                  context,
                  'Every word must match, in any order: "pastor boko" finds Boko\'s pastors. '
                      'People of other churches show here only if they hold a title.',
                  'Kila neno lilingane, kwa mpangilio wowote: "pastor boko" inapata wachungaji wa Boko. '
                      'Watu wa makanisa mengine wanaonekana hapa tu kama wana cheo.'),
              style: TextStyle(color: c.muted, fontSize: 13.5)),
        ] else if (r.isEmpty && !_searching)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(
                tr(context, 'Nothing matches "${r.query}".',
                    'Hakuna kinacholingana na "${r.query}".'),
                style: TextStyle(color: c.muted)),
          )
        else ...[
          if (r.churches.isNotEmpty) ...[
            _Section(tr(context, 'Churches', 'Makanisa')),
            for (final (id, name, town, parent, mine) in r.churches)
              _NavRow(
                icon: Icons.church_outlined,
                title: name,
                subtitle: [
                  if (mine) tr(context, 'Your church', 'Kanisa lako'),
                  if (town.isNotEmpty) town,
                  if (parent.isNotEmpty && !town.contains(parent)) parent,
                ].join(' · '),
                onTap: () => _openUnit(context, id),
              ),
          ],
          if (r.places.isNotEmpty) ...[
            _Section(tr(context, 'Places', 'Maeneo')),
            for (final (id, name, level, parent) in r.places)
              _NavRow(
                icon: Icons.account_tree_outlined,
                title: name,
                subtitle: [level, if (parent.isNotEmpty) parent].join(' · '),
                onTap: () => _openUnit(context, id),
              ),
          ],
          if (r.leaders.isNotEmpty) ...[
            _Section(tr(context, 'Leaders', 'Viongozi')),
            for (final (id, name, title, where, more) in r.leaders)
              _NavRow(
                leading: _Initials(name: name),
                title: name,
                subtitle: [
                  '$title · $where',
                  if (more > 0) tr(context, '+$more more', '+$more zaidi'),
                ].join(' '),
                onTap: () => _openPerson(context, id),
              ),
          ],
          if (r.members.isNotEmpty) ...[
            _Section(tr(context, 'In your church', 'Katika kanisa lako')),
            for (final (id, name) in r.members)
              _NavRow(
                leading: _Initials(name: name),
                title: name,
                onTap: () => _openPerson(context, id),
              ),
          ],
        ],
      ],
    );
  }
}

/// Looks like a search field; opens the search.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Semantics(
      button: true,
      label: tr(context, 'Search the directory', 'Tafuta kwenye orodha'),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.pushNamed(DirectorySearchScreen.routeName),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    tr(context, 'Search churches, places and people',
                        'Tafuta makanisa, maeneo na watu'),
                    style: TextStyle(color: c.muted, fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.isEmpty
        ? '?'
        : (parts.first.characters.first +
                (parts.length > 1 ? parts.last.characters.first : ''))
            .toUpperCase();
    return CircleAvatar(
      radius: 18,
      backgroundColor: c.primary.withValues(alpha: 0.12),
      child: Text(letters,
          style: TextStyle(
              color: c.primary, fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }
}
