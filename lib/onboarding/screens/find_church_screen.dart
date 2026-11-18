import 'dart:async';

import 'package:flutter/material.dart';

import '/app/edition.dart';
import '/app/router.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../sample_onboarding_repository.dart' show distanceKm;
import '../widgets/onboarding_ui.dart';

// Until GPS is wired up, "Near me" measures from central Dar es Salaam.
const _sampleLat = -6.7924;
const _sampleLng = 39.2083;

/// Find a church by name, by the domain's filter level (e.g. Province),
/// near me, or by the code on its QR poster.
///
/// Members ask to join; guests ([guestMode]) visit a church's public content.
class FindChurchScreen extends StatefulWidget {
  const FindChurchScreen({super.key, this.guestMode = false});

  final bool guestMode;

  @override
  State<FindChurchScreen> createState() => _FindChurchScreenState();
}

class _FindChurchScreenState extends State<FindChurchScreen> {
  final _repo = OnboardingRepository.instance;
  final _session = OnboardingSession.instance;
  final _query = TextEditingController();
  Timer? _debounce;

  List<Domain> _domains = [];
  Domain? _domain;
  List<OrgUnit> _units = [];
  OrgUnit? _unit;
  bool _nearMe = false;
  List<Church>? _results;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final edition = AppEdition.current;
    if (edition.isDedicated) {
      // A dedicated app belongs to one denomination: never ask for it.
      final all = await _repo.domains();
      _domain = all.where((d) => d.id == edition.domainId).firstOrNull;
    } else if (widget.guestMode && _session.guestDomain != null) {
      _domain = _session.guestDomain;
    } else {
      _domains = await _repo.domains(guestOnly: widget.guestMode);
      _domain = _domains.isNotEmpty ? _domains.first : null;
    }
    await _loadUnits();
    await _search();
  }

  Future<void> _loadUnits() async {
    _unit = null;
    _units = _domain == null ? [] : await _repo.filterUnits(_domain!.id);
    if (mounted) setState(() {});
  }

  Future<void> _search() async {
    setState(() => _results = null);
    final list = await _repo.searchChurches(
      domainId: _domain?.id,
      query: _query.text,
      unitId: _unit?.id,
      nearLatitude: _nearMe ? _sampleLat : null,
      nearLongitude: _nearMe ? _sampleLng : null,
      guestOnly: widget.guestMode,
    );
    if (mounted) setState(() => _results = list);
  }

  void _onQuery(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _openChurch(Church church) async {
    final c = OnbColors.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ChurchSheet(
        church: church,
        guestMode: widget.guestMode,
        onAction: () async {
          Navigator.of(context).pop();
          if (widget.guestMode) {
            _session.setGuest(church: church);
            context.goNamed(OnbRoutes.guestHome);
          } else {
            await _repo.requestToJoin(church);
            _session.setMembership(church, RequestStatus.pending);
            if (mounted) context.goNamed(OnbRoutes.membership);
          }
        },
      ),
    );
  }

  Future<void> _scanQr() async {
    final c = OnbColors.of(context);
    final church = await showModalBottomSheet<Church>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _QrSheet(),
    );
    if (church != null && mounted) _openChurch(church);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final domain = _domain;
    final unitLabel = domain == null
        ? ''
        : (isSwahili(context)
            ? domain.filterLevelLabelSw
            : domain.filterLevelLabel);
    final results = _results;

    return OnboardingScaffold(
      step: widget.guestMode ? null : 2,
      steps: widget.guestMode ? null : 3,
      onBack: () => context.safePop(),
      title: widget.guestMode
          ? tr(context, 'Choose a church to visit',
              'Chagua kanisa la kutembelea')
          : tr(context, 'Find your church', 'Tafuta kanisa lako'),
      subtitle: widget.guestMode
          ? tr(
              context,
              '${domain?.shortName ?? ''} churches that welcome guests.',
              'Makanisa ya ${domain?.shortName ?? ''} yanayokaribisha wageni.',
            )
          : tr(
              context,
              'Search by name, browse by $unitLabel, find one near you, or '
                  "scan the QR code on your church's notice board.",
              'Tafuta kwa jina, kwa $unitLabel, karibu nawe, au changanua '
                  'msimbo wa QR kwenye ubao wa matangazo wa kanisa lako.',
            ),
      headerTrailing: IconButton.filledTonal(
        tooltip: tr(context, 'Scan church QR code', 'Changanua QR ya kanisa'),
        onPressed: _scanQr,
        icon: const Icon(Icons.qr_code_scanner_rounded),
      ),
      children: [
        if (!widget.guestMode && _domains.length > 1) ...[
          Text(
            tr(context, 'Denomination', 'Dhehebu'),
            style: TextStyle(color: c.muted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ChoiceChips<Domain>(
            options: _domains,
            selected: _domain,
            labelOf: (d) => d.shortName,
            onSelected: (d) async {
              setState(() => _domain = d);
              await _loadUnits();
              _search();
            },
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _query,
          onChanged: _onQuery,
          style: TextStyle(color: c.text),
          decoration: InputDecoration(
            hintText: tr(context, 'Church name, town or code',
                'Jina la kanisa, mji au msimbo'),
            prefixIcon: Icon(Icons.search_rounded, color: c.muted),
            filled: true,
            fillColor: c.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: c.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: c.line),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                selected: _nearMe,
                onSelected: (v) {
                  setState(() => _nearMe = v);
                  _search();
                },
                avatar: Icon(Icons.near_me_rounded,
                    size: 16, color: _nearMe ? Colors.white : c.primary),
                label: Text(tr(context, 'Near me', 'Karibu nami')),
                showCheckmark: false,
                selectedColor: c.primary,
                labelStyle: TextStyle(
                  color: _nearMe ? Colors.white : c.text,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide(color: _nearMe ? c.primary : c.line),
                backgroundColor: c.surface,
              ),
              const SizedBox(width: 8),
              for (final unit in _units) ...[
                ChoiceChip(
                  selected: _unit?.id == unit.id,
                  onSelected: (v) {
                    setState(() => _unit = v ? unit : null);
                    _search();
                  },
                  label: Text(unit.name),
                  showCheckmark: false,
                  selectedColor: c.primary,
                  labelStyle: TextStyle(
                    color: _unit?.id == unit.id ? Colors.white : c.text,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                      color: _unit?.id == unit.id ? c.primary : c.line),
                  backgroundColor: c.surface,
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (_nearMe)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tr(context, 'Sorted by distance from you',
                  'Yamepangwa kwa umbali kutoka ulipo'),
              style: TextStyle(color: c.muted, fontSize: 12.5),
            ),
          ),
        const SizedBox(height: 14),
        if (results == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (results.isEmpty)
          _EmptyResults(guestMode: widget.guestMode)
        else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              tr(
                context,
                results.length == 1
                    ? '1 church found'
                    : '${results.length} churches found',
                'Makanisa ${results.length} yamepatikana',
              ),
              style: TextStyle(color: c.muted, fontSize: 13),
            ),
          ),
          for (final church in results)
            ChurchCard(
              church: church,
              distanceKm:
                  _nearMe ? distanceKm(_sampleLat, _sampleLng, church) : null,
              onTap: () => _openChurch(church),
            ),
        ],
        const SizedBox(height: 8),
        if (!widget.guestMode)
          _NotListedCard(
            onTap: () => context.pushNamed(OnbRoutes.createChurch),
          )
        else
          Text(
            tr(
              context,
              "Can't find a church? Some churches are for members only. "
                  'Create an account to ask to join.',
              'Huoni kanisa? Baadhi ya makanisa ni ya washirika tu. '
                  'Fungua akaunti uombe kujiunga.',
            ),
            style: TextStyle(color: c.muted, fontSize: 13, height: 1.4),
          ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.guestMode});

  final bool guestMode;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Icon(Icons.church_outlined, size: 48, color: c.muted),
          const SizedBox(height: 10),
          Text(
            tr(context, 'No churches found', 'Hakuna kanisa lililopatikana'),
            style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            guestMode
                ? tr(context, 'Try another name or area.',
                    'Jaribu jina au eneo lingine.')
                : tr(
                    context,
                    'Try another name or area, or add your church below.',
                    'Jaribu jina au eneo lingine, au ongeza kanisa lako hapa chini.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: c.muted),
          ),
        ],
      ),
    );
  }
}

