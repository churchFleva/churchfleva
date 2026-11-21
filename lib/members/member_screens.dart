import 'package:flutter/material.dart';

import '/app/router.dart';
import '/directory/directory_screens.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_repository.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'household_screens.dart';
import 'members_repository.dart';

String _churchFromRoute(BuildContext context) {
  try {
    final c = GoRouterState.of(context).uri.queryParameters['church'];
    if (c != null) return c;
  } catch (_) {}
  return OnboardingSession.instance.church?.id ?? 'c-boko';
}

String? _param(BuildContext context, String name) {
  try {
    return GoRouterState.of(context).uri.queryParameters[name];
  } catch (_) {
    return null;
  }
}

String _fullName(MemberDraft d) =>
    [d.firstName, d.middleName, d.surname].where((s) => s.isNotEmpty).join(' ');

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

String _relationshipName(BuildContext context, String r) =>
    relationshipName(context, r);

/// How someone is related to their household.
String relationshipName(BuildContext context, String r) => switch (r) {
      'head' => tr(context, 'Head', 'Kiongozi wa familia'),
      'spouse' => tr(context, 'Spouse', 'Mwenzi'),
      'husband' => tr(context, 'Husband', 'Mume'),
      'wife' => tr(context, 'Wife', 'Mke'),
      'child' => tr(context, 'Child', 'Mtoto'),
      'son' => tr(context, 'Son', 'Mwana'),
      'daughter' => tr(context, 'Daughter', 'Binti'),
      'parent' => tr(context, 'Parent', 'Mzazi'),
      'father' => tr(context, 'Father', 'Baba'),
      'mother' => tr(context, 'Mother', 'Mama'),
      'guardian' => tr(context, 'Guardian', 'Mlezi'),
      'grandparent' => tr(context, 'Grandparent', 'Babu au bibi'),
      'grandchild' => tr(context, 'Grandchild', 'Mjukuu'),
      'brother' => tr(context, 'Brother', 'Kaka'),
      'sister' => tr(context, 'Sister', 'Dada'),
      _ => tr(context, 'Other', 'Mwingine'),
    };

/// Every relationship, in the order they're offered.
const householdRelationships = [
  'head',
  'husband',
  'wife',
  'son',
  'daughter',
  'father',
  'mother',
  'guardian',
  'grandparent',
  'grandchild',
  'brother',
  'sister',
  'other',
];

/// One member, for the church's admins (?person=…&church=…): details,
/// teams, family, status and transfer (docs/membership.md).
class MemberScreen extends StatefulWidget {
  const MemberScreen({super.key});

  static const routeName = 'churchMember';
  static const routePath = '/church/member';

  @override
  State<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends State<MemberScreen> {
  final _repo = MembersRepository.instance;
  late String _church;
  late String _person;
  MemberDetail? _m;
  bool _started = false;
  bool _failed = false;
  final Set<String> _busy = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _church = _churchFromRoute(context);
    _person = _param(context, 'person') ?? 'p-grace';
    _load();
  }

  Future<void> _load() async {
    final m = await runGuarded(context, () => _repo.member(_church, _person));
    if (!mounted) return;
    setState(() {
      _m = m ?? _m;
      _failed = m == null && _m == null;
    });
  }

  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  Future<bool> _run(String key, Future<void> Function() action) async {
    setState(() => _busy.add(key));
    final ok = await runGuarded(context, () async {
      await action();
      return true;
    });
    if (!mounted) return false;
    setState(() => _busy.remove(key));
    if (ok == true) await _load();
    return ok == true;
  }

