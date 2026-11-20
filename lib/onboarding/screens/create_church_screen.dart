import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '/app/edition.dart';
import '/app/router.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_flow.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../vocabulary.dart';
import '../widgets/church_map.dart';
import '../widgets/onboarding_ui.dart';
import 'location_picker_screen.dart';

/// Register a church that is not listed, as its Senior Pastor or on the
/// pastor's behalf. In the shared app it can be a church in a denomination,
/// a new independent church, or a ministry (docs/org-structure.md). Only the
/// essentials are asked here; address, services, cells and departments
/// follow in Church setup. See docs/onboarding.md, Scenario 3.
class CreateChurchScreen extends StatefulWidget {
  const CreateChurchScreen({super.key});

  @override
  State<CreateChurchScreen> createState() => _CreateChurchScreenState();
}

enum _Step { role, organisation, details, pastor, review }

class _CreateChurchScreenState extends State<CreateChurchScreen> {
  final _repo = OnboardingRepository.instance;
  final _session = OnboardingSession.instance;
  late final ChurchDraft _draft;

  _Step _step = _Step.role;
  bool? _isSeniorPastor;
  List<Domain> _domains = [];
  List<OrgUnit> _units = [];
  bool _busy = false;

  final _name = TextEditingController();
  final _parent = TextEditingController();
  final _pFirst = TextEditingController();
  final _pMiddle = TextEditingController();
  final _pSurname = TextEditingController();
  final _pPhone = TextEditingController();
  final _position = TextEditingController();

  bool get _dedicated => AppEdition.current.isDedicated;

