import 'package:flutter/material.dart';

import '/app/router.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/vocabulary.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'church_modules_screen.dart' show ModuleRowLayout;
import 'modules.dart';
import 'modules_repository.dart';

/// An organisation admin (a denomination, or an independent church's
/// headquarters) sets what its churches use (docs/modules.md): a default
/// and a rule per module, what churches may change for themselves, and
/// answers their requests.
class OrganisationModulesScreen extends StatefulWidget {
  const OrganisationModulesScreen({super.key});

  static const routeName = 'organisationModules';
  static const routePath = '/organisation/modules';

  @override
  State<OrganisationModulesScreen> createState() =>
      _OrganisationModulesScreenState();
}

/// The four choices for one module, as the admin sees them.
enum _Rule {
  churchesDecideOn,
  churchesDecideOff,
  alwaysOn,
  alwaysOff;

  static _Rule of(ModuleState m) => switch (m.policy) {
        ModulePolicy.alwaysOn => alwaysOn,
        ModulePolicy.alwaysOff => alwaysOff,
        ModulePolicy.churchDecides =>
          m.enabled ? churchesDecideOn : churchesDecideOff,
      };

  ModulePolicy get policy => switch (this) {
        alwaysOn => ModulePolicy.alwaysOn,
        alwaysOff => ModulePolicy.alwaysOff,
        _ => ModulePolicy.churchDecides,
      };

  bool get enabled => this == churchesDecideOn || this == alwaysOn;

  String label(BuildContext context) => switch (this) {
        churchesDecideOn => tr(context, 'Churches decide · on to start',
            'Makanisa yanaamua · imewashwa mwanzoni'),
        churchesDecideOff => tr(context, 'Churches decide · off to start',
            'Makanisa yanaamua · imezimwa mwanzoni'),
        alwaysOn => tr(context, 'Always on', 'Imewashwa kila wakati'),
        alwaysOff =>
          tr(context, 'Off for all churches', 'Imezimwa kwa makanisa yote'),
      };

  String hint(BuildContext context) => switch (this) {
        churchesDecideOn => tr(
            context,
            'New churches have it; each can turn it off.',
            'Makanisa mapya yanayo; kila moja linaweza kuzima.'),
        churchesDecideOff => tr(
            context,
            'New churches start without it; each can turn it on.',
            'Makanisa mapya yanaanza bila hiyo; kila moja linaweza kuwasha.'),
        alwaysOn => tr(
            context,
            'Every church has it; they can ask to change it.',
            'Kila kanisa linayo; wanaweza kuomba kubadilisha.'),
        alwaysOff => tr(context, 'No church has it; they can ask for it.',
            'Hakuna kanisa linayo; wanaweza kuiomba.'),
      };
}

class _OrganisationModulesScreenState extends State<OrganisationModulesScreen> {
  final _repo = ModulesRepository.instance;
  OrganisationModules? _state;
  bool _notAllowed = false;
  final Set<String> _busy = {};

  /// From the Admin hub (?domain=…&name=…), or the member's own church.
  Map<String, String> _params = const {};
  bool _started = false;

  String get _domainId =>
      _params['domain'] ??
      OnboardingSession.instance.church?.domainId ??
      'preview';

  String? get _orgName {
    final name = _params['name'] ??
        OnboardingSession.instance.church?.organisationShortName;
    return name == null || name.isEmpty ? null : name;
  }

  String _org(BuildContext context) =>
      _orgName ?? tr(context, 'your organisation', 'uongozi wako');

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

  Future<void> _load() async {
    final state =
        await runGuarded(context, () => _repo.organisation(_domainId));
    if (!mounted) return;
    setState(() {
      _state = state;
      _notAllowed = state == null;
    });
  }