  Future<String?> _ask(String title, String label,
      {int min = 3, String? body}) async {
    final ctrl = TextEditingController();
    final r = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (body != null) Text(body),
            TextField(
                controller: ctrl,
                maxLines: 2,
                decoration: InputDecoration(labelText: label)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(ctrl.text.trim()),
            child: Text(tr(context, 'Continue', 'Endelea')),
          ),
        ],
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => ctrl.dispose());
    if (r != null && r.length < min) {
      if (mounted) {
        _say('Please write at least $min characters.',
            'Tafadhali andika angalau herufi $min.');
      }
      return null;
    }
    return r;
  }

  Future<void> _toggleTeam(MemberTeam t, bool member) async {
    if (await _run(
        'team-${t.id}', () => _repo.setTeam(t.kind, t.id, _person, member))) {
      member
          ? _say('Added to ${t.name}.', 'Ameongezwa kwenye ${t.name}.')
          : _say('Taken out of ${t.name}.', 'Ametolewa kwenye ${t.name}.');
    }
  }

  Future<void> _family() async {
    final m = _m!;
    final picked = await showModalBottomSheet<(String?, String)>(
      context: context,
      showDragHandle: true,
      builder: (_) => _FamilySheet(member: m),
    );
    if (picked == null || !mounted) return;
    var (familyId, relationship) = picked;
    if (relationship == 'remove') {
      if (await _run(
          'family', () => _repo.setFamilyMember(m.family!.id, _person, null))) {
        _say('Taken out of ${m.family!.name}.',
            'Ametolewa kwenye ${m.family!.name}.');
      }
      return;
    }
    if (familyId == null) {
      final name = await _ask(tr(context, 'New family', 'Familia mpya'),
          tr(context, 'Family name', 'Jina la familia'),
          min: 2);
      if (name == null || !mounted) return;
      familyId = await runGuarded(
          context, () => _repo.saveFamily(_church, null, name));
      if (familyId == null || !mounted) return;
    }
    if (await _run('family',
        () => _repo.setFamilyMember(familyId!, _person, relationship))) {
      _say('Family updated.', 'Familia imesasishwa.');
    }
  }

  Future<void> _suspend() async {
    final m = _m!;
    final reason = await _ask(
        tr(context, 'Suspend ${m.name}?', 'Simamisha ${m.name}?'),
        tr(context, 'Reason (admins see it)', 'Sababu (wasimamizi wanaiona)'),
        body: tr(
            context,
            "They stay on the church's list but can't use members-only features.",
            'Wanabaki kwenye orodha ya kanisa lakini hawatumii huduma za washirika.'));
    if (reason == null || !mounted) return;
    if (await _run('status',
        () => _repo.setStatus(_church, _person, 'suspended', reason: reason))) {
      _say('${m.name} is suspended.', '${m.name} amesimamishwa.');
    }
  }

  Future<void> _reinstate() async {
    final m = _m!;
    if (await _run(
        'status', () => _repo.setStatus(_church, _person, 'verified'))) {
      _say('${m.name} is a member again.', '${m.name} ni mshirika tena.');
    }
  }

  Future<void> _unverify() async {
    final m = _m!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(
            context, 'Unverify ${m.name}?', 'Ondoa uthibitisho wa ${m.name}?')),
        content: Text(tr(
            context,
            'They go back to "Waiting to join" on People until someone approves them again.',
            'Wanarudi kwenye "Wanasubiri kujiunga" hadi mtu awakubali tena.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'Unverify', 'Ondoa uthibitisho'))),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    if (await _run(
        'status', () => _repo.setStatus(_church, _person, 'unverified'))) {
      _say('${m.name} is waiting to be verified again.',
          '${m.name} anasubiri kuthibitishwa tena.');
    }
  }

  /// Adds a child who doesn't use the app to this member's family (made
  /// with them as its head if they have none yet).
  Future<void> _addChild() async {
    final m = _m!;
    var familyId = m.family?.id;
    if (familyId == null) {
      setState(() => _busy.add('family'));
      familyId = await runGuarded(context, () async {
        final id = await _repo.saveFamily(
            _church, null, '${m.surname.isEmpty ? m.name : m.surname} family');
        await _repo.setFamilyMember(id, _person, 'head');
        return id;
      });
      if (!mounted) return;
      setState(() => _busy.remove('family'));
      if (familyId == null) return;
    }
    await context.pushNamed(MemberFormScreen.routeName, queryParameters: {
      'church': _church,
      'family': familyId,
      'family_name': m.family?.name ?? '${m.surname} family',
      'relationship': 'child',
      'surname': m.surname,
    });
    if (mounted) _load();
  }

  Future<void> _left() async {
    final m = _m!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, '${m.name} has left?', '${m.name} ameondoka?')),
        content: Text(tr(
            context,
            'Their leadership, teams and cell here end. Their history stays.',
            'Uongozi, timu na seli zao hapa vinaisha. Historia yao inabaki.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'Mark as left', 'Weka ameondoka'))),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    if (await _run('status', () => _repo.setStatus(_church, _person, 'left'))) {
      _say(
          '${m.name} is marked as left.', '${m.name} amewekwa kuwa ameondoka.');
    }
  }

  Future<void> _transfer() async {
    final m = _m!;
    final target =
        await Navigator.of(context).push<TransferTarget>(MaterialPageRoute(
      builder: (_) => _ChurchPicker(churchId: _church),
    ));
    if (target == null || !mounted) return;
    final reason = await _ask(
        tr(context, 'Move ${m.name} to ${target.name}?',
            'Hamisha ${m.name} kwenda ${target.name}?'),
        tr(context, 'Reason (at least 10 characters)',
            'Sababu (angalau herufi 10)'),
        min: 10,
        body: tr(
            context,
            '${target.name} accepts or declines. Their roles here end when they accept.',
            '${target.name} wanakubali au kukataa. Majukumu yao hapa yanaisha wakikubali.'));
    if (reason == null || !mounted) return;
    if (await _run('transfer',
        () => _repo.requestTransfer(_church, _person, target.id, reason))) {
      _say('Sent to ${target.name}.', 'Imetumwa kwa ${target.name}.');
    }
  }

  Future<void> _cancelTransfer() async {
    final t = _m!.pendingTransfer!;
    if (await _run('transfer', () => _repo.cancelTransfer(t.$1))) {
      _say('Transfer cancelled.', 'Uhamisho umeghairiwa.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _m;
    final c = OnbColors.of(context);
    final busy = _busy.isNotEmpty;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: m?.name ?? tr(context, 'Member', 'Mshirika'),
      subtitle: m == null
          ? null
          : [
              if (m.titles.isNotEmpty) m.titles.join(', '),
              m.hasLogin
                  ? tr(context, 'Uses the app', 'Anatumia programu')
                  : tr(context, 'No app account', 'Hana akaunti'),
            ].join(' · '),
      headerTrailing: m != null && m.isActive
          ? IconButton(
              tooltip: tr(context, 'Edit', 'Badilisha'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: busy
                  ? null
                  : () async {
                      await context.pushNamed(MemberFormScreen.routeName,
                          queryParameters: {
                            'church': _church,
                            'person': _person
                          });
                      if (mounted) _load();
                    },
            )
          : null,
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "This member couldn't load.",
                  'Mshirika huyu hakuweza kupakia.'))
        else if (m == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (busy) const LinearProgressIndicator(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.pushNamed(
                  DirectoryPersonScreen.routeName,
                  queryParameters: {'id': m.personId}),
              icon: const Icon(Icons.account_circle_outlined, size: 18),
              label: Text(tr(context, 'View profile', 'Ona wasifu')),
            ),
          ),
          if (m.isSuspended)
            InfoBanner(text: tr(context, 'Suspended.', 'Amesimamishwa.')),
          if (!m.isActive)
            InfoBanner(
                text: m.status == 'transferred_out'
                    ? tr(context, 'Moved to another church.',
                        'Amehamia kanisa jingine.')
                    : tr(context, 'No longer a member here.',
                        'Si mshirika hapa tena.')),
          if (m.pendingTransfer != null) ...[
            const SizedBox(height: 8),
            InfoBanner(
                text: tr(
                    context,
                    'Moving to ${m.pendingTransfer!.$2}: waiting for them to accept.',
                    'Anahamia ${m.pendingTransfer!.$2}: wanasubiri wakubali.')),
            TextButton(
                onPressed: busy ? null : _cancelTransfer,
                child: Text(tr(context, 'Cancel transfer', 'Ghairi uhamisho'))),
          ],
          _Section(tr(context, 'Details', 'Taarifa')),
          if (m.phone.isNotEmpty) _Line(tr(context, 'Phone', 'Simu'), m.phone),
          if (m.email.isNotEmpty)
            _Line(tr(context, 'Email', 'Barua pepe'), m.email),
          if (m.dateOfBirth != null)
            _Line(tr(context, 'Born', 'Alizaliwa'), _date(m.dateOfBirth!)),
          if (m.area.isNotEmpty || m.city.isNotEmpty)
            _Line(tr(context, 'Lives in', 'Anaishi'),
                [m.area, m.city].where((s) => s.isNotEmpty).join(', ')),
          if (m.memberNumber.isNotEmpty)
            _Line(tr(context, 'Member number', 'Namba ya ushirika'),
                m.memberNumber),
          if (m.joinedAt != null)
            _Line(tr(context, 'Member since', 'Mshirika tangu'),
                _date(m.joinedAt!)),
          if (m.hasLogin)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  tr(
                      context,
                      'They keep their own profile up to date in the app.',
                      'Wanasasisha wasifu wao wenyewe kwenye programu.'),
                  style: TextStyle(color: c.muted, fontSize: 13)),
            ),
          if (m.isActive) ...[
            _Section(tr(context, 'Teams', 'Timu')),
            for (final kind in const ['cell', 'department', 'group'])
              if (m.teams.any((t) => t.kind == kind))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final t in m.teams.where((t) => t.kind == kind))
                        FilterChip(
                          label: Text(t.leads
                              ? '${t.name} · ${tr(context, 'leads', 'kiongozi')}'
                              : t.name),
                          selected: t.member || t.leads,
                          onSelected:
                              t.leads || busy ? null : (v) => _toggleTeam(t, v),
                        ),
                    ],
                  ),
                ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                  tr(context, 'One cell at a time.', 'Seli moja kwa wakati.'),
                  style: TextStyle(color: c.muted, fontSize: 12.5)),
            ),
            _Section(tr(context, 'Family', 'Familia')),
            if (m.family == null)
              Text(
                  tr(context, 'Not in a family here.',
                      'Hayupo kwenye familia hapa.'),
                  style: TextStyle(color: c.muted))
            else ...[
              Text(m.family!.name,
                  style: TextStyle(color: c.text, fontWeight: FontWeight.w600)),
              for (final (_, name, rel) in m.family!.members)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('$name · ${_relationshipName(context, rel)}',
                      style: TextStyle(color: c.text, fontSize: 14)),
                ),
            ],
            Wrap(
              spacing: 4,
              children: [
                if (m.family != null)
                  TextButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            await context.pushNamed(HouseholdScreen.routeName,
                                queryParameters: {'id': m.family!.id});
                            _load();
                          },
                    icon: const Icon(Icons.family_restroom_rounded, size: 18),
                    label:
                        Text(tr(context, 'Open household', 'Fungua familia')),
                  ),
                TextButton(
                  onPressed: busy ? null : _family,
                  child: Text(m.family == null
                      ? tr(context, 'Add to a family', 'Weka kwenye familia')
                      : tr(context, 'Change family', 'Badilisha familia')),
                ),
                TextButton.icon(
                  onPressed: busy ? null : _addChild,
                  icon: const Icon(Icons.child_care_rounded, size: 18),
                  label: Text(tr(context, 'Add a child', 'Ongeza mtoto')),
                ),
              ],
            ),
          ],
          if (m.transfers.isNotEmpty) ...[
            _Section(tr(context, 'Transfers', 'Uhamisho')),
            for (final (from, to, status, at) in m.transfers)
              _Line(
                  '$from → $to',
                  [
                    switch (status) {
                      'approved' => tr(context, 'Accepted', 'Imekubaliwa'),
                      'rejected' => tr(context, 'Declined', 'Imekataliwa'),
                      'cancelled' => tr(context, 'Cancelled', 'Imeghairiwa'),
                      _ => tr(context, 'Waiting', 'Inasubiri'),
                    },
                    if (at != null) _date(at),
                  ].join(' · ')),
          ],
          if (m.isActive && !m.isMe) ...[
            _Section(tr(context, 'Membership', 'Ushirika')),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (m.pendingTransfer == null && !m.isSuspended)
                  OutlinedButton.icon(
                    onPressed: busy ? null : _transfer,
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(tr(context, 'Transfer', 'Hamisha')),
                  ),
                if (m.isSuspended)
                  OutlinedButton.icon(
                    onPressed: busy ? null : _reinstate,
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(tr(context, 'Reinstate', 'Rudisha')),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: busy ? null : _suspend,
                    icon: const Icon(Icons.pause_circle_outline),
                    label: Text(tr(context, 'Suspend', 'Simamisha')),
                  ),
                if (!m.isSuspended && !m.isAdmin)
                  OutlinedButton.icon(
                    onPressed: busy ? null : _unverify,
                    icon: const Icon(Icons.remove_moderator_outlined),
                    label: Text(tr(context, 'Unverify', 'Ondoa uthibitisho')),
                  ),
                OutlinedButton.icon(
                  onPressed: busy ? null : _left,
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(tr(context, 'Has left', 'Ameondoka')),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// Adds a member who doesn't use the app (?church=…), or edits one
/// (&person=…). For someone who uses the app, only the member number.
class MemberFormScreen extends StatefulWidget {
  const MemberFormScreen({super.key});

  static const routeName = 'churchMemberForm';
  static const routePath = '/church/member/edit';

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _repo = MembersRepository.instance;
  late String _church;
  String? _person;
  MemberDetail? _m;
  bool _started = false;
  bool _saving = false;
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _surname = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _area = TextEditingController();
  final _city = TextEditingController();
  final _number = TextEditingController();
  String? _gender;
  DateTime? _dob;

  /// Adding into a family: (id, name, relationship).
  (String, String, String)? _family;

  bool get _detailsToo => !(_m?.hasLogin ?? false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _church = _churchFromRoute(context);
    _person = _param(context, 'person');
    final family = _param(context, 'family');
    if (family != null) {
      _family = (
        family,
        _param(context, 'family_name') ?? '',
        _param(context, 'relationship') ?? 'other'
      );
      _surname.text = _param(context, 'surname') ?? '';
    }
    if (_person != null) _load();
  }

  @override
  void dispose() {
    for (final c in [
      _first,
      _middle,
      _surname,
      _phone,
      _email,
      _area,
      _city,
      _number
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final m = await runGuarded(context, () => _repo.member(_church, _person!));
    if (!mounted || m == null) return;
    setState(() {
      _m = m;
      _first.text = m.firstName;
      _middle.text = m.middleName;
      _surname.text = m.surname;
      _phone.text = m.phone;
      _email.text = m.email;
      _area.text = m.area;
      _city.text = m.city;
      _number.text = m.memberNumber;
      _gender = m.gender;
      _dob = m.dateOfBirth;
    });
  }

  MemberDraft get _draft => MemberDraft(
        firstName: _first.text.trim(),
        middleName: _middle.text.trim(),
        surname: _surname.text.trim(),
        gender: _gender,
        dateOfBirth: _dob,
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        area: _area.text.trim(),
        city: _city.text.trim(),
        memberNumber: _number.text.trim(),
        familyId: _family?.$1,
        relationship: _family?.$3,
      );

  Future<void> _save() async {
    final d = _draft;
    if (_detailsToo && (d.firstName.isEmpty || d.surname.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(context, 'First name and surname are needed.',
              'Jina la kwanza na la ukoo vinahitajika.'))));
      return;
    }
    setState(() => _saving = true);
    if (_person != null) {
      final ok = await runGuarded(
          context,
          () => _repo
              .updateMember(_church, _person!, d, detailsToo: _detailsToo)
              .then((_) => true));
      if (!mounted) return;
      setState(() => _saving = false);
      if (ok == true) context.safePop();
      return;
    }
    String? id;
    try {
      id = await _repo.addMember(_church, d);
    } on OnboardingException catch (e) {
      if (!mounted) return;
      if (e.code != 'possible_duplicate') {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(friendlyError(context, e))));
        return;
      }
      final again = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr(context, 'Already a member?', 'Tayari ni mshirika?')),
          content: Text(tr(
              context,
              'Someone with this name or phone is already a member here. Add them anyway?',
              'Kuna mshirika mwenye jina au simu hii hapa. Ongeza hata hivyo?')),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(tr(context, 'Cancel', 'Ghairi'))),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(tr(context, 'Add anyway', 'Ongeza tu'))),
          ],
        ),
      );
      if (again == true && mounted) {
        id = await runGuarded(
            context, () => _repo.addMember(_church, d.forced()));
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(context, '${_fullName(d)} is now a member.',
            '${_fullName(d)} sasa ni mshirika.'))));
    context.pushReplacementNamed(MemberScreen.routeName,
        queryParameters: {'church': _church, 'person': id});
  }

  @override
  Widget build(BuildContext context) {
    final editing = _person != null;
    final c = OnbColors.of(context);
    Widget field(TextEditingController ctrl, String label,
            {TextInputType? type}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            controller: ctrl,
            enabled: _detailsToo,
            keyboardType: type,
            textCapitalization: type == null
                ? TextCapitalization.words
                : TextCapitalization.none,
            decoration: InputDecoration(labelText: label),
          ),
        );
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: editing
          ? tr(context, 'Edit member', 'Badilisha mshirika')
          : tr(context, 'Add member', 'Ongeza mshirika'),
      subtitle: editing
          ? null
          : tr(
              context,
              "For someone who doesn't use the app. If they join later, they link to this record.",
              'Kwa asiyetumia programu. Akijiunga baadaye, ataunganishwa na kumbukumbu hii.'),
      bottom: FilledButton(
        onPressed: _saving || (editing && _m == null) ? null : _save,
        child: Text(editing
            ? tr(context, 'Save', 'Hifadhi')
            : tr(context, 'Add member', 'Ongeza mshirika')),
      ),
      children: [
        if (editing && _m == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (_family != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoBanner(
                  text: tr(
                      context,
                      'Joins the ${_family!.$2} as ${_relationshipName(context, _family!.$3).toLowerCase()}.',
                      'Anajiunga na ${_family!.$2} kama ${_relationshipName(context, _family!.$3).toLowerCase()}.')),
            ),
          if (!_detailsToo)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoBanner(
                  text: tr(
                      context,
                      'They use the app and keep their own profile. You can set their member number.',
                      'Wanatumia programu na kusasisha wasifu wao. Unaweza kuweka namba yao ya ushirika.')),
            ),
          field(_first, tr(context, 'First name', 'Jina la kwanza')),
          field(
              _middle,
              tr(context, 'Middle name (optional)',
                  'Jina la kati (si lazima)')),
          field(_surname, tr(context, 'Surname', 'Jina la ukoo')),
          Wrap(
            spacing: 8,
            children: [
              for (final (code, en, sw) in const [
                ('male', 'Male', 'Mume'),
                ('female', 'Female', 'Mke')
              ])
                ChoiceChip(
                  label: Text(tr(context, en, sw)),
                  selected: _gender == code,
                  onSelected: _detailsToo
                      ? (_) => setState(() => _gender = code)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 6),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: _detailsToo,
            leading: Icon(Icons.cake_outlined, color: c.muted),
            title: Text(_dob == null
                ? tr(context, 'Date of birth (optional)',
                    'Tarehe ya kuzaliwa (si lazima)')
                : _date(_dob!)),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
                initialDate: _dob ?? DateTime(1990),
              );
              if (d != null) setState(() => _dob = d);
            },
          ),
          field(_phone, tr(context, 'Phone (optional)', 'Simu (si lazima)'),
              type: TextInputType.phone),
          field(
              _email, tr(context, 'Email (optional)', 'Barua pepe (si lazima)'),
              type: TextInputType.emailAddress),
          field(_area, tr(context, 'Area (optional)', 'Eneo (si lazima)')),
          field(_city, tr(context, 'Town (optional)', 'Mji (si lazima)')),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: _number,
              decoration: InputDecoration(
                  labelText: tr(context, 'Member number (optional)',
                      'Namba ya ushirika (si lazima)')),
            ),
          ),
        ],
      ],
    );
  }
}

