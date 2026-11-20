import 'package:flutter/material.dart';

import '/app/router.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/onboarding_session.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'modules.dart';
import 'modules_repository.dart';
import 'organisation_modules_screen.dart';

/// A church admin chooses which parts of the app the church uses
/// (docs/modules.md): switches what the church decides, asks its
/// organisation to unlock what it decides, and asks for special modules or
/// something new.
class ChurchModulesScreen extends StatefulWidget {
  const ChurchModulesScreen({super.key});

  static const routeName = 'churchModules';
  static const routePath = '/church/modules';

  @override
  State<ChurchModulesScreen> createState() => _ChurchModulesScreenState();
}

class _ChurchModulesScreenState extends State<ChurchModulesScreen> {
  final _repo = ModulesRepository.instance;
  ChurchModules? _state;
  bool _orgAdmin = false;
  final Set<String> _busy = {};
  bool _failed = false;

  String get _churchId => OnboardingSession.instance.church?.id ?? 'c-boko';
  String? get _domainId => OnboardingSession.instance.church?.domainId;

  bool get _knownOrg =>
      OnboardingSession.instance.church?.organisationShortName.isNotEmpty ==
      true;

  /// "KLPT", or "your organisation" when unknown.
  String _org(BuildContext context) {
    final name = OnboardingSession.instance.church?.organisationShortName;
    return name == null || name.isEmpty
        ? tr(context, 'your organisation', 'uongozi wako')
        : name;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    final state = await runGuarded(context, () => _repo.church(_churchId));
    if (!mounted) return;
    if (state == null) {
      setState(() => _failed = true);
      return;
    }
    // Organisation admins also get a way to their churches' settings.
    final org = OnboardingSession.instance.church == null
        ? await _repo.organisation('preview')
        : _domainId == null
            ? null
            : await _repo.organisation(_domainId!).catchError((_) => null);
    if (!mounted) return;
    setState(() {
      _state = state;
      _orgAdmin = org != null;
    });
    _publish(state);
  }

  /// Home follows the change at once.
  void _publish(ChurchModules state) => Modules.current = {
        for (final m in state.modules) m.key: m.enabled,
      };

  Future<void> _toggle(ModuleState m, bool on) async {
    setState(() => _busy.add(m.key));
    final state = await runGuarded(
        context, () => _repo.setChurchModule(_churchId, m.key, on));
    if (!mounted) return;
    setState(() {
      _busy.remove(m.key);
      if (state != null) _state = state;
    });
    if (state != null) _publish(state);
  }

  Future<void> _ask(ModuleState m) async {
    setState(() => _busy.add(m.key));
    final sent = await runGuarded(
        context, () => _repo.request(_churchId, key: m.key).then((_) => true));
    if (!mounted) return;
    setState(() => _busy.remove(m.key));
    if (sent == true) {
      _snack(m.control == ModuleControl.organisation
          ? tr(context, 'Sent to ${_org(context)}.',
              'Imetumwa kwa ${_org(context)}.')
          : tr(context, 'Request sent.', 'Ombi limetumwa.'));
      _load();
    }
  }

