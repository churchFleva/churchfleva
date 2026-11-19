import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '/app/router.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../widgets/onboarding_ui.dart';

/// Step 1 for a new member: official names and gender (required); date of
/// birth and photo (optional). See docs/onboarding.md, Scenario 2.
class BasicProfileScreen extends StatefulWidget {
  const BasicProfileScreen({super.key});

  @override
  State<BasicProfileScreen> createState() => _BasicProfileScreenState();
}

class _BasicProfileScreenState extends State<BasicProfileScreen> {
  final _session = OnboardingSession.instance;
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _surname = TextEditingController();

  Gender? _gender;
  DateTime? _dob;
  PrivacyLevel _dobPrivacy = PrivacyLevel.private;
  bool _skipDob = false;
  AgeGroup? _ageGroup;
  List<int>? _photo;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = _session.profile;
    if (p != null) {
      _first.text = p.firstName;
      _middle.text = p.middleName;
      _surname.text = p.surname;
      _gender = p.gender;
      _dob = p.dateOfBirth;
      _dobPrivacy = p.dateOfBirthPrivacy;
      _ageGroup = p.ageGroup;
      _skipDob = p.dateOfBirth == null && p.ageGroup != null;
      _photo = p.photoBytes;
    } else if (_session.signupNames case final names?) {
      _first.text = names.$1;
      _middle.text = names.$2;
      _surname.text = names.$3;
    }
  }

  @override
  void dispose() {
    _first.dispose();
    _middle.dispose();
    _surname.dispose();
    super.dispose();
  }

  bool get _valid =>
      _first.text.trim().isNotEmpty &&
      _surname.text.trim().isNotEmpty &&
      _gender != null &&
      (_dob != null || _ageGroup != null);

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _photo = bytes);
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 110),
      lastDate: now,
      helpText: tr(context, 'Date of birth', 'Tarehe ya kuzaliwa'),
    );
    if (picked != null) {
      setState(() {
        _dob = picked;
        _skipDob = false;
        _ageGroup = null;
      });
    }
  }

  Future<void> _continue() async {
    final profile = BasicProfile(
      firstName: _first.text.trim(),
      middleName: _middle.text.trim(),
      surname: _surname.text.trim(),
      gender: _gender!,
      dateOfBirth: _dob,
      dateOfBirthPrivacy: _dobPrivacy,
      ageGroup: _dob == null ? _ageGroup : null,
      photoBytes: _photo,
    );
    _session.setProfile(profile);
    setState(() => _busy = true);
    final repo = OnboardingRepository.instance;
    final candidates = await repo.findRecordCandidates(profile);
    if (!mounted) return;
    if (candidates.isNotEmpty) {
      setState(() => _busy = false);
      context.pushNamed(OnbRoutes.isThisYou);
      return;
    }
    await repo.createMyProfile(profile);
    if (!mounted) return;
    setState(() => _busy = false);
    context.pushNamed(
      _session.intent == OnboardingIntent.registerChurch
          ? OnbRoutes.createChurch
          : OnbRoutes.findChurch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      step: 1,
      steps: 3,
      onBack: () => context.safePop(),
      title: tr(context, 'Tell us about you', 'Tuambie kuhusu wewe'),
      subtitle: tr(
        context,
        'Use your official names, as your church knows them.',
        'Tumia majina yako rasmi, kama kanisa lako linavyoyajua.',
      ),
      bottom: PrimaryButton(
        label: tr(context, 'Continue', 'Endelea'),
        icon: Icons.arrow_forward_rounded,
        loading: _busy,
        onPressed: _valid ? _continue : null,
      ),
      children: [
        Center(child: _PhotoPicker(bytes: _photo, onTap: _pickPhoto)),
        const SizedBox(height: 6),
        Center(
          child: Text(
            tr(context, 'Photo (optional)', 'Picha (si lazima)'),
            style: TextStyle(color: c.muted, fontSize: 13),
          ),
        ),
        const SizedBox(height: 18),
        FieldCard(
          icon: Icons.badge_outlined,
          title: tr(context, 'Official names', 'Majina rasmi'),
          subtitle: tr(
            context,
            'As on your ID or church records',
            'Kama kwenye kitambulisho au kumbukumbu za kanisa',
          ),
          children: [
            OnbTextField(
              controller: _first,
              label: tr(context, 'First name', 'Jina la kwanza'),
              required: true,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
            ),
            OnbTextField(
              controller: _middle,
              label: tr(context, 'Middle name', 'Jina la kati'),
              textCapitalization: TextCapitalization.words,
            ),
            OnbTextField(
              controller: _surname,
              label: tr(context, 'Surname', 'Jina la ukoo'),
              required: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        FieldCard(
          icon: Icons.wc_rounded,
          title: '${tr(context, 'Gender', 'Jinsia')} *',
          children: [
            ChoiceChips<Gender>(
              options: Gender.values,
              selected: _gender,
              labelOf: (g) => genderLabel(context, g),
              onSelected: (g) => setState(() => _gender = g),
            ),
          ],
        ),
        FieldCard(
          icon: Icons.cake_outlined,
          title: tr(context, 'Date of birth', 'Tarehe ya kuzaliwa'),
          subtitle: tr(context, 'Optional', 'Si lazima'),
          trailing: _skipDob
              ? null
              : PrivacySelector(
                  value: _dobPrivacy,
                  onChanged: (v) => setState(() => _dobPrivacy = v),
                ),
          children: [
            if (!_skipDob) ...[
              _DateButton(
                label: _dob == null
                    ? tr(context, 'Choose date', 'Chagua tarehe')
                    : formatDate(context, _dob!),
                hasValue: _dob != null,
                onTap: _pickDob,
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() {
                    _skipDob = true;
                    _dob = null;
                  }),
                  child: Text(
                    tr(
                      context,
                      "I'd rather not say, choose an age group",
                      'Sipendi kusema, nichague kundi la umri',
                    ),
                  ),
                ),
              ),
            ] else ...[
              Text(
                '${tr(context, 'Age group', 'Kundi la umri')} *',
                style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ChoiceChips<AgeGroup>(
                options: AgeGroup.values,
                selected: _ageGroup,
                labelOf: (g) => ageGroupLabel(context, g),
                onSelected: (g) => setState(() => _ageGroup = g),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() {
                    _skipDob = false;
                    _ageGroup = null;
                  }),
                  child: Text(
                    tr(context, 'Enter date of birth instead',
                        'Weka tarehe ya kuzaliwa badala yake'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.bytes, required this.onTap});

  final List<int>? bytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Semantics(
      button: true,
      label: tr(context, 'Add photo', 'Ongeza picha'),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Stack(
          children: [
            CircleAvatar(
              radius: 46,
              backgroundColor: c.surfaceAlt,
              backgroundImage: bytes == null
                  ? null
                  : MemoryImage(Uint8List.fromList(bytes!)),
              child: bytes == null
                  ? Icon(Icons.person_rounded, size: 46, color: c.muted)
                  : null,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bg, width: 3),
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.hasValue,
    required this.onTap,
  });

  final String label;
  final bool hasValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.line, width: 1.2),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 18, color: c.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: hasValue ? c.text : c.muted,
                  fontSize: 15.5,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Icon(Icons.expand_more_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}
