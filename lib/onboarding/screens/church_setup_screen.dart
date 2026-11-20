import 'package:flutter/material.dart';

import '/app/router.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_flow.dart';
import '../onboarding_repository.dart';
import '../onboarding_session.dart';
import '../vocabulary.dart';
import '../widgets/onboarding_ui.dart';
import 'create_church_screen.dart' show ChurchPinCard, pickChurchPin;

/// Set up a newly registered church while it waits for verification:
/// location and contact, services, about, and its first cells, departments
/// and groups, so the church is ready when members start joining.
class ChurchSetupScreen extends StatefulWidget {
  const ChurchSetupScreen({super.key});

  @override
  State<ChurchSetupScreen> createState() => _ChurchSetupScreenState();
}

class _ChurchSetupScreenState extends State<ChurchSetupScreen> {
  final _session = OnboardingSession.instance;
  final _repo = OnboardingRepository.instance;
  late final ChurchDraft _draft;
  ChurchSetupSuggestions _suggestions = const ChurchSetupSuggestions();
  bool _busy = false;

  final _address = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _about = TextEditingController();

  @override
  void initState() {
    super.initState();
    _draft = _session.churchDraft ?? ChurchDraft();
    _address.text = _draft.address;
    _city.text = _draft.city;
    _phone.text = _draft.phone;
    _email.text = _draft.email;
    _about.text = _draft.about;
    _repo.setupSuggestions(_draft.domainId).then((s) {
      if (mounted) setState(() => _suggestions = s);
    }).catchError((Object _) {});
  }