class _NotListedCard extends StatelessWidget {
  const _NotListedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.accent.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.add_business_rounded, color: c.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context, 'Church not listed?', 'Kanisa halipo?'),
                    style:
                        TextStyle(color: c.text, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(
                      context,
                      'Senior Pastors, or someone on their behalf, can add it.',
                      'Mchungaji Kiongozi, au mtu kwa niaba yake, anaweza kuliongeza.',
                    ),
                    style: TextStyle(color: c.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class _ChurchSheet extends StatefulWidget {
  const _ChurchSheet({
    required this.church,
    required this.guestMode,
    required this.onAction,
  });

  final Church church;
  final bool guestMode;
  final Future<void> Function() onAction;

  @override
  State<_ChurchSheet> createState() => _ChurchSheetState();
}

class _ChurchSheetState extends State<_ChurchSheet> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final church = widget.church;
    Widget row(IconData icon, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: c.muted),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: TextStyle(color: c.text))),
            ],
          ),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              church.name,
              style: TextStyle(
                color: c.text,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            VerifiedBadge(verified: church.isVerified),
            const SizedBox(height: 12),
            row(Icons.place_outlined, '${church.address}, ${church.city}'),
            row(
                Icons.account_tree_outlined,
                [
                  church.unitName,
                  if (church.parentName != null)
                    tr(context, 'Branch of ${church.parentName}',
                        'Tawi la ${church.parentName}'),
                ].join(' · ')),
            row(Icons.person_outline_rounded, church.seniorPastor),
            row(Icons.schedule_rounded, church.serviceTimes.join(' · ')),
            row(
                Icons.groups_outlined,
                tr(context, '${church.memberCount} members',
                    'Washirika ${church.memberCount}')),
            const SizedBox(height: 12),
            if (!church.isVerified && !widget.guestMode)
              InfoBanner(
                icon: Icons.hourglass_top_rounded,
                color: c.warn,
                text: tr(
                  context,
                  'This church is awaiting verification. You can still ask to '
                      'join; you will be notified once it is verified.',
                  'Kanisa hili linasubiri uthibitisho. Bado unaweza kuomba '
                      'kujiunga; utajulishwa likishathibitishwa.',
                ),
              ),
            PrimaryButton(
              loading: _busy,
              icon: widget.guestMode
                  ? Icons.visibility_outlined
                  : Icons.how_to_reg_rounded,
              label: widget.guestMode
                  ? tr(context, 'Visit as guest', 'Tembelea kama mgeni')
                  : tr(context, 'Ask to join', 'Omba kujiunga'),
              onPressed: () async {
                setState(() => _busy = true);
                await widget.onAction();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Camera scanning arrives with the mobile build; the code printed under the
/// QR works everywhere.
class _QrSheet extends StatefulWidget {
  const _QrSheet();

  @override
  State<_QrSheet> createState() => _QrSheetState();
}

class _QrSheetState extends State<_QrSheet> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final church = await OnboardingRepository.instance.churchByCode(_code.text);
    if (!mounted) return;
    if (church == null) {
      setState(() {
        _busy = false;
        _error = tr(context, 'No church has that code.',
            'Hakuna kanisa lenye msimbo huo.');
      });
      return;
    }
    Navigator.of(context).pop(church);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Scan your church QR code',
                'Changanua msimbo wa QR wa kanisa'),
            style: TextStyle(
                color: c.text, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          Container(
            height: 170,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.line, width: 1.4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.qr_code_2_rounded, size: 64, color: c.muted),
                const SizedBox(height: 8),
                Text(
                  tr(context, 'Camera scanning comes with the phone app',
                      'Kuchanganua kwa kamera kunakuja na programu ya simu'),
                  style: TextStyle(color: c.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr(context, 'Or type the code printed under the QR',
                'Au andika msimbo ulioandikwa chini ya QR'),
            style: TextStyle(color: c.text, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          OnbTextField(
            controller: _code,
            label: tr(context, 'Church code', 'Msimbo wa kanisa'),
            hint: 'KLPT-BOKO',
            textCapitalization: TextCapitalization.characters,
            errorText: _error,
            onChanged: (_) => setState(() {}),
          ),
          PrimaryButton(
            label: tr(context, 'Find church', 'Tafuta kanisa'),
            loading: _busy,
            onPressed: _code.text.trim().length >= 3 ? _find : null,
          ),
        ],
      ),
    );
  }
}