  Future<void> _setRule(ModuleState m) async {
    final c = OnbColors.of(context);
    final current = _Rule.of(m);
    final picked = await showModalBottomSheet<_Rule>(
      context: context,
      backgroundColor: c.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  m.name(ctx),
                  style: TextStyle(
                      color: c.text, fontSize: 19, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 10),
              for (final rule in _Rule.values)
                ListTile(
                  onTap: () => Navigator.of(ctx).pop(rule),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  tileColor: rule == current
                      ? c.primary.withValues(alpha: c.isDark ? 0.18 : 0.08)
                      : null,
                  title: Text(rule.label(ctx),
                      style: TextStyle(
                          color: c.text, fontWeight: FontWeight.w600)),
                  subtitle:
                      Text(rule.hint(ctx), style: TextStyle(color: c.muted)),
                  trailing: rule == current
                      ? Icon(Icons.check_rounded, color: c.primary)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == current || !mounted) return;
    setState(() => _busy.add(m.key));
    final state = await runGuarded(
      context,
      () => _repo.setOrganisationModule(
          _domainId, m.key, picked.enabled, picked.policy),
    );
    if (!mounted) return;
    setState(() {
      _busy.remove(m.key);
      if (state != null) _state = state;
    });
  }

  Future<void> _setFreedoms(ChurchFreedoms f) async {
    final state =
        await runGuarded(context, () => _repo.setFreedoms(_domainId, f));
    if (state != null && mounted) setState(() => _state = state);
  }

  Future<void> _decide(FeatureRequest r, bool approve) async {
    setState(() => _busy.add(r.id));
    final done = await runGuarded(
        context, () => _repo.decide(r.id, approve).then((_) => true));
    if (!mounted) return;
    setState(() => _busy.remove(r.id));
    if (done == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final state = _state;
    final org = _org(context);
    final waiting = state?.requests
            .where((r) =>
                r.atOrganisation && r.status == FeatureRequestStatus.pending)
            .toList() ??
        const <FeatureRequest>[];
    final modules =
        state?.modules.where((m) => m.inThisEdition && m.available).toList() ??
            const <ModuleState>[];

    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: _orgName != null
          ? tr(context, '$org churches', 'Makanisa ya $org')
          : tr(context, 'Your churches', 'Makanisa yako'),
      subtitle: tr(
        context,
        'Choose what churches use, and how much each church decides for '
            'itself.',
        'Chagua makanisa yanatumia nini, na kiasi gani kila kanisa linaamua '
            'lenyewe.',
      ),
      children: [
        if (_notAllowed)
          InfoBanner(
            text: tr(context, 'Only $org admins can change these.',
                'Wasimamizi wa $org pekee wanaweza kubadilisha haya.'),
          )
        else if (state == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if (waiting.isNotEmpty) ...[
            _heading(context,
                tr(context, 'Requests from churches', 'Maombi ya makanisa')),
            for (final r in waiting) _requestCard(r, modules),
            const SizedBox(height: 20),
          ],
          _heading(context, tr(context, 'Modules', 'Huduma')),
          for (final m in modules)
            InkWell(
              onTap: () => _setRule(m),
              child: ModuleRowLayout(
                icon: moduleIcon(m.icon),
                title: m.name(context),
                subtitle: _Rule.of(m).label(context),
                locked: m.policy != ModulePolicy.churchDecides,
                dimmed: !m.enabled,
                trailing: _busy.contains(m.key)
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(Icons.chevron_right_rounded, color: c.muted),
              ),
            ),
          const SizedBox(height: 24),
          _heading(
              context,
              tr(context, 'What churches may change',
                  'Makanisa yanaweza kubadilisha nini')),
          _freedom(
            title: tr(context, 'Their own words', 'Maneno yao wenyewe'),
            subtitle: tr(
              context,
              'For example "${vocab.one(context, Term.cell)}" or '
                  '"${vocab.one(context, Term.seniorPastor)}"',
              'Kwa mfano "${vocab.one(context, Term.cell)}" au '
                  '"${vocab.one(context, Term.seniorPastor)}"',
            ),
            value: state.freedoms.ownWords,
            onChanged: (v) => _setFreedoms(ChurchFreedoms(
                ownWords: v,
                guestAccess: state.freedoms.guestAccess,
                branding: state.freedoms.branding)),
          ),
          _freedom(
            title: tr(context, 'Guest access', 'Ruhusa kwa wageni'),
            subtitle: tr(
                context,
                'Whether visitors can browse without an account',
                'Kama wageni wanaweza kutazama bila akaunti'),
            value: state.freedoms.guestAccess,
            onChanged: (v) => _setFreedoms(ChurchFreedoms(
                ownWords: state.freedoms.ownWords,
                guestAccess: v,
                branding: state.freedoms.branding)),
          ),
          _freedom(
            title: tr(context, 'Logo and photo', 'Nembo na picha'),
            subtitle: tr(
                context,
                "The church's own picture in lists and on Home",
                'Picha ya kanisa lenyewe kwenye orodha na Nyumbani'),
            value: state.freedoms.branding,
            onChanged: (v) => _setFreedoms(ChurchFreedoms(
                ownWords: state.freedoms.ownWords,
                guestAccess: state.freedoms.guestAccess,
                branding: v)),
          ),
        ],
      ],
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4, top: 4),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: OnbColors.of(context).muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      );

  Widget _freedom({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final c = OnbColors.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        activeColor: c.primary,
        activeTrackColor: c.primary.withValues(alpha: 0.35),
        onChanged: onChanged,
        title: Text(title,
            style: TextStyle(color: c.text, fontWeight: FontWeight.w600)),
        subtitle:
            Text(subtitle, style: TextStyle(color: c.muted, fontSize: 13)),
      ),
    );
  }

  Widget _requestCard(FeatureRequest r, List<ModuleState> modules) {
    final c = OnbColors.of(context);
    final name = modules
            .where((m) => m.key == r.featureKey)
            .firstOrNull
            ?.name(context) ??
        r.featureKey ??
        '';
    final (what, approve) = switch (r.kind) {
      FeatureRequestKind.unlock => (
          tr(context, 'Unlock $name for their church',
              'Fungua $name kwa kanisa lao'),
          tr(context, 'Unlock', 'Fungua')
        ),
      FeatureRequestKind.access => (
          tr(context, 'Wants $name', 'Wanataka $name'),
          tr(context, 'Support', 'Unga mkono')
        ),
      FeatureRequestKind.newModule => (
          tr(context, 'Something new: ${r.title ?? ''}',
              'Kitu kipya: ${r.title ?? ''}'),
          tr(context, 'Support', 'Unga mkono')
        ),
    };
    final busy = _busy.contains(r.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.warn.withValues(alpha: c.isDark ? 0.14 : 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.churchName ?? '',
              style: TextStyle(color: c.muted, fontSize: 13)),
          const SizedBox(height: 2),
          Text(what,
              style: TextStyle(
                  color: c.text, fontSize: 15.5, fontWeight: FontWeight.w600)),
          if ((r.details ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(r.details!, style: TextStyle(color: c.muted, fontSize: 13.5)),
          ],
          if (r.kind != FeatureRequestKind.unlock) ...[
            const SizedBox(height: 4),
            Text(
              tr(context, 'Supporting it sends it on to the ChurchFleva team.',
                  'Ukiunga mkono, linatumwa kwa timu ya ChurchFleva.'),
              style: TextStyle(color: c.muted, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: tr(context, 'Decline', 'Kataa'),
                  onPressed: busy ? null : () => _decide(r, false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: approve,
                  loading: busy,
                  onPressed: busy ? null : () => _decide(r, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