  Future<void> _askForNew() async {
    final idea = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OnbColors.of(context).surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _NewModuleSheet(org: _org(context)),
    );
    if (idea == null || !mounted) return;
    final sent = await runGuarded(
      context,
      () => _repo
          .request(_churchId, title: idea.$1, details: idea.$2)
          .then((_) => true),
    );
    if (sent == true && mounted) {
      _snack(tr(
          context, 'Sent. We will let you know.', 'Imetumwa. Tutakujulisha.'));
      _load();
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final state = _state;
    final modules =
        state?.modules.where((m) => m.inThisEdition).toList() ?? const [];
    final ours = modules
        .where((m) => m.available && m.control == ModuleControl.church)
        .toList();
    final set = modules
        .where((m) => m.available && m.control == ModuleControl.organisation)
        .toList();
    final special = modules.where((m) => !m.available).toList();
    final org = _org(context);

    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'What your church uses', 'Kanisa lako linatumia nini'),
      subtitle: tr(
        context,
        'Turn parts of the app on or off for your members. Some are decided '
            'by $org.',
        'Washa au zima sehemu za programu kwa washirika wako. Baadhi '
            'zinaamuliwa na $org.',
      ),
      bottom: state?.canManage == true
          ? SecondaryButton(
              icon: Icons.lightbulb_outline_rounded,
              label: tr(context, 'Ask for something new', 'Omba kitu kipya'),
              onPressed: _askForNew,
            )
          : null,
      children: [
        if (_failed)
          _Retry(onRetry: _load)
        else if (state == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if (_orgAdmin)
            _LinkRow(
              icon: Icons.account_tree_outlined,
              title: _knownOrg
                  ? tr(context, 'Settings for all $org churches',
                      'Mipangilio ya makanisa yote ya $org')
                  : tr(context, 'Settings for all your churches',
                      'Mipangilio ya makanisa yako yote'),
              subtitle: tr(context, 'Defaults, locks and requests',
                  'Chaguo-msingi, vizuizi na maombi'),
              onTap: () =>
                  context.pushNamed(OrganisationModulesScreen.routeName),
            ),
          if (!state.canManage)
            InfoBanner(
              text: tr(
                context,
                'Only church admins can change these.',
                'Wasimamizi wa kanisa pekee wanaweza kubadilisha haya.',
              ),
            ),
          if (ours.isNotEmpty) ...[
            _Heading(
                tr(context, 'Your church decides', 'Kanisa lako linaamua')),
            for (final m in ours)
              _ModuleRow(
                module: m,
                trailing: _busy.contains(m.key)
                    ? const _Spinner()
                    : Switch(
                        value: m.enabled,
                        activeColor: c.primary,
                        activeTrackColor: c.primary.withValues(alpha: 0.35),
                        onChanged:
                            state.canManage ? (on) => _toggle(m, on) : null,
                      ),
              ),
          ],
          if (set.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Heading(tr(context, 'Set by $org', 'Imewekwa na $org')),
            for (final m in set)
              _ModuleRow(
                module: m,
                status: m.enabled
                    ? tr(context, 'Always on', 'Imewashwa kila wakati')
                    : tr(context, 'Off for all churches',
                        'Imezimwa kwa makanisa yote'),
                locked: true,
                trailing: _askButton(m, state.canManage,
                    tr(context, 'Ask to unlock', 'Omba ifunguliwe')),
              ),
          ],
          if (special.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Heading(tr(context, 'Special modules', 'Huduma maalum')),
            for (final m in special)
              _ModuleRow(
                module: m,
                status: tr(context, 'Made for another church',
                    'Imetengenezwa kwa kanisa lingine'),
                trailing: _askButton(
                    m, state.canManage, tr(context, 'Ask for it', 'Iombe')),
              ),
          ],
          if (state.requests.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Heading(tr(context, 'Your requests', 'Maombi yako')),
            for (final r in state.requests)
              _RequestRow(
                request: r,
                moduleName: modules
                    .where((m) => m.key == r.featureKey)
                    .firstOrNull
                    ?.name(context),
                org: org,
              ),
          ],
        ],
      ],
    );
  }

  Widget _askButton(ModuleState m, bool canManage, String label) {
    final c = OnbColors.of(context);
    if (_busy.contains(m.key)) return const _Spinner();
    if (m.requested) {
      return Text(
        tr(context, 'Requested', 'Imeombwa'),
        style: TextStyle(color: c.muted, fontWeight: FontWeight.w600),
      );
    }
    if (!canManage) return const SizedBox.shrink();
    return TextButton(
      onPressed: () => _ask(m),
      style: TextButton.styleFrom(foregroundColor: c.primary),
      child: Text(label),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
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
}

/// One module: icon, name, what it does or its status, and a control.
class ModuleRowLayout extends StatelessWidget {
  const ModuleRowLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.locked = false,
    this.dimmed = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool locked;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: dimmed
                  ? c.surfaceAlt
                  : c.primary.withValues(alpha: c.isDark ? 0.2 : 0.09),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: dimmed ? c.muted : c.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(children: [
                      if (locked)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(Icons.lock_outline_rounded,
                                size: 13, color: c.muted),
                          ),
                        ),
                      TextSpan(text: subtitle),
                    ]),
                    style: TextStyle(color: c.muted, fontSize: 13, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          // A long button label never squeezes the name off the row.
          ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.4),
            child: trailing,
          ),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.module,
    required this.trailing,
    this.status,
    this.locked = false,
  });

  final ModuleState module;
  final Widget trailing;
  final String? status;
  final bool locked;

  @override
  Widget build(BuildContext context) => ModuleRowLayout(
        icon: moduleIcon(module.icon),
        title: module.name(context),
        subtitle: status ?? module.description(context),
        trailing: trailing,
        locked: locked,
        dimmed: !module.enabled,
      );
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({
    required this.request,
    required this.moduleName,
    required this.org,
  });

  final FeatureRequest request;
  final String? moduleName;
  final String org;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final what = switch (request.kind) {
      FeatureRequestKind.unlock =>
        tr(context, 'Unlock ${moduleName ?? ''}', 'Fungua ${moduleName ?? ''}'),
      FeatureRequestKind.access => moduleName ?? '',
      FeatureRequestKind.newModule => request.title ?? '',
    };
    final (label, color) = switch (request.status) {
      FeatureRequestStatus.approved => (
          tr(context, 'Approved', 'Imekubaliwa'),
          c.accent
        ),
      FeatureRequestStatus.declined => (
          tr(context, 'Declined', 'Imekataliwa'),
          c.danger
        ),
      FeatureRequestStatus.pending => (
          request.atOrganisation
              ? tr(context, 'Waiting for $org', 'Inasubiri $org')
              : tr(context, 'Waiting for ChurchFleva', 'Inasubiri ChurchFleva'),
          c.warn
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(what,
              style: TextStyle(color: c.text, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w600)),
          if ((request.reason ?? '').isNotEmpty)
            Text(request.reason!,
                style: TextStyle(color: c.muted, fontSize: 13)),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: c.primary.withValues(alpha: c.isDark ? 0.18 : 0.07),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: c.text, fontWeight: FontWeight.w700)),
                      Text(subtitle,
                          style: TextStyle(color: c.muted, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 48,
        height: 32,
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Text(tr(context, "Couldn't load these.", 'Imeshindikana kupakia.'),
                style: TextStyle(color: OnbColors.of(context).muted)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              child: Text(tr(context, 'Try again', 'Jaribu tena')),
            ),
          ],
        ),
      );
}