  @override
  void initState() {
    super.initState();
    final existing = _session.churchDraft;
    _draft = existing ?? ChurchDraft();
    // Resubmitting, or opened from the flow preview with a role chosen.
    if (existing != null) _isSeniorPastor = existing.isSeniorPastor;
    _name.text = _draft.name;
    _parent.text = _draft.parentName;
    _pFirst.text = _draft.pastorFirstName;
    _pMiddle.text = _draft.pastorMiddleName;
    _pSurname.text = _draft.pastorSurname;
    _pPhone.text = _draft.pastorPhone;
    _position.text = _draft.applicantPosition;
    _loadDomains();
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _parent,
      _pFirst,
      _pMiddle,
      _pSurname,
      _pPhone,
      _position,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDomains() async {
    _domains = await runGuarded(context, () => _repo.domains()) ?? const [];
    if (!mounted) return;
    if (_dedicated) {
      _draft.domainId = _domains
          .where((d) => d.matches(AppEdition.current.domainId))
          .firstOrNull
          ?.id;
    } else {
      _draft.domainId ??= _denominations.firstOrNull?.id;
    }
    _session.useOrganisationWords(_draft.newOrganisation == null ? _domain : null);
    await _loadUnits();
  }

  Future<void> _loadUnits() async {
    _units = _draft.domainId == null
        ? []
        : await runGuarded(
                context, () => _repo.filterUnits(_draft.domainId!)) ??
            const [];
    if (_units.every((u) => u.id != _draft.unitId)) _draft.unitId = null;
    if (mounted) setState(() {});
  }

  Domain? get _domain => _draft.newOrganisation != null
      ? null
      : _domains.where((d) => d.id == _draft.domainId).firstOrNull;

  /// Denominations a church can join (shared app). Independent churches
  /// and ministries are registered as new organisations instead.
  List<Domain> get _denominations =>
      _domains.where((d) => d.isDenomination).toList();

  bool get _newOrganisation => _draft.newOrganisation != null;

  String _label(String en, String sw) => isSwahili(context) ? sw : en;

  List<_Step> get _steps => [
        _Step.role,
        // A dedicated app's organisation is fixed by the build.
        if (!_dedicated) _Step.organisation,
        _Step.details,
        if (_isSeniorPastor == false) _Step.pastor,
        _Step.review,
      ];

  bool get _stepValid => switch (_step) {
        _Step.role => _isSeniorPastor != null,
        _Step.organisation => true,
        _Step.details => _name.text.trim().isNotEmpty &&
            (_newOrganisation ||
                (_draft.domainId != null &&
                    (!(_domain?.hasFilterLevel ?? true) ||
                        _draft.unitId != null) &&
                    (!_draft.isBranch ||
                        !(_domain?.isDenomination ?? true) ||
                        _parent.text.trim().isNotEmpty))) &&
            _draft.hasPin,
        _Step.pastor => _pFirst.text.trim().isNotEmpty &&
            _pSurname.text.trim().isNotEmpty &&
            _pPhone.text.trim().length >= 9 &&
            _position.text.trim().isNotEmpty,
        _Step.review => true,
      };

  void _sync() {
    _draft
      ..isSeniorPastor = _isSeniorPastor ?? true
      ..name = _name.text.trim()
      ..parentName = _draft.isBranch && (_domain?.isDenomination ?? false)
          ? _parent.text.trim()
          : ''
      ..pastorFirstName = _pFirst.text.trim()
      ..pastorMiddleName = _pMiddle.text.trim()
      ..pastorSurname = _pSurname.text.trim()
      ..pastorPhone = _pPhone.text.trim()
      ..applicantPosition = _position.text.trim();
  }

  void _back() {
    final i = _steps.indexOf(_step);
    if (i == 0) {
      context.safePop();
    } else {
      setState(() => _step = _steps[i - 1]);
    }
  }

  Future<void> _next() async {
    _sync();
    if (_step != _Step.review) {
      setState(() => _step = _steps[_steps.indexOf(_step) + 1]);
      return;
    }
    setState(() => _busy = true);
    final id = await runGuarded(context, () => _repo.submitChurch(_draft));
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) return;
    _session.setChurchDraft(_draft, RequestStatus.pending);
    context.goNamed(OnbRoutes.churchStatus);
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    final (title, subtitle) = switch (_step) {
      _Step.role => (
          tr(context, 'Register your church', 'Sajili kanisa lako'),
          tr(
            context,
            'Only the ${vocab.one(context, Term.seniorPastor)}, or someone they '
                'have authorised, can register a church. It is verified before '
                'it goes live.',
            '${vocab.one(context, Term.seniorPastor)} pekee, au mtu '
                'aliyeidhinishwa naye, anaweza kusajili kanisa. '
                'Linathibitishwa kabla ya kuanza kutumika.',
          ),
        ),
      _Step.organisation => (
          tr(context, 'What are you registering?', 'Unasajili nini?'),
          tr(
            context,
            'A church in a denomination is verified by the denomination. A new '
                'independent church or ministry is verified by the ChurchFleva '
                'team.',
            'Kanisa la dhehebu linathibitishwa na dhehebu lake. Kanisa huru au '
                'huduma mpya inathibitishwa na timu ya ChurchFleva.',
          ),
        ),
      _Step.details => (
          tr(context, 'Church details', 'Taarifa za kanisa'),
          tr(
            context,
            'Just the essentials. You can add the address, services, '
                '${vocab.inSentence(context, Term.cell, plural: true)} and '
                '${vocab.inSentence(context, Term.department, plural: true)} '
                'after submitting.',
            'Mambo muhimu tu. Unaweza kuongeza anwani, ibada, '
                '${vocab.inSentence(context, Term.cell, plural: true)} na '
                '${vocab.inSentence(context, Term.department, plural: true)} '
                'baada ya kuwasilisha.',
          ),
        ),
      _Step.pastor => (
          tr(context, 'Authorisation', 'Idhini'),
          tr(
            context,
            'Tell us who the ${vocab.one(context, Term.seniorPastor)} is. We '
                'may contact them to confirm this request.',
            'Tuambie ${vocab.one(context, Term.seniorPastor)} ni nani. Tunaweza '
                'kuwasiliana naye kuthibitisha ombi hili.',
          ),
        ),
      _Step.review => (
          tr(context, 'Check and submit', 'Hakiki na uwasilishe'),
          tr(
            context,
            'Your church will be submitted for verification. This usually '
                'takes 24 to 48 hours.',
            'Kanisa lako litawasilishwa kwa uthibitisho. Kwa kawaida huchukua '
                'saa 24 hadi 48.',
          ),
        ),
    };

    return OnboardingScaffold(
      step: steps.indexOf(_step) + 1,
      steps: steps.length,
      onBack: _back,
      icon: _step == _Step.role ? Icons.add_business_rounded : null,
      title: title,
      subtitle: subtitle,
      bottom: PrimaryButton(
        loading: _busy,
        label: _step == _Step.review
            ? tr(
                context, 'Submit for verification', 'Wasilisha kwa uthibitisho')
            : tr(context, 'Continue', 'Endelea'),
        icon: _step == _Step.review
            ? Icons.send_rounded
            : Icons.arrow_forward_rounded,
        onPressed: _stepValid ? _next : null,
      ),
      children: switch (_step) {
        _Step.role => _roleStep(),
        _Step.organisation => _organisationStep(),
        _Step.details => _detailsStep(),
        _Step.pastor => _pastorStep(),
        _Step.review => _reviewStep(),
      },
    );
  }