/// Who sees my details (docs/profiles-and-privacy.md), field by field.
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  static const routeName = 'myPrivacy';
  static const routePath = '/me/privacy';

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  Map<String, String>? _levels;

  @override
  void initState() {
    super.initState();
    runGuarded(context, MembersRepository.instance.myPrivacy).then((r) {
      if (mounted) setState(() => _levels = r ?? const {});
    });
  }

  static const _shown = [
    'phone',
    'email',
    'date_of_birth',
    'address',
    'social_links',
    'family'
  ];

  String _fieldName(String f) => switch (f) {
        'phone' => tr(context, 'Phone and WhatsApp', 'Simu na WhatsApp'),
        'email' => tr(context, 'Email', 'Barua pepe'),
        'date_of_birth' => tr(context, 'Birthday', 'Siku ya kuzaliwa'),
        'address' => tr(context, 'Where I live', 'Ninapoishi'),
        'social_links' => tr(context, 'Social media', 'Mitandao ya kijamii'),
        'family' => tr(context, 'My family', 'Familia yangu'),
        'occupation' => tr(context, 'Occupation', 'Kazi'),
        'marital_status' => tr(context, 'Marital status', 'Hali ya ndoa'),
        'education' => tr(context, 'Education', 'Elimu'),
        'employment' => tr(context, 'Employment', 'Ajira'),
        'spiritual_gifts' => tr(context, 'Spiritual gifts', 'Karama za kiroho'),
        'skills_hobbies' =>
          tr(context, 'Skills and hobbies', 'Ujuzi na mambo ninayopenda'),
        'anniversary' =>
          tr(context, 'Wedding anniversary', 'Kumbukumbu ya ndoa'),
        _ => f,
      };

  String _levelName(String l) => switch (l) {
        'public' => tr(context, 'Everyone', 'Kila mtu'),
        'members' => tr(context, 'My church', 'Kanisa langu'),
        'leaders' => tr(context, 'Church leaders', 'Viongozi wa kanisa'),
        'senior_pastor' =>
          tr(context, 'Senior Pastor only', 'Mchungaji Kiongozi tu'),
        _ => tr(context, 'Only me', 'Mimi tu'),
      };

  Future<void> _set(String field, String level) async {
    final before = _levels![field];
    setState(() => _levels = {..._levels!, field: level});
    final ok = await runGuarded(
        context,
        () => MembersRepository.instance
            .setMyPrivacy(field, level)
            .then((_) => true));
    if (ok != true && mounted)
      setState(() => _levels = {..._levels!, field: before ?? 'members'});
  }

  @override
  Widget build(BuildContext context) {
    final levels = _levels;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Who sees my details', 'Nani anaona taarifa zangu'),
      subtitle: tr(
          context,
          'In the directory and on your profile. Church admins can always contact you.',
          'Kwenye orodha na wasifu wako. Wasimamizi wa kanisa wanaweza kukufikia daima.'),
      children: [
        if (levels == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else
          for (final f in [
            ..._shown,
            ...levels.keys.where((k) => !_shown.contains(k))
          ])
            if (levels.containsKey(f))
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.line))),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(_fieldName(f),
                          style: TextStyle(
                              color: c.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: DropdownButton<String>(
                        value: levels[f],
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (final l in const [
                            'public',
                            'members',
                            'leaders',
                            'senior_pastor',
                            'private'
                          ])
                            DropdownMenuItem(
                                value: l, child: Text(_levelName(l))),
                        ],
                        onChanged: (v) => v == null ? null : _set(f, v),
                      ),
                    ),
                  ],
                ),
              ),
      ],
    );
  }
}