  @override
  void dispose() {
    for (final c in [_address, _city, _phone, _email, _about]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    _draft
      ..address = _address.text.trim()
      ..city = _city.text.trim()
      ..phone = _phone.text.trim()
      ..email = _email.text.trim()
      ..about = _about.text.trim();
    setState(() => _busy = true);
    final saved = await runGuarded(
        context, () => _repo.saveChurchSetup(_draft).then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved != true) return;
    _session.setChurchDraft(
        _draft, _session.churchStatus ?? RequestStatus.pending);
    context.safePop();
  }

  @override
  Widget build(BuildContext context) {
    final name = _draft.name.isEmpty
        ? tr(context, 'your church', 'kanisa lako')
        : _draft.name;
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      icon: Icons.tune_rounded,
      title: tr(context, 'Set up $name', 'Andaa $name'),
      subtitle: tr(
        context,
        'Everything here is optional and can be changed later from the admin '
            'panel.',
        'Kila kitu hapa si lazima na kinaweza kubadilishwa baadaye kwenye '
            'paneli ya msimamizi.',
      ),
      bottom: PrimaryButton(
        loading: _busy,
        icon: Icons.check_rounded,
        label: tr(context, 'Save', 'Hifadhi'),
        onPressed: _save,
      ),
      children: [
        FieldCard(
          icon: Icons.place_outlined,
          title: tr(context, 'Location and contact', 'Mahali na mawasiliano'),
          children: [
            OnbTextField(
              controller: _address,
              label: tr(context, 'Street or landmark', 'Mtaa au alama'),
            ),
            OnbTextField(
              controller: _city,
              label: tr(context, 'Town or city', 'Mji'),
              textCapitalization: TextCapitalization.words,
            ),
            OnbTextField(
              controller: _phone,
              label: tr(context, 'Church phone', 'Simu ya kanisa'),
              hint: '+255 7XX XXX XXX',
              keyboardType: TextInputType.phone,
            ),
            OnbTextField(
              controller: _email,
              label: tr(context, 'Church email', 'Barua pepe ya kanisa'),
              keyboardType: TextInputType.emailAddress,
            ),
            ChurchPinCard(
              draft: _draft,
              onPick: () async {
                if (!await pickChurchPin(context, _draft)) return;
                setState(() {
                  _address.text = _draft.address;
                  _city.text = _draft.city;
                });
              },
            ),
          ],
        ),
        _ListEditor(
          icon: Icons.schedule_rounded,
          title: tr(context, 'Service times', 'Nyakati za ibada'),
          addLabel: tr(context, 'Add a service', 'Ongeza ibada'),
          hint: tr(context, 'Sunday 10:30', 'Jumapili 10:30'),
          items: _draft.serviceTimes,
          onChanged: () => setState(() {}),
        ),
        FieldCard(
          icon: Icons.info_outline_rounded,
          title: tr(context, 'About the church', 'Kuhusu kanisa'),
          children: [
            TextField(
              controller: _about,
              maxLines: 4,
              style: TextStyle(color: OnbColors.of(context).text),
              decoration: InputDecoration(
                hintText: tr(
                  context,
                  'A short welcome for visitors and new members',
                  'Ukaribisho mfupi kwa wageni na washirika wapya',
                ),
                filled: true,
                fillColor: OnbColors.of(context).bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        _ListEditor(
          icon: Icons.groups_2_outlined,
          title: vocab.many(context, Term.cell),
          subtitle: tr(context, 'Home fellowships members can join',
              'Ushirika wa nyumbani ambao washirika wanaweza kujiunga'),
          addLabel: tr(
              context,
              'Add ${vocab.aOrAn(context, Term.cell)}',
              'Ongeza ${vocab.inSentence(context, Term.cell)}'),
          hint: tr(context, 'e.g. Morning Star', 'mf. Nyota ya Asubuhi'),
          items: _draft.cells,
          onChanged: () => setState(() {}),
        ),
        _ListEditor(
          icon: Icons.account_tree_outlined,
          title: vocab.many(context, Term.department),
          addLabel: tr(
              context,
              'Add ${vocab.aOrAn(context, Term.department)}',
              'Ongeza ${vocab.inSentence(context, Term.department)}'),
          items: _draft.departments,
          suggestions: _suggestions.departments,
          onChanged: () => setState(() {}),
        ),
        _ListEditor(
          icon: Icons.diversity_3_outlined,
          title: vocab.many(context, Term.group),
          addLabel: tr(
              context,
              'Add ${vocab.aOrAn(context, Term.group)}',
              'Ongeza ${vocab.inSentence(context, Term.group)}'),
          items: _draft.groups,
          suggestions: _suggestions.groups,
          onChanged: () => setState(() {}),
        ),
      ],
    );
  }
}

/// A titled list of names (cells, departments, services) with an add field
/// and optional one-tap suggestions.
class _ListEditor extends StatefulWidget {
  const _ListEditor({
    required this.icon,
    required this.title,
    required this.addLabel,
    required this.items,
    required this.onChanged,
    this.subtitle,
    this.hint,
    this.suggestions = const [],
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String addLabel;
  final String? hint;
  final List<String> items;
  final List<String> suggestions;
  final VoidCallback onChanged;

  @override
  State<_ListEditor> createState() => _ListEditorState();
}

class _ListEditorState extends State<_ListEditor> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add(String value) {
    final v = value.trim();
    if (v.isEmpty || widget.items.contains(v)) return;
    widget.items.add(v);
    _input.clear();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final remaining =
        widget.suggestions.where((s) => !widget.items.contains(s)).toList();
    return FieldCard(
      icon: widget.icon,
      title: widget.title,
      subtitle: widget.subtitle,
      trailing: widget.items.isEmpty
          ? null
          : Text(
              '${widget.items.length}',
              style: TextStyle(color: c.muted, fontWeight: FontWeight.w700),
            ),
      children: [
        if (widget.items.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in widget.items)
                InputChip(
                  label: Text(item),
                  onDeleted: () {
                    widget.items.remove(item);
                    widget.onChanged();
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: OnbTextField(
                controller: _input,
                label: widget.addLabel,
                hint: widget.hint,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IconButton.filled(
                tooltip: widget.addLabel,
                onPressed:
                    _input.text.trim().isEmpty ? null : () => _add(_input.text),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        if (remaining.isNotEmpty) ...[
          Text(
            tr(context, 'Suggestions', 'Mapendekezo'),
            style: TextStyle(color: c.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in remaining)
                ActionChip(
                  avatar: Icon(Icons.add_rounded, size: 16, color: c.primary),
                  label: Text(s),
                  onPressed: () => _add(s),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
