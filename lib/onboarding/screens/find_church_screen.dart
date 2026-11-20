import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '/app/edition.dart';
import '/app/router.dart';
import '../l10n.dart';
import '../location.dart';
import '../models.dart';
import '../onboarding_flow.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../vocabulary.dart';
import '../widgets/church_map.dart';
import '../widgets/onboarding_ui.dart';
import 'place_search_screen.dart';

/// Find a church: search by name; search a place (Bolt-style) or use the
/// phone's GPS to see the nearest churches; filter by denomination in the
/// shared app; switch between a list and a map; or type the code from the
/// church's QR poster.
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

  /// Every organisation (shared app only): denominations to filter by, and
  /// independent churches and ministries.
  List<Domain> _domains = [];

  /// The chosen denomination; null means all of them.
  Domain? _domain;

  /// Filter to independent churches and ministries (shared app only).
  bool _independentOnly = false;
  static const _independentKey = '__independent';

  /// A dedicated app for one independent church opens it straight away.
  bool _openedOnly = false;

  /// Churches are sorted by distance from here when set: the user's
  /// position ([_nearMe]) or a searched place ([_placeName]).
  LatLng? _near;
  String? _placeName;
  bool _nearMe = false;
  bool _locating = false;

  /// How far around a searched place to look.
  static const _radiusKm = 50.0;
  bool _mapView = false;
  List<Church>? _results;

  bool get _dedicated => AppEdition.current.isDedicated;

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
    final all = await runGuarded(
        context, () => _repo.domains(guestOnly: widget.guestMode));
    if (!mounted) return;
    if (all == null) {
      setState(() => _results = const []);
      return;
    }
    if (_dedicated) {
      // A dedicated app belongs to one organisation: never ask for it.
      _domain =
          all.where((d) => d.matches(AppEdition.current.domainId)).firstOrNull;
      _session.useOrganisationWords(_domain);
    } else {
      _domains = all;
    }
    await _search();
  }

  Future<void> _search() async {
    setState(() => _results = null);
    final list = await runGuarded(
      context,
      () => _repo.searchChurches(
        domainId: _domain?.id,
        query: _query.text,
        nearLatitude: _near?.latitude,
        nearLongitude: _near?.longitude,
        radiusKm: _placeName != null ? _radiusKm : null,
        guestOnly: widget.guestMode,
      ),
    );
    if (!mounted) return;
    if (list == null) {
      setState(() => _results = const []);
      return;
    }
    // In the shared app, guests only see organisations that allow them.
    final allowed = _domains.map((d) => d.id).toSet();
    var shown = _dedicated || allowed.isEmpty
        ? list
        : list.where((c) => allowed.contains(c.domainId)).toList();
    if (_independentOnly) {
      shown = shown
          .where((c) => c.organisationKind != OrganisationKind.denomination)
          .toList();
    }
    setState(() => _results = shown);
    _openIfOnlyChurch(shown);
  }

  /// A dedicated app for an independent church with one location: there is
  /// nothing to search, so its church opens at once (still closable).
  void _openIfOnlyChurch(List<Church> shown) {
    if (_openedOnly ||
        !_dedicated ||
        _domain == null ||
        _domain!.isDenomination ||
        shown.length != 1 ||
        _query.text.isNotEmpty) {
      return;
    }
    _openedOnly = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openChurch(shown.single);
    });
  }

  void _onQuery(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _toggleNearMe() async {
    if (_nearMe) {
      setState(() {
        _nearMe = false;
        _near = null;
      });
      _search();
      return;
    }
    setState(() => _locating = true);
    final here = await currentPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (here == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
          context,
          "Couldn't get your location. Turn location on, or filter by region "
              'instead.',
          'Imeshindikana kupata mahali ulipo. Washa location, au chuja kwa '
              'mkoa badala yake.',
        )),
      ));
      return;
    }
    setState(() {
      _near = here;
      _nearMe = true;
      _placeName = null;
    });
    _search();
  }

  Future<void> _pickPlace() async {
    final place = await PlaceSearchScreen.open(
      context,
      near: _near,
      hint: tr(context, 'Search an area, e.g. Mbezi Beach',
          'Tafuta eneo, mf. Mbezi Beach'),
    );
    if (place == null || !mounted) return;
    setState(() {
      _near = place.point;
      _placeName = place.name;
      _nearMe = false;
    });
    _search();
  }

  void _clearPlace() {
    setState(() {
      _near = null;
      _placeName = null;
    });
    _search();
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
        denomination: _denominationOf(church),
        guestMode: widget.guestMode,
        onAction: () async {
          Navigator.of(context).pop();
          if (widget.guestMode) {
            _session.setGuest(church: church);
            context.goNamed(OnbRoutes.guestHome);
          } else {
            final sent = await runGuarded(
                context, () => _repo.requestToJoin(church).then((_) => true));
            if (sent != true || !mounted) return;
            _session.setMembership(church, RequestStatus.pending);
            context.goNamed(OnbRoutes.membership);
          }
        },
      ),
    );
  }

  /// What a church belongs to, shared app only: its denomination's short
  /// name, or "Independent" / "Ministry".
  String? _denominationOf(Church church) {
    if (_dedicated) return null;
    return switch (church.organisationKind) {
      OrganisationKind.independentChurch =>
        tr(context, 'Independent', 'Kanisa huru'),
      OrganisationKind.ministry => tr(context, 'Ministry', 'Huduma'),
      OrganisationKind.denomination => _domains
              .where((d) => d.id == church.domainId)
              .firstOrNull
              ?.shortName ??
          (church.organisationShortName.isEmpty
              ? null
              : church.organisationShortName),
    };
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

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
    bool busy = false,
  }) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        avatar: busy
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : icon == null
                ? null
                : Icon(icon,
                    size: 16, color: selected ? Colors.white : c.primary),
        label: Text(label),
        selectedColor: c.primary,
        backgroundColor: c.surface,
        labelStyle: TextStyle(
          color: selected ? Colors.white : c.text,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: selected ? c.primary : c.line),
      ),
    );
  }

  Widget _denominationDropdown(OnbColors c) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _domain == null ? c.line : c.primary),
    );
    final value = _independentOnly ? _independentKey : _domain?.id;
    final hasIndependent = _domains.any((d) => !d.isDenomination);
    return DropdownButtonFormField<String?>(
      // Rebuilt when the selection changes so the field shows it.
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      dropdownColor: c.surface,
      borderRadius: BorderRadius.circular(14),
      style: TextStyle(color: c.text, fontSize: 15),
      icon: Icon(Icons.expand_more_rounded, color: c.muted),
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.church_outlined, color: c.muted),
        filled: true,
        fillColor: c.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(tr(context, 'All denominations', 'Madhehebu yote')),
        ),
        for (final d in _domains.where((d) => d.isDenomination))
          DropdownMenuItem<String?>(
            value: d.id,
            child: Text(
              d.name == d.shortName ? d.name : '${d.shortName} · ${d.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (hasIndependent)
          DropdownMenuItem<String?>(
            value: _independentKey,
            child: Text(
              tr(context, 'Independent churches and ministries',
                  'Makanisa huru na huduma'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (id) {
        setState(() {
          _independentOnly = id == _independentKey;
          _domain = _domains.where((d) => d.id == id).firstOrNull;
        });
        _search();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final results = _results;
    final near = _near;

    return OnboardingScaffold(
      step: widget.guestMode ? null : 2,
      steps: widget.guestMode ? null : 3,
      onBack: () => context.safePop(),
      title: widget.guestMode
          ? tr(context, 'Churches you can visit',
              'Makanisa unayoweza kutembelea')
          : tr(context, 'Find your church', 'Tafuta kanisa lako'),
      subtitle: widget.guestMode
          ? tr(
              context,
              'Browse their sermons, Word of the Day and events. No account '
                  'needed.',
              'Tazama mahubiri, Neno la Siku na matukio yao. Huhitaji akaunti.',
            )
          : tr(
              context,
              'Search by name, filter by location, find one near you, or '
                  "scan the QR code on your church's notice board.",
              'Tafuta kwa jina, chuja kwa mahali, tafuta karibu nawe, au '
                  'changanua msimbo wa QR kwenye ubao wa matangazo wa kanisa.',
            ),
      headerTrailing: IconButton.filledTonal(
        tooltip: tr(context, 'Scan church QR code', 'Changanua QR ya kanisa'),
        onPressed: _scanQr,
        icon: const Icon(Icons.qr_code_scanner_rounded),
      ),
      children: [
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
        // Denomination is just another filter, shared app only.
        if (!_dedicated && _domains.length > 1) ...[
          const SizedBox(height: 10),
          _denominationDropdown(c),
        ],
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip(
                icon: _placeName == null
                    ? Icons.search_rounded
                    : Icons.close_rounded,
                label: _placeName ?? tr(context, 'Search area', 'Tafuta eneo'),
                selected: _placeName != null,
                onTap: _placeName == null ? _pickPlace : _clearPlace,
              ),
              _chip(
                icon: Icons.near_me_rounded,
                label: tr(context, 'Near me', 'Karibu nami'),
                selected: _nearMe,
                busy: _locating,
                onTap: _toggleNearMe,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                results == null
                    ? ''
                    : [
                        tr(
                          context,
                          results.length == 1
                              ? '1 church'
                              : '${results.length} churches',
                          'Makanisa ${results.length}',
                        ),
                        if (_placeName != null)
                          tr(context, 'within ${_radiusKm.round()} km',
                              'ndani ya km ${_radiusKm.round()}')
                        else if (_nearMe)
                          tr(context, 'nearest first', 'ya karibu kwanza'),
                      ].join(' · '),
                style: TextStyle(color: c.muted, fontSize: 13),
              ),
            ),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                selectedBackgroundColor: c.primary,
                selectedForegroundColor: Colors.white,
                foregroundColor: c.text,
              ),
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.view_list_rounded, size: 18),
                  tooltip: tr(context, 'List', 'Orodha'),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  tooltip: tr(context, 'Map', 'Ramani'),
                ),
              ],
              selected: {_mapView},
              onSelectionChanged: (v) => setState(() => _mapView = v.first),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (results == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_mapView)
          SizedBox(
            height: 440,
            child: ChurchMap(
              churches: results,
              me: _nearMe ? near : null,
              onTap: _openChurch,
            ),
          )
        else if (results.isEmpty)
          _EmptyResults(guestMode: widget.guestMode)
        else
          for (final (i, church) in results.indexed)
            ChurchCard(
              church: church,
              showDivider: i < results.length - 1,
              denomination: _denominationOf(church),
              distanceKm: near == null || !church.hasLocation
                  ? null
                  : kmBetween(near, LatLng(church.latitude, church.longitude)),
              onTap: () => _openChurch(church),
            ),
        if (widget.guestMode) ...[
          const SizedBox(height: 16),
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
      ],
      // Always in view, under the list: adding a missing church.
      bottom: widget.guestMode
          ? null
          : _NotListedCard(
              onTap: () => context.pushNamed(OnbRoutes.createChurch),
            ),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      '${vocab.many(context, Term.seniorPastor)}, or someone '
                          'on their behalf, can add it.',
                      '${vocab.one(context, Term.seniorPastor)}, au mtu kwa '
                          'niaba yake, anaweza kuliongeza.',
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
    this.denomination,
  });

  final Church church;

  /// Shown in the shared app, where churches of many denominations mix.
  final String? denomination;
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
            Row(
              children: [
                ChurchAvatar(church: church, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        church.name,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      VerifiedBadge(verified: church.isVerified),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            row(Icons.place_outlined, '${church.address}, ${church.city}'),
            row(
                Icons.account_tree_outlined,
                [
                  if (widget.denomination != null) widget.denomination!,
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
    Church? church;
    try {
      church = await OnboardingRepository.instance.churchByCode(_code.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = friendlyError(context, e);
      });
      return;
    }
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
