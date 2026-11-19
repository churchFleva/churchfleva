import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '/app/router.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_flow.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../widgets/onboarding_ui.dart';

/// Step 1 for a new member, one subject per screen: official names, then
/// gender and birthday (or age group), then an optional photo.
/// See docs/onboarding.md, Scenario 2.
class BasicProfileScreen extends StatefulWidget {
  const BasicProfileScreen({super.key});

  @override
  State<BasicProfileScreen> createState() => _BasicProfileScreenState();
}

class _BasicProfileScreenState extends State<BasicProfileScreen> {
  static const _pageCount = 3;

  final _session = OnboardingSession.instance;
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _surname = TextEditingController();

  int _page = 0;
  bool _forward = true;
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

  bool get _namesValid =>
      _first.text.trim().isNotEmpty && _surname.text.trim().isNotEmpty;

  bool get _aboutValid =>
      _gender != null && (_dob != null || _ageGroup != null);

  bool get _canContinue => switch (_page) {
        0 => _namesValid,
        1 => _aboutValid,
        _ => true,
      };

  void _goTo(int page) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = page > _page;
      _page = page;
    });
  }

  void _back() {
    if (_busy) return;
    if (_page > 0) {
      _goTo(_page - 1);
    } else {
      context.safePop();
    }
  }

  void _next() {
    // A quick double tap runs this twice before the next screen is built;
    // check the screen the user is on now, so a required one isn't skipped.
    if (!_canContinue || _busy) return;
    _page < _pageCount - 1 ? _goTo(_page + 1) : _continue();
  }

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
    final candidates =
        await runGuarded(context, () => repo.findRecordCandidates(profile));
    if (!mounted) return;
    if (candidates == null) {
      setState(() => _busy = false);
      return;
    }
    if (candidates.isNotEmpty) {
      setState(() => _busy = false);
      context.pushNamed(OnbRoutes.isThisYou);
      return;
    }
    final saved = await runGuarded(
        context, () => repo.createMyProfile(profile).then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved != true) return;
    context.pushNamed(
      _session.intent == OnboardingIntent.registerChurch
          ? OnbRoutes.createChurch
          : OnbRoutes.findChurch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = switch (_page) {
      0 => (
          tr(context, "What's your name?", 'Jina lako ni nani?'),
          tr(
            context,
            'Use your official names, as on your ID or church records.',
            'Tumia majina yako rasmi, kama kwenye kitambulisho au kumbukumbu '
                'za kanisa.',
          ),
        ),
      1 => (
          tr(context, 'A little about you', 'Kidogo kukuhusu'),
          tr(
            context,
            'Your date of birth is optional, and you choose who sees it.',
            'Tarehe ya kuzaliwa si lazima, na unachagua nani anaiona.',
          ),
        ),
      _ => (
          tr(context, 'Add a photo', 'Ongeza picha'),
          tr(
            context,
            'Helps your church family recognise you. You can add it later.',
            'Husaidia familia ya kanisa kukutambua. Unaweza kuiongeza baadaye.',
          ),
        ),
    };
    final lastPage = _page == _pageCount - 1;
    final noPhoto = _photo == null;

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: OnboardingScaffold(
        step: 1,
        steps: 3,
        subStep: _page + 1,
        subSteps: _pageCount,
        onBack: _back,
        title: title,
        subtitle: subtitle,
        // Optional photo: a quiet skip on the left, the main button on the
        // right where the thumb rests.
        bottom: Row(
          children: [
            if (lastPage && noPhoto) ...[
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: TextButton(
                    onPressed: _busy ? null : _continue,
                    style: TextButton.styleFrom(
                      foregroundColor: OnbColors.of(context).muted,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(tr(context, 'Skip for now', 'Ruka kwa sasa')),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: lastPage && noPhoto
                    ? tr(context, 'Choose a photo', 'Chagua picha')
                    : tr(context, 'Continue', 'Endelea'),
                loading: _busy,
                onPressed: !_canContinue
                    ? null
                    : lastPage && noPhoto
                        ? _pickPhoto
                        : _next,
              ),
            ),
          ],
        ),
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: Offset(_forward ? 0.04 : -0.04, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, if (current != null) current],
            ),
            child: SizedBox(
              key: ValueKey(_page),
              width: double.infinity,
              child: switch (_page) {
                0 => _namesPage(),
                1 => _aboutPage(),
                _ => _photoPage(),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _namesPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnbTextField(
          controller: _first,
          label: tr(context, 'First name', 'Jina la kwanza'),
          required: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 4),
        OnbTextField(
          controller: _middle,
          label: tr(context, 'Middle name', 'Jina la kati'),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 4),
        OnbTextField(
          controller: _surname,
          label: tr(context, 'Surname', 'Jina la ukoo'),
          required: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _aboutPage() {
    final c = OnbColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading('${tr(context, 'Gender', 'Jinsia')} *'),
        const SizedBox(height: 12),
        ChoiceChips<Gender>(
          options: Gender.values,
          selected: _gender,
          labelOf: (g) => genderLabel(context, g),
          onSelected: (g) => setState(() => _gender = g),
        ),
        const SizedBox(height: 36),
        if (!_skipDob) ...[
          _Heading(tr(context, 'Date of birth', 'Tarehe ya kuzaliwa')),
          const SizedBox(height: 12),
          _DateButton(
            label: _dob == null
                ? tr(context, 'Choose date', 'Chagua tarehe')
                : formatDate(context, _dob!),
            hasValue: _dob != null,
            onTap: _pickDob,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.visibility_outlined, size: 17, color: c.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(context, 'Who can see it', 'Nani anaweza kuiona'),
                  style: TextStyle(color: c.muted, fontSize: 14),
                ),
              ),
              PrivacySelector(
                value: _dobPrivacy,
                onChanged: (v) => setState(() => _dobPrivacy = v),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _LinkButton(
            label: tr(
              context,
              "I'd rather choose an age group",
              'Ningependa kuchagua kundi la umri',
            ),
            onTap: () => setState(() {
              _skipDob = true;
              _dob = null;
            }),
          ),
        ] else ...[
          _Heading('${tr(context, 'Age group', 'Kundi la umri')} *'),
          const SizedBox(height: 12),
          ChoiceChips<AgeGroup>(
            options: AgeGroup.values,
            selected: _ageGroup,
            labelOf: (g) => ageGroupLabel(context, g),
            onSelected: (g) => setState(() => _ageGroup = g),
          ),
          const SizedBox(height: 10),
          _LinkButton(
            label: tr(context, 'Enter my date of birth instead',
                'Weka tarehe yangu ya kuzaliwa badala yake'),
            onTap: () => setState(() {
              _skipDob = false;
              _ageGroup = null;
            }),
          ),
        ],
      ],
    );
  }

  Widget _photoPage() {
    return Column(
      children: [
        const SizedBox(height: 12),
        _PhotoPicker(bytes: _photo, onTap: _pickPhoto),
        const SizedBox(height: 18),
        Text(
          [_first.text.trim(), _middle.text.trim(), _surname.text.trim()]
              .where((s) => s.isNotEmpty)
              .join(' '),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: OnbColors.of(context).text,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (_photo != null) ...[
          const SizedBox(height: 8),
          _LinkButton(
            label: tr(context, 'Change photo', 'Badilisha picha'),
            onTap: _pickPhoto,
          ),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: OnbColors.of(context).text,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: OnbColors.of(context).primary,
        padding: EdgeInsets.zero,
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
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
              radius: 72,
              backgroundColor: c.primary.withValues(alpha: 0.08),
              backgroundImage: bytes == null
                  ? null
                  : MemoryImage(Uint8List.fromList(bytes!)),
              child: bytes == null
                  ? Icon(Icons.person_outline_rounded,
                      size: 64, color: c.primary.withValues(alpha: 0.55))
                  : null,
            ),
            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.text,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bg, width: 3),
                ),
                child: Icon(Icons.photo_camera_rounded, size: 18, color: c.bg),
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
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 19, color: c.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: hasValue ? c.text : c.muted,
                    fontSize: 16,
                    fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              Icon(Icons.expand_more_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