  List<Widget> _roleStep() => [
        _RoleCard(
          icon: Icons.person_pin_rounded,
          title: tr(context, 'I am the ${vocab.one(context, Term.seniorPastor)}',
              'Mimi ni ${vocab.one(context, Term.seniorPastor)}'),
          body: tr(
            context,
            'Register the church directly. Your identity is checked during '
                'verification.',
            'Sajili kanisa moja kwa moja. Utambulisho wako utahakikiwa wakati '
                'wa uthibitisho.',
          ),
          selected: _isSeniorPastor == true,
          onTap: () => setState(() => _isSeniorPastor = true),
        ),
        _RoleCard(
          icon: Icons.support_agent_rounded,
          title: tr(
              context,
              'The ${vocab.one(context, Term.seniorPastor)} authorised me',
              '${vocab.one(context, Term.seniorPastor)} ameniidhinisha'),
          body: tr(
            context,
            'Register on their behalf, for example as church secretary or '
                'an elder.',
            'Sajili kwa niaba yake, kwa mfano kama katibu au mzee wa kanisa.',
          ),
          selected: _isSeniorPastor == false,
          onTap: () => setState(() => _isSeniorPastor = false),
        ),
      ];

  void _chooseOrganisation(OrganisationKind? kind) {
    setState(() {
      _draft.newOrganisation = kind;
      if (kind == null) {
        _draft.domainId ??= _denominations.firstOrNull?.id;
      } else {
        _draft
          ..isBranch = false
          ..unitId = null;
        if (kind == OrganisationKind.ministry) _draft.hasBranches = false;
      }
    });
    // A new organisation starts on the default words.
    _session.useOrganisationWords(_domain);
  }

