import 'package:flutter/material.dart';

import '/app/router.dart';
import '/directory/directory_repository.dart';
import '/directory/directory_screens.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import '/teams/zones_screens.dart';
import 'member_screens.dart';
import 'members_repository.dart';

String? _q(BuildContext context, String name) {
  try {
    return GoRouterState.of(context).uri.queryParameters[name];
  } catch (_) {
    return null;
  }
}

/// A church's households (?church=…; without it, the viewer's own church):
/// search them by family name or anyone in them, and start new ones
/// (docs/households.md).
class HouseholdsScreen extends StatefulWidget {
  const HouseholdsScreen({super.key});

  static const routeName = 'churchHouseholds';
  static const routePath = '/church/households';

  @override
  State<HouseholdsScreen> createState() => _HouseholdsScreenState();
}

class _HouseholdsScreenState extends State<HouseholdsScreen> {
  final _repo = MembersRepository.instance;
  final _search = TextEditingController();
  late String _church;
  List<HouseholdSummary>? _list;
  bool _started = false;
  int _asked = 0;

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

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final ask = ++_asked;
    final text = _search.text.trim();
    final r = await runGuarded(context,
        () => _repo.households(_church, search: text.isEmpty ? null : text));
    if (mounted && ask == _asked) setState(() => _list = r ?? const []);
  }

  Future<void> _open(String id) async {
    await context
        .pushNamed(HouseholdScreen.routeName, queryParameters: {'id': id});
    if (mounted) _load();
  }

  Future<void> _new() async {
    final r = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _HouseholdForm(),
    );
    if (r == null || !mounted) return;
    final id = await runGuarded(context,
        () => _repo.saveHousehold(_church, null, name: r.$1, area: r.$2));
    if (id == null || !mounted) return;
    await _open(id);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final list = _list;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Households', 'Familia'),
      subtitle: tr(
          context,
          'Every family at the church, with relatives who aren\'t members. Heads and spouses look after the children.',
          'Kila familia kanisani, pamoja na ndugu wasio washirika. Wakuu wa familia na wenzi wao huwalea watoto.'),
      bottom: FilledButton.icon(
        onPressed: _new,
        icon: const Icon(Icons.add_rounded),
        label: Text(tr(context, 'New household', 'Familia mpya')),
      ),
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => _load(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: tr(context, 'Family or person', 'Familia au mtu'),
          ),
        ),
        const SizedBox(height: 8),
        if (list == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
                _search.text.trim().isEmpty
                    ? tr(context, 'No households yet.', 'Bado hakuna familia.')
                    : tr(context, 'No household matches.',
                        'Hakuna familia inayolingana.'),
                style: TextStyle(color: c.muted)),
          )
        else
          for (final h in list)
            InkWell(
              onTap: () => _open(h.id),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.line))),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: c.primary.withValues(alpha: 0.12),
                      child: Icon(Icons.family_restroom_rounded,
                          color: c.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.name,
                              style: TextStyle(
                                  color: c.text,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          Text(
                            [
                              if (h.head != null)
                                tr(context, 'Head: ${h.head}',
                                    'Mkuu: ${h.head}'),
                              h.people == 1
                                  ? tr(context, '1 person', 'mtu 1')
                                  : tr(context, '${h.people} people',
                                      'watu ${h.people}'),
                              if (h.area.isNotEmpty) h.area,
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

/// One household (?id=…): its people, how they're related, and who is a
/// member. The church's admins add members and relatives, change
/// relationships and the head, and close it; someone in it sees it without
/// phone numbers.
class HouseholdScreen extends StatefulWidget {
  const HouseholdScreen({super.key});

  static const routeName = 'churchHousehold';
  static const routePath = '/church/household';

  @override
  State<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends State<HouseholdScreen> {
  final _repo = MembersRepository.instance;
  late String _id;
  Household? _h;
  bool _started = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _id = _q(context, 'id') ?? 'f-mollel';
    _load();
  }

  Future<void> _load() async {
    final h = await runGuarded(context, () => _repo.household(_id));
    if (mounted && h != null) setState(() => _h = h);
  }

  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  Future<bool> _run(
      Future<void> Function() action, String en, String sw) async {
    setState(() => _busy = true);
    final ok = await runGuarded(context, () async {
      await action();
      return true;
    });
    if (!mounted) return false;
    setState(() => _busy = false);
    if (ok == true) {
      _say(en, sw);
      await _load();
    }
    return ok == true;
  }

  Future<String?> _chooseRelationship(String title, {String? current}) =>
      showModalBottomSheet<String>(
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
                    title: Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w700))),
                for (final r in householdRelationships)
                  ListTile(
                    title: Text(relationshipName(context, r)),
                    trailing:
                        r == current ? const Icon(Icons.check_rounded) : null,
                    onTap: () => Navigator.of(context).pop(r),
                  ),
              ],
            ),
          ),
        ),
      );

  Future<void> _addMember() async {
    final h = _h!;
    final m =
        await Navigator.of(context).push<DirectoryMember>(MaterialPageRoute(
      builder: (_) => ChurchMemberPicker(churchId: h.churchId),
    ));
    if (m == null || !mounted) return;
    final rel = await _chooseRelationship(tr(
        context, 'How is ${m.name} related?', '${m.name} ana uhusiano gani?'));
    if (rel == null || !mounted) return;
    await _run(() => _repo.addHouseholdMember(h.id, m.personId, rel),
        '${m.name} is in ${h.name}.', '${m.name} yuko kwenye ${h.name}.');
  }

  Future<void> _addRelative() async {
    final r = await showModalBottomSheet<(String, String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _RelativeForm(),
    );
    if (r == null || !mounted) return;
    await _run(() => _repo.addRelative(_h!.id, r.$1, r.$2, phone: r.$3),
        '${r.$1} is in ${_h!.name}.', '${r.$1} yuko kwenye ${_h!.name}.');
  }

  Future<void> _personMenu(HouseholdPerson p) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(p.name,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            if (p.personId != null)
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title:
                    Text(tr(context, 'Open their page', 'Fungua ukurasa wake')),
                onTap: () => Navigator.of(context).pop('open'),
              ),
            if (!p.isHead)
              ListTile(
                leading: const Icon(Icons.star_outline_rounded),
                title: Text(tr(context, 'Make head of the household',
                    'Mfanye mkuu wa familia')),
                onTap: () => Navigator.of(context).pop('head'),
              ),
            ListTile(
              leading: const Icon(Icons.swap_horiz_rounded),
              title: Text(tr(context, 'Change how they\'re related',
                  'Badilisha uhusiano')),
              onTap: () => Navigator.of(context).pop('relationship'),
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_outlined),
              title: Text(tr(
                  context, 'Take out of the household', 'Mtoe kwenye familia')),
              onTap: () => Navigator.of(context).pop('remove'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case 'open':
        _openPerson(p);
      case 'head':
        await _run(() => _repo.setRelationship(p.entryId, 'head'),
            '${p.name} is the head now.', '${p.name} sasa ni mkuu wa familia.');
      case 'relationship':
        final rel = await _chooseRelationship(
            tr(context, 'How is ${p.name} related?',
                '${p.name} ana uhusiano gani?'),
            current: p.relationship);
        if (rel == null || rel == p.relationship || !mounted) return;
        await _run(() => _repo.setRelationship(p.entryId, rel), 'Saved.',
            'Imehifadhiwa.');
      case 'remove':
        await _run(
            () => _repo.removeFromHousehold(p.entryId),
            '${p.name} is out of ${_h!.name}. Their record stays.',
            '${p.name} ametolewa kwenye ${_h!.name}. Taarifa zake zinabaki.');
    }
  }

  void _openPerson(HouseholdPerson p) {
    final h = _h!;
    if (h.canManage && p.isMember) {
      context.pushNamed(MemberScreen.routeName,
          queryParameters: {'church': h.churchId, 'person': p.personId!});
    } else {
      context.pushNamed(DirectoryPersonScreen.routeName,
          queryParameters: {'id': p.personId!});
    }
  }

  Future<void> _edit() async {
    final h = _h!;
    final r = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HouseholdForm(name: h.name, area: h.area),
    );
    if (r == null || !mounted) return;
    await _run(
        () => _repo
            .saveHousehold(h.churchId, h.id,
                name: r.$1, area: r.$2, phone: h.phone)
            .then((_) {}),
        'Saved.',
        'Imehifadhiwa.');
  }

  Future<void> _close() async {
    final h = _h!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Close ${h.name}?', 'Funga ${h.name}?')),
        content: Text(tr(
            context,
            'Everyone leaves the household. Their records stay at the church.',
            'Wote wanatoka kwenye familia. Taarifa zao zinabaki kanisani.')),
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
    setState(() => _busy = true);
    final ok = await runGuarded(context, () async {
      await _repo.closeHousehold(h.id);
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      _say('${h.name} is closed.', '${h.name} imefungwa.');
      context.safePop();
    }
  }

  Widget _person(HouseholdPerson p, bool manage) {
    final c = OnbColors.of(context);
    final tags = [
      relationshipName(context, p.isHead ? 'head' : p.relationship),
      if (p.isMember)
        tr(context, 'Member', 'Mshirika')
      else
        tr(context, 'Not a member', 'Si mshirika'),
      if (p.isMe) tr(context, 'You', 'Wewe'),
      if (p.phone.isNotEmpty) p.phone,
    ];
    return InkWell(
      onTap: _busy
          ? null
          : manage
              ? () => _personMenu(p)
              : p.personId == null
                  ? null
                  : () => _openPerson(p),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration:
            BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor:
                  p.isHead ? c.primary : c.primary.withValues(alpha: 0.12),
              child: Text(
                p.name.isEmpty ? '?' : p.name.characters.first.toUpperCase(),
                style: TextStyle(
                    color: p.isHead ? Colors.white : c.primary,
                    fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: TextStyle(
                          color: c.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  Text(tags.join(' · '),
                      style: TextStyle(color: c.muted, fontSize: 13)),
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
    final h = _h;
    final c = OnbColors.of(context);
    final members = h?.people.where((p) => p.isMember).length ?? 0;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: h?.name ?? tr(context, 'Household', 'Familia'),
      subtitle: h == null
          ? null
          : [
              h.people.length == 1
                  ? tr(context, '1 person', 'mtu 1')
                  : tr(context, '${h.people.length} people',
                      'watu ${h.people.length}'),
              tr(context, '$members members of the church',
                  'washirika $members wa kanisa'),
              if (h.area.isNotEmpty) h.area,
            ].join(' · '),
      children: [
        if (h == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_busy) const LinearProgressIndicator(),
          if (h.people.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: Text(
                  tr(context, 'No one in this household yet.',
                      'Bado hakuna mtu kwenye familia hii.'),
                  style: TextStyle(color: c.muted)),
            ),
          for (final p in h.people) _person(p, h.canManage),
          if (h.canManage) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _addMember,
                  icon: const Icon(Icons.person_add_alt_rounded, size: 18),
                  label: Text(tr(context, 'Add a member', 'Ongeza mshirika')),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _addRelative,
                  icon: const Icon(Icons.diversity_3_rounded, size: 18),
                  label: Text(tr(context, 'Add a relative', 'Ongeza ndugu')),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  tr(
                      context,
                      'A relative who isn\'t a member gets a record at the church, without joining it.',
                      'Ndugu asiye mshirika anapata taarifa kanisani bila kujiunga.'),
                  style: TextStyle(color: c.muted, fontSize: 12.5)),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : _edit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(tr(context, 'Rename or change area',
                      'Badilisha jina au eneo')),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : _close,
                  icon: const Icon(Icons.archive_outlined, size: 18),
                  label:
                      Text(tr(context, 'Close the household', 'Funga familia')),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// A household's name and area; pops (name, area).
class _HouseholdForm extends StatefulWidget {
  const _HouseholdForm({this.name = '', this.area = ''});

  final String name;
  final String area;

  @override
  State<_HouseholdForm> createState() => _HouseholdFormState();
}

class _HouseholdFormState extends State<_HouseholdForm> {
  late final _name = TextEditingController(text: widget.name);
  late final _area = TextEditingController(text: widget.area);

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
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
          TextField(
            controller: _name,
            autofocus: widget.name.isEmpty,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
                labelText: tr(context, 'Family name', 'Jina la familia'),
                hintText:
                    tr(context, 'e.g. Swai family', 'mf. Familia ya Swai')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _area,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
                labelText: tr(context, 'Area (optional)', 'Eneo (si lazima)')),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final name = _name.text.trim();
              if (name.isEmpty) return;
              Navigator.of(context).pop((name, _area.text.trim()));
            },
            child: Text(tr(context, 'Save', 'Hifadhi')),
          ),
        ],
      ),
    );
  }
}

/// A relative who isn't a member; pops (name, relationship, phone).
class _RelativeForm extends StatefulWidget {
  const _RelativeForm();

  @override
  State<_RelativeForm> createState() => _RelativeFormState();
}

class _RelativeFormState extends State<_RelativeForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String _rel = 'son';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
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
            Text(tr(context, 'Add a relative', 'Ongeza ndugu'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                  labelText: tr(context, 'Full name', 'Jina kamili')),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _rel,
              decoration: InputDecoration(
                  labelText: tr(context, 'Related as', 'Uhusiano')),
              items: [
                for (final r in householdRelationships)
                  DropdownMenuItem(
                      value: r, child: Text(relationshipName(context, r))),
              ],
              onChanged: (v) => setState(() => _rel = v ?? _rel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                  labelText:
                      tr(context, 'Phone (optional)', 'Simu (si lazima)')),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final name = _name.text.trim();
                if (name.isEmpty) return;
                Navigator.of(context).pop((name, _rel, _phone.text.trim()));
              },
              child: Text(tr(context, 'Add', 'Ongeza')),
            ),
          ],
        ),
      ),
    );
  }
}