/// "Ask for something new": a short name and what it should do.
class _NewModuleSheet extends StatefulWidget {
  const _NewModuleSheet({required this.org});

  final String org;

  @override
  State<_NewModuleSheet> createState() => _NewModuleSheetState();
}

class _NewModuleSheetState extends State<_NewModuleSheet> {
  final _title = TextEditingController();
  final _details = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr(context, 'Ask for something new', 'Omba kitu kipya'),
              style: TextStyle(
                  color: c.text, fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              tr(
                context,
                'It goes to ${widget.org} first, then to the ChurchFleva '
                    'team.',
                'Linaenda kwa ${widget.org} kwanza, kisha kwa timu ya '
                    'ChurchFleva.',
              ),
              style: TextStyle(color: c.muted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            OnbTextField(
              controller: _title,
              label: tr(context, 'What is it?', 'Ni nini?'),
              hint: tr(context, 'e.g. Choir rota', 'mf. Ratiba ya kwaya'),
              required: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
            ),
            OnbTextField(
              controller: _details,
              label:
                  tr(context, 'What should it do?', 'Linapaswa kufanya nini?'),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: tr(context, 'Send', 'Tuma'),
              icon: Icons.send_rounded,
              onPressed: _title.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context)
                      .pop((_title.text.trim(), _details.text.trim())),
            ),
          ],
        ),
      ),
    );
  }
}