  List<Widget> _organisationStep() {
    final c = OnbColors.of(context);
    final kind = _draft.newOrganisation;
    return [
      _RoleCard(
        icon: Icons.account_tree_outlined,
        title: tr(context, 'A church in a denomination',
            'Kanisa lililo chini ya dhehebu'),
        body: tr(
          context,
          'For example a KLPT or TAG church. You pick the denomination next.',
          'Kwa mfano kanisa la KLPT au TAG. Utachagua dhehebu baadaye.',
        ),
        selected: kind == null,
        onTap: () => _chooseOrganisation(null),
      ),
      _RoleCard(
        icon: Icons.church_outlined,
        title: tr(context, 'An independent church', 'Kanisa huru'),
        body: tr(
          context,
          'Not part of a denomination. It can be one church or have '
              'branches.',
          'Halipo chini ya dhehebu. Linaweza kuwa kanisa moja au kuwa na '
              'matawi.',
        ),
        selected: kind == OrganisationKind.independentChurch,
        onTap: () => _chooseOrganisation(OrganisationKind.independentChurch),
      ),
      if (kind == OrganisationKind.independentChurch) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Text(
            tr(context, 'How many locations?', 'Lina maeneo mangapi?'),
            style: TextStyle(color: c.muted, fontWeight: FontWeight.w600),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ChoiceChips<bool>(
            options: const [false, true],
            selected: _draft.hasBranches,
            labelOf: (b) => b
                ? tr(context, 'Main church with branches',
                    'Kanisa mama na matawi')
                : tr(context, 'One location', 'Eneo moja'),
            onSelected: (b) => setState(() => _draft.hasBranches = b),
          ),
        ),
      ],
      _RoleCard(
        icon: Icons.volunteer_activism_outlined,
        title: tr(context, 'A ministry', 'Huduma'),
        body: tr(
          context,
          'An outreach, fellowship or media ministry, with or without its '
              'own congregation.',
          'Huduma ya uinjilisti, ushirika au vyombo vya habari, iwe na '
              'kusanyiko lake au la.',
        ),
        selected: kind == OrganisationKind.ministry,
        onTap: () => _chooseOrganisation(OrganisationKind.ministry),
      ),
    ];
  }

  List<Widget> _detailsStep() {
    final c = OnbColors.of(context);
    final domain = _domain;
    final unitLabel = domain == null
        ? ''
        : _label(domain.filterLevelLabel, domain.filterLevelLabelSw);
    return [
      FieldCard(
        icon: Icons.church_outlined,
        title: tr(context, 'Church', 'Kanisa'),
        children: [
          OnbTextField(
            controller: _name,
            label: _draft.newOrganisation == OrganisationKind.ministry
                ? tr(context, 'Official ministry name', 'Jina rasmi la huduma')
                : tr(context, 'Official church name', 'Jina rasmi la kanisa'),
            hint: tr(context, 'As registered', 'Kama lilivyosajiliwa'),
            required: true,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
          ),
          // Shared app, churches in a denomination only: a dedicated app's
          // organisation is fixed, and a new one has no levels to pick yet.
          if (!_dedicated && !_newOrganisation) ...[
            Text(
              tr(context, 'Denomination', 'Dhehebu'),
              style: TextStyle(color: c.muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ChoiceChips<Domain>(
              options: _denominations,
              selected: domain,
              labelOf: (d) => d.shortName,
              onSelected: (d) {
                setState(() {
                  _draft.domainId = d.id;
                  if (!d.usesParentChurch) _draft.isBranch = false;
                });
                _session.useOrganisationWords(d);
                _loadUnits();
              },
            ),
            const SizedBox(height: 16),
          ],
          if (domain != null && domain.hasFilterLevel) ...[
            Text(
              '$unitLabel *',
              style: TextStyle(color: c.muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ChoiceChips<OrgUnit>(
              options: _units,
              selected:
                  _units.where((u) => u.id == _draft.unitId).firstOrNull,
              labelOf: (u) => u.name,
              onSelected: (u) => setState(() => _draft.unitId = u.id),
            ),
          ],
          // Only where churches can be branches of a main church.
          if (domain?.usesParentChurch ?? false) ...[
            const SizedBox(height: 16),
            Text(
              tr(context, 'Type', 'Aina'),
              style: TextStyle(color: c.muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ChoiceChips<bool>(
              options: const [false, true],
              selected: _draft.isBranch,
              labelOf: (branch) => branch
                  ? _label(domain!.branchLabel, domain.branchLabelSw)
                  : _label(
                      domain!.parentChurchLabel, domain.parentChurchLabelSw),
              onSelected: (b) => setState(() => _draft.isBranch = b),
            ),
            // An independent church's branch belongs to its main church.
            if (_draft.isBranch && domain!.isDenomination) ...[
              const SizedBox(height: 12),
              OnbTextField(
                controller: _parent,
                label: tr(
                  context,
                  'Which ${domain.parentChurchLabel.toLowerCase()} is it under?',
                  'Iko chini ya ${domain.parentChurchLabelSw.toLowerCase()} gani?',
                ),
                required: true,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ],
        ],
      ),
      FieldCard(
        icon: Icons.place_outlined,
        title: tr(context, 'Location', 'Mahali'),
        subtitle: tr(
          context,
          'Search the area, then put the pin on the church building.',
          'Tafuta eneo, kisha weka alama juu ya jengo la kanisa.',
        ),
        children: [
          ChurchPinCard(
            draft: _draft,
            onPick: () async {
              if (await pickChurchPin(context, _draft)) setState(() {});
            },
          ),
        ],
      ),
    ];
  }

  List<Widget> _pastorStep() => [
        FieldCard(
          icon: Icons.person_outline_rounded,
          title: vocab.one(context, Term.seniorPastor),
          children: [
            OnbTextField(
              controller: _pFirst,
              label: tr(context, 'First name', 'Jina la kwanza'),
              required: true,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
            ),
            OnbTextField(
              controller: _pMiddle,
              label: tr(context, 'Middle name', 'Jina la kati'),
              textCapitalization: TextCapitalization.words,
            ),
            OnbTextField(
              controller: _pSurname,
              label: tr(context, 'Surname', 'Jina la ukoo'),
              required: true,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
            ),
            OnbTextField(
              controller: _pPhone,
              label: tr(context, "Pastor's phone", 'Simu ya mchungaji'),
              hint: '+255 7XX XXX XXX',
              required: true,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        FieldCard(
          icon: Icons.badge_outlined,
          title: tr(context, 'You', 'Wewe'),
          children: [
            OnbTextField(
              controller: _position,
              label: tr(context, 'Your position in the church',
                  'Nafasi yako kanisani'),
              hint: tr(context, 'e.g. Secretary, Elder, Administrator',
                  'mf. Katibu, Mzee, Msimamizi'),
              required: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ];

  List<Widget> _reviewStep() {
    final c = OnbColors.of(context);
    final domain = _domain;
    final unit = _units.where((u) => u.id == _draft.unitId).firstOrNull;
    final rows = <(String, String)>[
      (tr(context, 'Church', 'Kanisa'), _draft.name),
      if (_draft.hasPin)
        (
          tr(context, 'Location', 'Mahali'),
          [_draft.address, _draft.city].where((s) => s.isNotEmpty).join(', ')
        ),
      if (_draft.newOrganisation == OrganisationKind.independentChurch)
        (
          tr(context, 'Type', 'Aina'),
          _draft.hasBranches
              ? tr(context, 'Independent church with branches',
                  'Kanisa huru lenye matawi')
              : tr(context, 'Independent church', 'Kanisa huru')
        )
      else if (_draft.newOrganisation == OrganisationKind.ministry)
        (tr(context, 'Type', 'Aina'), tr(context, 'Ministry', 'Huduma'))
      else if (!_dedicated)
        (tr(context, 'Denomination', 'Dhehebu'), domain?.shortName ?? ''),
      if (domain != null && domain.hasFilterLevel)
        (
          _label(domain.filterLevelLabel, domain.filterLevelLabelSw),
          unit?.name ?? ''
        ),
      if (domain?.usesParentChurch ?? false)
        (
          tr(context, 'Type', 'Aina'),
          _draft.isBranch
              ? [
                  _label(domain!.branchLabel, domain.branchLabelSw),
                  if (_draft.parentName.isNotEmpty) _draft.parentName,
                ].join(' · ')
              : _label(domain!.parentChurchLabel, domain.parentChurchLabelSw)
        ),
      (
        vocab.one(context, Term.seniorPastor),
        _draft.isSeniorPastor
            ? tr(context, 'You', 'Wewe')
            : '${_draft.pastorFirstName} ${_draft.pastorSurname} · ${_draft.pastorPhone}'
      ),
      if (!_draft.isSeniorPastor)
        (tr(context, 'Your position', 'Nafasi yako'), _draft.applicantPosition),
    ];
    return [
      Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.line),
        ),
        child: Column(
          children: [
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(label,
                          style: TextStyle(color: c.muted, fontSize: 13)),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: TextStyle(
                            color: c.text, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      InfoBanner(
        icon: Icons.verified_user_outlined,
        text: _draft.isSeniorPastor
            ? tr(
                context,
                'As ${vocab.one(context, Term.seniorPastor)}, your identity is '
                    'verified during approval. Meanwhile you are the church '
                    'admin and can set it up.',
                'Kama ${vocab.one(context, Term.seniorPastor)}, utambulisho wako '
                    'unathibitishwa wakati wa idhini. Wakati huo wewe ni '
                    'msimamizi na unaweza kuliandaa.',
              )
            : tr(
                context,
                'The ${vocab.one(context, Term.seniorPastor)} will be asked to '
                    'confirm. Meanwhile you can set the church up.',
                '${vocab.one(context, Term.seniorPastor)} ataombwa '
                    'kuthibitisha. Wakati huo unaweza kuliandaa kanisa.',
              ),
      ),
    ];
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: selected ? c.primary.withValues(alpha: 0.08) : c.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? c.primary : c.line,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 30, color: c.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: c.text,
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(body,
                          style: TextStyle(color: c.muted, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? c.primary : c.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a church's pin on a small map, with a button to set or move it.
class ChurchPinCard extends StatelessWidget {
  const ChurchPinCard({super.key, required this.draft, required this.onPick});

  final ChurchDraft draft;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final pin = draft.hasPin ? LatLng(draft.latitude!, draft.longitude!) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pin != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 150,
              child: IgnorePointer(
                child: FlutterMap(
                  key: ValueKey(pin),
                  options: MapOptions(initialCenter: pin, initialZoom: 16),
                  children: [
                    ...baseMapLayers(),
                    MarkerLayer(markers: [
                      Marker(
                        point: pin,
                        width: 40,
                        height: 40,
                        alignment: Alignment.topCenter,
                        child:
                            Icon(Icons.location_on, size: 40, color: c.danger),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        if (pin != null && draft.address.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: c.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  [draft.address, draft.city]
                      .where((s) => s.isNotEmpty)
                      .join(', '),
                  style: TextStyle(color: c.text, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: Icon(pin == null
              ? Icons.add_location_alt_outlined
              : Icons.edit_location_alt_outlined),
          label: Text(pin == null
              ? tr(context, 'Set the church location *',
                  'Weka mahali pa kanisa *')
              : tr(context, 'Change location', 'Badilisha mahali')),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: c.primary,
            side: BorderSide(color: c.primary.withValues(alpha: 0.5)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens the Bolt-style picker (search, then pin) at the church's current
/// pin, or near the user, and fills the draft's location and address.
Future<bool> pickChurchPin(BuildContext context, ChurchDraft draft) async {
  var start = const LatLng(-6.79, 39.21);
  var zoom = 12.0;
  if (draft.hasPin) {
    start = LatLng(draft.latitude!, draft.longitude!);
    zoom = 17;
  }
  final picked = await LocationPickerScreen.pick(
    context,
    start: start,
    startZoom: zoom,
  );
  if (picked == null) return false;
  draft
    ..latitude = picked.point.latitude
    ..longitude = picked.point.longitude
    ..address = picked.addressLine
    ..area = picked.area ?? ''
    ..city = picked.city ?? picked.area ?? ''
    ..region = picked.region ?? ''
    ..countryCode = picked.countryCode;
  return true;
}
