import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '/app/router.dart';
import '../l10n.dart';
import '../models.dart';
import '../onboarding_flow.dart';
import '../onboarding_repository.dart';
import '../onboarding_routes.dart';
import '../onboarding_session.dart';
import '../widgets/date_wheel_picker.dart';
import '../widgets/onboarding_ui.dart';

/// "Is this you?": records with no login whose names match what the person
/// typed. Picking one and passing the check creates a partial link.
/// See docs/onboarding.md, Scenario 5.
class RecordCheckScreen extends StatefulWidget {
  const RecordCheckScreen({super.key});

  @override
  State<RecordCheckScreen> createState() => _RecordCheckScreenState();
}

class _RecordCheckScreenState extends State<RecordCheckScreen> {
  final _session = OnboardingSession.instance;
  final _repo = OnboardingRepository.instance;
  List<RecordCandidate>? _candidates;

  /// null = nothing chosen yet; '' = "None of these".
  String? _choice;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = _session.profile;
    final list = profile == null
        ? <RecordCandidate>[]
        : await runGuarded(context, () => _repo.findRecordCandidates(profile));
    if (mounted) setState(() => _candidates = list ?? const []);
  }

  Future<void> _continue() async {
    if (_choice == '') {
      setState(() => _busy = true);
      final saved = await runGuarded(context,
          () => _repo.createMyProfile(_session.profile!).then((_) => true));
      if (!mounted) return;
      setState(() => _busy = false);
      if (saved != true) return;
      context.pushNamed(
        _session.intent == OnboardingIntent.registerChurch
            ? OnbRoutes.createChurch
            : OnbRoutes.findChurch,
      );
      return;
    }
    final candidate = _candidates!.firstWhere((c) => c.recordId == _choice);
    final linked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OnbColors.of(context).surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ClaimSheet(candidate: candidate),
    );
    if (linked == true && mounted) {
      _session.setClaim(candidate);
      context.goNamed(OnbRoutes.linkStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final list = _candidates;
    return OnboardingScaffold(
      step: 1,
      steps: 3,
      onBack: () => context.safePop(),
      icon: Icons.manage_search_rounded,
      title: tr(context, 'Is this you?', 'Je, huyu ni wewe?'),
      subtitle: tr(
        context,
        'A church already has a record with your name. If it is you, we will '
            'connect it to your account so your history stays with you.',
        'Kanisa tayari lina kumbukumbu yenye jina lako. Ikiwa ni wewe, '
            'tutaiunganisha na akaunti yako ili historia yako ibaki nawe.',
      ),
      bottom: PrimaryButton(
        label: _choice == ''
            ? tr(context, 'Continue as a new member',
                'Endelea kama mshirika mpya')
            : tr(context, 'This is me', 'Huyu ni mimi'),
        loading: _busy,
        onPressed: _choice == null ? null : _continue,
      ),
      children: [
        if (list == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          for (final candidate in list)
            _CandidateTile(
              candidate: candidate,
              selected: _choice == candidate.recordId,
              onTap: () => setState(() => _choice = candidate.recordId),
            ),
          _NoneTile(
            selected: _choice == '',
            onTap: () => setState(() => _choice = ''),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: c.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(
                    context,
                    'Only part of the name is shown. Nothing else on the record '
                        'is shared until your church confirms it is you.',
                    'Sehemu tu ya jina inaonyeshwa. Hakuna kingine kinachoonyeshwa '
                        'hadi kanisa lako lithibitishe kuwa ni wewe.',
                  ),
                  style: TextStyle(color: c.muted, fontSize: 12.5, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.candidate,
    required this.selected,
    required this.onTap,
  });

  final RecordCandidate candidate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final addedBy = candidate.isChildRecord
        ? tr(context, 'Added by a parent', 'Imeongezwa na mzazi')
        : tr(context, 'Registered by the church', 'Imesajiliwa na kanisa');
    return _SelectableCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: c.primary.withValues(alpha: 0.12),
            child: Text(
              candidate.maskedName.characters.first,
              style: TextStyle(
                color: c.primary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  candidate.maskedName,
                  style: TextStyle(
                    color: c.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  candidate.churchName,
                  style: TextStyle(color: c.text, fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  addedBy,
                  style: TextStyle(color: c.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          _Radio(selected: selected),
        ],
      ),
    );
  }
}

class _NoneTile extends StatelessWidget {
  const _NoneTile({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return _SelectableCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: c.surfaceAlt,
            child: Icon(Icons.person_add_alt_1_rounded, color: c.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'None of these is me',
                      'Hakuna kati ya hawa ni mimi'),
                  style: TextStyle(
                    color: c.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  tr(context, 'Continue as a new member',
                      'Endelea kama mshirika mpya'),
                  style: TextStyle(color: c.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          _Radio(selected: selected),
        ],
      ),
    );
  }
}

class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? c.primary.withValues(alpha: 0.08) : c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? c.primary : c.line,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Icon(
      selected
          ? Icons.radio_button_checked_rounded
          : Icons.radio_button_off_rounded,
      color: selected ? c.primary : c.muted,
    );
  }
}

/// Asks the one check the record supports, then creates the partial link.
class _ClaimSheet extends StatefulWidget {
  const _ClaimSheet({required this.candidate});

  final RecordCandidate candidate;

  @override
  State<_ClaimSheet> createState() => _ClaimSheetState();
}

class _ClaimSheetState extends State<_ClaimSheet> {
  final _last4 = TextEditingController();
  DateTime? _dob;
  String? _error;
  bool _busy = false;
  bool _locked = false;

  @override
  void dispose() {
    _last4.dispose();
    super.dispose();
  }

  bool get _ready => switch (widget.candidate.check) {
        ClaimCheck.dateOfBirth => _dob != null,
        ClaimCheck.phoneLast4 => _last4.text.trim().length == 4,
        ClaimCheck.none => true,
      };

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDateWheelPicker(
      context,
      title: tr(context, 'Your date of birth', 'Tarehe yako ya kuzaliwa'),
      initial: _dob,
      first: DateTime(now.year - 110),
      last: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final profile = OnboardingSession.instance.profile;
    final outcome = profile == null
        ? null
        : await runGuarded(
            context,
            () => OnboardingRepository.instance.claimRecord(
              widget.candidate,
              profile: profile,
              dateOfBirth: _dob,
              phoneLast4: _last4.text,
            ),
          );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case null:
        return;
      case ClaimOutcome.partialLink:
        Navigator.of(context).pop(true);
      case ClaimOutcome.wrongAnswer:
        setState(() => _error = tr(
              context,
              "That doesn't match the record. Please check and try again.",
              'Haifanani na kumbukumbu. Tafadhali hakiki na ujaribu tena.',
            ));
      case ClaimOutcome.tooManyAttempts:
        setState(() {
          _locked = true;
          _error = tr(
            context,
            'Too many attempts. Please ask your church admin to link your record.',
            'Umejaribu mara nyingi mno. Tafadhali muombe msimamizi wa kanisa '
                'akuunganishe na kumbukumbu yako.',
          );
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final check = widget.candidate.check;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Confirm it is you', 'Thibitisha kuwa ni wewe'),
            style: TextStyle(
              color: c.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            switch (check) {
              ClaimCheck.dateOfBirth => tr(
                  context,
                  'Enter the date of birth on the record at ${widget.candidate.churchName}.',
                  'Weka tarehe ya kuzaliwa iliyo kwenye kumbukumbu ya ${widget.candidate.churchName}.',
                ),
              ClaimCheck.phoneLast4 => tr(
                  context,
                  'Enter the last 4 digits of the phone number the church has for you.',
                  'Weka tarakimu 4 za mwisho za namba ya simu ambayo kanisa linayo.',
                ),
              ClaimCheck.none => tr(
                  context,
                  'This record has no date of birth or phone. Your church will '
                      'check carefully that it is you before connecting it.',
                  'Kumbukumbu hii haina tarehe ya kuzaliwa wala simu. Kanisa lako '
                      'litahakiki kwa makini kuwa ni wewe kabla ya kuiunganisha.',
                ),
            },
            style: TextStyle(color: c.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          if (check == ClaimCheck.dateOfBirth)
            OutlinedButton.icon(
              onPressed: _locked ? null : _pickDob,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(
                _dob == null
                    ? tr(context, 'Choose date of birth',
                        'Chagua tarehe ya kuzaliwa')
                    : formatDate(context, _dob!),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: c.text,
                side: BorderSide(color: c.line, width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          if (check == ClaimCheck.phoneLast4)
            TextField(
              controller: _last4,
              enabled: !_locked,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.text,
                fontSize: 24,
                letterSpacing: 12,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                counterText: '',
                hintText: '••••',
                filled: true,
                fillColor: c.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          if (check == ClaimCheck.none)
            InfoBanner(
              icon: Icons.warning_amber_rounded,
              color: c.warn,
              text: tr(
                context,
                'Your church admin will see that no extra check was possible.',
                'Msimamizi wa kanisa ataona kuwa hakuna uhakiki wa ziada uliowezekana.',
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: c.danger)),
          ],
          const SizedBox(height: 18),
          PrimaryButton(
            label: tr(context, 'Send for confirmation', 'Tuma ithibitishwe'),
            loading: _busy,
            onPressed: _ready && !_locked ? _submit : null,
          ),
        ],
      ),
    );
  }
}