// ─── Pieces ─────────────────────────────────────────────────────────────────

/// Pops (family id or null for a new family, relationship), or (_, 'remove').
class _FamilySheet extends StatefulWidget {
  const _FamilySheet({required this.member});

  final MemberDetail member;

  @override
  State<_FamilySheet> createState() => _FamilySheetState();
}

class _FamilySheetState extends State<_FamilySheet> {
  late String? _family = widget.member.family?.id ?? '';
  String _relationship = 'other';

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    final c = OnbColors.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr(context, 'Family', 'Familia'),
                style: TextStyle(
                    color: c.text, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _family,
              isExpanded: true,
              decoration: InputDecoration(
                  labelText: tr(context, 'Which family', 'Familia ipi')),
              items: [
                for (final (id, name) in m.families)
                  DropdownMenuItem(value: id, child: Text(name)),
                DropdownMenuItem(
                    value: '',
                    child: Text(tr(context, 'A new family…', 'Familia mpya…'))),
              ],
              onChanged: (v) => setState(() => _family = v),
            ),
            const SizedBox(height: 10),
            Text(tr(context, 'They are the…', 'Wao ni…'),
                style: TextStyle(color: c.muted)),
            Wrap(
              spacing: 8,
              children: [
                for (final r in const [
                  'head',
                  'spouse',
                  'child',
                  'parent',
                  'other'
                ])
                  ChoiceChip(
                    label: Text(_relationshipName(context, r)),
                    selected: _relationship == r,
                    onSelected: (_) => setState(() => _relationship = r),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => Navigator.of(context)
                  .pop((_family == '' ? null : _family, _relationship)),
              child: Text(tr(context, 'Save', 'Hifadhi')),
            ),
            if (m.family != null)
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop((m.family!.id, 'remove')),
                child: Text(tr(context, 'Take out of ${m.family!.name}',
                    'Mtoe kwenye ${m.family!.name}')),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChurchPicker extends StatefulWidget {
  const _ChurchPicker({required this.churchId});

  final String churchId;

  @override
  State<_ChurchPicker> createState() => _ChurchPickerState();
}

class _ChurchPickerState extends State<_ChurchPicker> {
  final _search = TextEditingController();
  List<TransferTarget>? _list;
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
    final r = await runGuarded(
        context,
        () => MembersRepository.instance
            .transferTargets(widget.churchId, query: _search.text.trim()));
    if (mounted && seq == _seq) setState(() => _list = r ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
          title:
              Text(tr(context, 'Move to which church?', 'Hamia kanisa gani?')),
          backgroundColor: c.bg),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => _find(),
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: tr(context, 'Church or town', 'Kanisa au mji')),
          ),
          if (_list == null)
            const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()))
          else
            for (final t in _list!)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.name),
                subtitle: t.city.isEmpty ? null : Text(t.city),
                onTap: () => Navigator.of(context).pop(t),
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

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: c.muted, fontSize: 12.5)),
          Text(value, style: TextStyle(color: c.text, fontSize: 14.5)),
        ],
      ),
    );
  }
}

