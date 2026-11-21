import 'package:flutter/material.dart';

import '/app/router.dart';
import '/onboarding/l10n.dart';
import '/onboarding/models.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'admin_repository.dart';
import 'admin_screens.dart';
import '/members/member_screens.dart';
import '/members/members_repository.dart';

/// A church's people (docs/modules.md, "Admin tools"): requests to join,
/// "Is this you?" claims, and the members, where admins make other members
/// admins or stop them being one. For the church's admins and its
/// organisation's admins (?church=…, or the admin's own church).
class ChurchPeopleScreen extends StatefulWidget {
  const ChurchPeopleScreen({super.key});

  static const routeName = 'churchPeople';
  static const routePath = '/church/people';

  @override
  State<ChurchPeopleScreen> createState() => _ChurchPeopleScreenState();
}

class _ChurchPeopleScreenState extends State<ChurchPeopleScreen> {
  final _repo = AdminRepository.instance;
  Map<String, String> _params = const {};
  bool _started = false;
  ChurchPeople? _people;
  final Set<String> _busy = {};
  final _search = TextEditingController();

  String get _churchId =>
      _params['church'] ?? OnboardingSession.instance.church?.id ?? 'c-boko';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    try {
      _params = GoRouterState.of(context).uri.queryParameters;
    } catch (_) {}
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final people =
        await runGuarded(context, () => _repo.churchPeople(_churchId));
    if (mounted) setState(() => _people = people ?? const ChurchPeople());
  }

  /// Replaces any earlier message, so working down the list never shows a
  /// stale one.
  void _say(String en, String sw) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(context, en, sw))));

  /// Runs [action] for the row [id], then reloads. True when it worked.
  Future<bool> _run(String id, Future<void> Function() action) async {
    setState(() => _busy.add(id));
    final ok = await runGuarded(context, () async {
      await action();
      return true;
    });
    if (!mounted) return false;
    setState(() => _busy.remove(id));
    if (ok == true) await _load();
    return ok == true;
  }

  Future<void> _decideJoin(JoinRequest r, bool approve) async {
    String? reason;
    if (!approve) {
      final answer = await confirmDecline(context, r.name);
      if (answer == null || !mounted) return;
      reason = answer.$2;
    }
    if (await _run(r.membershipId,
        () => _repo.decideJoin(r.membershipId, approve, reason: reason))) {
      approve
          ? _say('${r.name} is now a member.', '${r.name} sasa ni mshirika.')
          : _say("${r.name}'s request was declined.",
              'Ombi la ${r.name} limekataliwa.');
    }
  }

  Future<void> _decideClaim(RecordClaim c, bool approve) async {
    String? reason;
    if (!approve) {
      final answer = await confirmDecline(context, c.claimantName);
      if (answer == null || !mounted) return;
      reason = answer.$2;
    }
    if (await _run(
        c.id, () => _repo.decideClaim(c.id, approve, reason: reason))) {
      approve
          ? _say('${c.claimantName} now signs in as ${c.recordName}.',
              '${c.claimantName} sasa anaingia kama ${c.recordName}.')
          : _say('Declined. They can still join as a new member.',
              'Imekataliwa. Bado wanaweza kujiunga kama mshirika mpya.');
    }
  }

  Future<void> _setAdmin(ChurchMember m, bool admin) async {
    if (!admin) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(m.isMe
              ? tr(context, 'Stop being an admin?', 'Uache kuwa msimamizi?')
              : tr(context, 'Remove ${m.name} as admin?',
                  'Mwondoe ${m.name} kama msimamizi?')),
          content: Text(tr(context, 'They stay a member of the church.',
              'Wanabaki kuwa washirika wa kanisa.')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'Cancel', 'Ghairi')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'Remove', 'Ondoa')),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    // Someone who stops being an admin can't see this screen any more,
    // unless they also run the organisation.
    if (!admin && m.isMe && !(_people?.canRemoveLast ?? false)) {
      setState(() => _busy.add(m.personId));
      final ok = await runGuarded(context, () async {
        await _repo.setChurchAdmin(_churchId, m.personId, false);
        return true;
      });
      if (!mounted) return;
      setState(() => _busy.remove(m.personId));
      if (ok == true) {
        _say('You are no longer an admin of this church.',
            'Wewe si msimamizi wa kanisa hili tena.');
        context.safePop();
      }
      return;
    }
    if (await _run(
        m.personId, () => _repo.setChurchAdmin(_churchId, m.personId, admin))) {
      admin
          ? _say('${m.name} is now an admin.', '${m.name} sasa ni msimamizi.')
          : _say('${m.name} is no longer an admin.',
              '${m.name} si msimamizi tena.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final people = _people;
    final church = OnboardingSession.instance.church?.name ?? '';
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'People', 'Watu'),
      subtitle: church.isEmpty
          ? tr(context, 'Who joins your church, and who runs it.',
              'Wanaojiunga na kanisa lako, na wanaolisimamia.')
          : church,
      children: [
        if (people == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          OutlinedButton.icon(
            onPressed: () async {
              await context.pushNamed(MemberFormScreen.routeName,
                  queryParameters: {'church': _churchId});
              if (mounted) _load();
            },
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(tr(context, 'Add a member without the app',
                'Ongeza mshirika asiye na programu')),
          ),
          const SizedBox(height: 8),
          if (people.transfersIn.isNotEmpty) ...[
            _Heading(tr(context, 'Moving here', 'Wanahamia hapa'),
                people.transfersIn.length),
            for (final t in people.transfersIn)
              _card(
                id: t.id,
                approveLabel: tr(context, 'Accept', 'Kubali'),
                onApprove: () => _decideTransfer(t, true),
                onDecline: () => _decideTransfer(t, false),
                children: [
                  Text(t.name,
                      style: TextStyle(
                          color: OnbColors.of(context).text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  Text(tr(context, 'From ${t.from}', 'Kutoka ${t.from}'),
                      style: TextStyle(
                          color: OnbColors.of(context).muted, fontSize: 13.5)),
                  if (t.phone.isNotEmpty)
                    Text(t.phone,
                        style: TextStyle(
                            color: OnbColors.of(context).muted,
                            fontSize: 13.5)),
                  if (t.reason.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('"${t.reason}"',
                          style: TextStyle(
                              color: OnbColors.of(context).text, fontSize: 14)),
                    ),
                  if (t.overdue)
                    Text(
                        tr(
                            context,
                            'Waiting more than 48 hours: your organisation\'s admins can decide too.',
                            'Imesubiri zaidi ya saa 48: wasimamizi wa shirika lenu wanaweza kuamua pia.'),
                        style: TextStyle(
                            color: OnbColors.of(context).warn, fontSize: 13)),
                  if (t.previous > 0)
                    Text(
                        tr(context, 'Moved ${t.previous} times before',
                            'Amehama mara ${t.previous} kabla'),
                        style: TextStyle(
                            color: OnbColors.of(context).muted, fontSize: 13)),
                ],
              ),
          ],
          if (people.joining.isNotEmpty) ...[
            _Heading(tr(context, 'Waiting to join', 'Wanasubiri kujiunga'),
                people.joining.length),
            for (final r in people.joining) _joinCard(r),
          ],
          if (people.claims.isNotEmpty) ...[
            _Heading(tr(context, 'Is this you?', 'Je, ni wewe?'),
                people.claims.length),
            for (final c in people.claims) _claimCard(c),
          ],
          if (people.waiting == 0)
            InfoBanner(
              text: tr(context, 'Nobody is waiting.', 'Hakuna anayesubiri.'),
            ),
          _Heading(tr(context, 'Members', 'Washirika'), people.members.length),
          if (people.members.length > 8)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: tr(context, 'Find a member', 'Tafuta mshirika'),
                ),
              ),
            ),
          for (final m in people.members)
            if (_search.text.trim().isEmpty ||
                m.name
                    .toLowerCase()
                    .contains(_search.text.trim().toLowerCase()))
              _memberRow(m),
          if (people.transfersOut.isNotEmpty) ...[
            _Heading(tr(context, 'Moving away', 'Wanahama'),
                people.transfersOut.length),
            for (final t in people.transfersOut)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.name),
                subtitle: Text(t.overdue
                    ? tr(
                        context,
                        'To ${t.to}: over 48 hours, now with your organisation',
                        'Kwenda ${t.to}: zaidi ya saa 48, sasa kwa shirika lenu')
                    : tr(context, 'To ${t.to}: waiting for them',
                        'Kwenda ${t.to}: wanasubiri')),
                trailing: _busy.contains(t.id)
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(
                        onPressed: () => _cancelTransfer(t),
                        child: Text(tr(context, 'Cancel', 'Ghairi'))),
              ),
          ],
          if (people.suspended.isNotEmpty) ...[
            _Heading(tr(context, 'Suspended', 'Waliosimamishwa'),
                people.suspended.length),
            for (final (id, name, reason) in people.suspended)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(name),
                subtitle: reason.isEmpty ? null : Text(reason),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openMember(id),
              ),
          ],
        ],
      ],
    );
  }

  Widget _card(
      {required String id,
      required List<Widget> children,
      required String approveLabel,
      required VoidCallback onApprove,
      required VoidCallback onDecline}) {
    final c = OnbColors.of(context);
    final busy = _busy.contains(id);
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
          ...children,
          const SizedBox(height: 10),
          if (busy)
            const Center(
                child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2)))
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    child: Text(tr(context, 'Decline', 'Kataa')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: onApprove,
                    child: Text(approveLabel, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _joinCard(JoinRequest r) {
    final c = OnbColors.of(context);
    return _card(
      id: r.membershipId,
      approveLabel: tr(context, 'Approve', 'Kubali'),
      onApprove: () => _decideJoin(r, true),
      onDecline: () => _decideJoin(r, false),
      children: [
        Text(r.name,
            style: TextStyle(
                color: c.text, fontSize: 16, fontWeight: FontWeight.w700)),
        if (r.contact.isNotEmpty)
          Text(r.contact, style: TextStyle(color: c.muted, fontSize: 13.5)),
        if (r.dependants.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tr(context, 'With: ${r.dependants.join(', ')}',
                  'Pamoja na: ${r.dependants.join(', ')}'),
              style: TextStyle(color: c.text, fontSize: 13.5),
            ),
          ),
      ],
    );
  }

  Widget _claimCard(RecordClaim cl) {
    final c = OnbColors.of(context);
    Widget fact(bool good, String text) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(good ? Icons.check_circle_outline : Icons.info_outline,
                  size: 16, color: good ? c.primary : c.warn),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(text,
                      style: TextStyle(color: c.text, fontSize: 13.5))),
            ],
          ),
        );
    return _card(
      id: cl.id,
      approveLabel: tr(context, "It's them", 'Ni yeye'),
      onApprove: () => _decideClaim(cl, true),
      onDecline: () => _decideClaim(cl, false),
      children: [
        Text(
          tr(context, '${cl.claimantName} says they are ${cl.recordName}',
              '${cl.claimantName} anasema ni ${cl.recordName}'),
          style: TextStyle(
              color: c.text, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        if (cl.claimantContact.isNotEmpty)
          Text(cl.claimantContact,
              style: TextStyle(color: c.muted, fontSize: 13.5)),
        switch (cl.check) {
          ClaimCheck.dateOfBirth => fact(
              true,
              tr(context, 'Their date of birth matched.',
                  'Tarehe yao ya kuzaliwa imelingana.')),
          ClaimCheck.phoneLast4 => fact(
              true,
              tr(context, 'The last 4 digits of their phone matched.',
                  'Tarakimu 4 za mwisho za simu zimelingana.')),
          ClaimCheck.none => fact(
              false,
              tr(context, 'Nothing could be checked. Call them first.',
                  'Hakuna kilichoweza kuhakikiwa. Wapigie kwanza.')),
        },
        if (cl.verifiedPhone)
          fact(
              true,
              tr(context, 'They signed in with the phone on the record.',
                  'Wameingia kwa simu iliyo kwenye kumbukumbu.')),
        if (cl.genderMatches == false)
          fact(
              false,
              tr(context, "The gender they gave doesn't match the record.",
                  'Jinsia waliyotoa hailingani na kumbukumbu.')),
      ],
    );
  }

  Future<void> _openMember(String personId) async {
    await context.pushNamed(MemberScreen.routeName,
        queryParameters: {'church': _churchId, 'person': personId});
    if (mounted) _load();
  }

  Future<void> _decideTransfer(TransferIn t, bool approve) async {
    String? reason;
    if (!approve) {
      final answer = await confirmDecline(context, t.name);
      if (answer == null || !mounted) return;
      reason = answer.$2;
      if ((reason ?? '').length < 3) {
        _say('Please give a reason: ${t.from} will see it.',
            'Tafadhali toa sababu: ${t.from} wataiona.');
        return;
      }
    }
    if (await _run(
        t.id,
        () => MembersRepository.instance
            .decideTransfer(t.id, approve, reason: reason))) {
      approve
          ? _say('${t.name} is now a member here.',
              '${t.name} sasa ni mshirika hapa.')
          : _say('Declined. ${t.from} will see why.',
              'Imekataliwa. ${t.from} wataona sababu.');
    }
  }

  Future<void> _cancelTransfer(TransferOut t) async {
    if (await _run(
        t.id, () => MembersRepository.instance.cancelTransfer(t.id))) {
      _say('Transfer cancelled.', 'Uhamisho umeghairiwa.');
    }
  }

  Widget _memberRow(ChurchMember m) {
    final c = OnbColors.of(context);
    final busy = _busy.contains(m.personId);
    return InkWell(
      onTap: () => _openMember(m.personId),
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
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        m.isMe
                            ? tr(context, '${m.name} (you)', '${m.name} (wewe)')
                            : m.name,
                        style: TextStyle(
                            color: c.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                      ),
                      if (m.isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 1),
                          decoration: BoxDecoration(
                            color: c.primary
                                .withValues(alpha: c.isDark ? 0.25 : 0.1),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(tr(context, 'Admin', 'Msimamizi'),
                              style: TextStyle(
                                  color: c.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                  Text(
                    m.hasLogin
                        ? m.contact
                        : tr(context, "Doesn't use the app yet",
                            'Bado hatumii programu'),
                    style: TextStyle(color: c.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (busy)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (m.hasLogin || m.isAdmin)
              PopupMenuButton<bool>(
                tooltip: tr(context, 'Options', 'Chaguo'),
                icon: Icon(Icons.more_vert_rounded, color: c.muted),
                onSelected: (admin) => _setAdmin(m, admin),
                itemBuilder: (context) => [
                  if (m.isAdmin)
                    PopupMenuItem(
                      value: false,
                      child: Text(m.isMe
                          ? tr(context, 'Stop being an admin',
                              'Acha kuwa msimamizi')
                          : tr(context, 'Remove as admin',
                              'Ondoa kama msimamizi')),
                    )
                  else
                    PopupMenuItem(
                      value: true,
                      child:
                          Text(tr(context, 'Make admin', 'Mfanye msimamizi')),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, this.count);

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text('$text ($count)',
          style: TextStyle(
              color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
    );
  }
}