/// Transfers needing the organisation's admins (?domain=…&name=…): those
/// waiting more than 48 hours, which they can accept or decline, and
/// declines they can override (docs/membership.md, "Member transfer").
class OrganisationTransfersScreen extends StatefulWidget {
  const OrganisationTransfersScreen({super.key});

  static const routeName = 'organisationTransfers';
  static const routePath = '/organisation/transfers';

  @override
  State<OrganisationTransfersScreen> createState() =>
      _OrganisationTransfersScreenState();
}

class _OrganisationTransfersScreenState
    extends State<OrganisationTransfersScreen> {
  final _repo = MembersRepository.instance;
  late String _domain;
  String _name = '';
  (List<OrgTransfer>, List<OrgTransfer>)? _data;
  final Set<String> _busy = {};
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _domain = _param(context, 'domain') ?? 'preview';
    _name = _param(context, 'name') ?? '';
    _load();
  }

  Future<void> _load() async {
    final d =
        await runGuarded(context, () => _repo.organisationTransfers(_domain));
    if (mounted)
      setState(
          () => _data = d ?? (const <OrgTransfer>[], const <OrgTransfer>[]));
  }

  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  Future<void> _act(
      String id, Future<void> Function() action, String en, String sw) async {
    setState(() => _busy.add(id));
    final ok = await runGuarded(context, () async {
      await action();
      return true;
    });
    if (!mounted) return;
    setState(() => _busy.remove(id));
    if (ok == true) {
      _say(en, sw);
      _load();
    }
  }

  Future<String?> _reason(String title, String label) async {
    final ctrl = TextEditingController();
    final r = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
            controller: ctrl,
            maxLines: 2,
            decoration: InputDecoration(labelText: label)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr(context, 'Cancel', 'Ghairi'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(ctrl.text.trim()),
              child: Text(tr(context, 'Continue', 'Endelea'))),
        ],
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => ctrl.dispose());
    return r;
  }

  Widget _card(OrgTransfer t, List<Widget> actions, {String? extra}) {
    final c = OnbColors.of(context);
    final busy = _busy.contains(t.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.name,
              style: TextStyle(
                  color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
          Text('${t.from} → ${t.to}',
              style: TextStyle(color: c.muted, fontSize: 13.5)),
          if (t.reason.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('"${t.reason}"',
                  style: TextStyle(color: c.text, fontSize: 14)),
            ),
          if (extra != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child:
                  Text(extra, style: TextStyle(color: c.warn, fontSize: 13.5)),
            ),
          const SizedBox(height: 10),
          if (busy)
            const LinearProgressIndicator()
          else
            Wrap(spacing: 10, runSpacing: 8, children: actions),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final c = OnbColors.of(context);
    final org =
        _name.isEmpty ? tr(context, 'the organisation', 'shirika') : _name;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Transfers needing you', 'Uhamisho unaokusubiri'),
      subtitle: tr(
          context,
          'A church has 48 hours to accept a member moving to it. After that, the admins of $org can decide. They can also override a decline.',
          'Kanisa lina saa 48 kukubali mshirika anayehamia. Baada ya hapo, wasimamizi wa $org wanaweza kuamua. Wanaweza pia kubatilisha kukataa.'),
      children: [
        if (d == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else ...[
          if (d.$1.isEmpty && d.$2.isEmpty)
            InfoBanner(
                text: tr(
                    context, 'Nothing needs you.', 'Hakuna kinachokusubiri.')),
          if (d.$1.isNotEmpty) ...[
            _Section(tr(context, 'Waiting more than 48 hours',
                'Zimesubiri zaidi ya saa 48')),
            for (final t in d.$1)
              _card(
                  t,
                  [
                    FilledButton(
                      onPressed: () => _act(
                          t.id,
                          () => _repo.decideTransfer(t.id, true),
                          '${t.name} is now a member of ${t.to}.',
                          '${t.name} sasa ni mshirika wa ${t.to}.'),
                      child: Text(tr(context, 'Accept', 'Kubali')),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final why = await _reason(
                            tr(context, 'Decline this transfer?',
                                'Kataa uhamisho huu?'),
                            tr(context, 'Reason (both churches see it)',
                                'Sababu (makanisa yote yanaiona)'));
                        if (why == null || !mounted) return;
                        await _act(
                            t.id,
                            () =>
                                _repo.decideTransfer(t.id, false, reason: why),
                            'Declined.',
                            'Imekataliwa.');
                      },
                      child: Text(tr(context, 'Decline', 'Kataa')),
                    ),
                  ],
                  extra: tr(context, 'Waiting ${t.hours ~/ 24} days',
                      'Inasubiri siku ${t.hours ~/ 24}')),
          ],
          if (d.$2.isNotEmpty) ...[
            _Section(tr(context, 'Declined', 'Zilizokataliwa')),
            for (final t in d.$2)
              _card(
                  t,
                  [
                    FilledButton.tonal(
                      onPressed: () async {
                        final note = await _reason(
                            tr(context, 'Override and move ${t.name}?',
                                'Batilisha na umhamishe ${t.name}?'),
                            tr(context, 'Why (optional)',
                                'Kwa nini (si lazima)'));
                        if (note == null || !mounted) return;
                        await _act(
                            t.id,
                            () => _repo.overrideTransfer(t.id,
                                note: note.isEmpty ? null : note),
                            '${t.name} is now a member of ${t.to}.',
                            '${t.name} sasa ni mshirika wa ${t.to}.');
                      },
                      child: Text(tr(context, 'Override', 'Batilisha')),
                    ),
                  ],
                  extra: t.declineReason.isEmpty
                      ? null
                      : '${t.to}: "${t.declineReason}"'),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
                tr(context, 'Every decision is in the audit log.',
                    'Kila uamuzi uko kwenye kumbukumbu.'),
                style: TextStyle(color: c.muted, fontSize: 12.5)),
          ),
        ],
      ],
    );
  }
}
