import 'package:flutter/material.dart';

import '/app/router.dart';
import '/directory/directory_screens.dart';
import '/onboarding/l10n.dart';
import '/onboarding/onboarding_flow.dart';
import '/onboarding/widgets/onboarding_ui.dart';
import 'leadership_repository.dart';

/// Who led a church, level or team, and when (docs/leadership.md,
/// "History"). ?unit=… for a church or level; ?kind=…&team=… for a team.
/// Open to anyone signed in; notes are for those who manage it.
class LeadershipHistoryScreen extends StatefulWidget {
  const LeadershipHistoryScreen({super.key});

  static const routeName = 'leadershipHistory';
  static const routePath = '/leadership/history';

  @override
  State<LeadershipHistoryScreen> createState() =>
      _LeadershipHistoryScreenState();
}

class _LeadershipHistoryScreenState extends State<LeadershipHistoryScreen> {
  LeadershipHistory? _h;
  bool _started = false;
  bool _failed = false;
  bool _team = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    Map<String, String> q = const {};
    try {
      q = GoRouterState.of(context).uri.queryParameters;
    } catch (_) {}
    _team = q['team'] != null;
    _load(q);
  }

  Future<void> _load(Map<String, String> q) async {
    final h = await runGuarded(
        context,
        () => LeadershipRepository.instance.history(
            unitId: q['team'] == null ? (q['unit'] ?? 'u-boko') : null,
            teamKind: q['kind'],
            teamId: q['team']));
    if (!mounted) return;
    setState(() {
      _h = h;
      _failed = h == null;
    });
  }

  String _title(BuildContext context, (String, String, List<HistoryTerm>) g) =>
      _team
          ? switch (g.$1) {
              'leader' => tr(context, 'Leader', 'Kiongozi'),
              'vice' => tr(context, 'Vice', 'Makamu'),
              'secretary' => tr(context, 'Secretary', 'Katibu'),
              _ => tr(context, 'Treasurer', 'Mweka hazina'),
            }
          : tr(context, g.$1, g.$2);

  static String _date(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final h = _h;
    final c = OnbColors.of(context);
    return OnboardingScaffold(
      onBack: () => context.safePop(),
      title: tr(context, 'Leadership history', 'Historia ya uongozi'),
      subtitle: h?.name,
      children: [
        if (_failed)
          InfoBanner(
              text: tr(context, "The history couldn't load.",
                  'Historia haikuweza kupakia.'))
        else if (h == null)
          const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()))
        else if (h.groups.isEmpty)
          InfoBanner(
              text: tr(context, 'No leaders recorded yet.',
                  'Bado hakuna viongozi walioandikwa.'))
        else
          for (final g in h.groups) ...[
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 6),
              child: Text(_title(context, g),
                  style: TextStyle(
                      color: c.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
            ),
            for (final (i, term) in g.$3.indexed)
              _TermRow(
                term: term,
                last: i == g.$3.length - 1,
                dates: [
                  if (term.since != null)
                    _date(term.since!)
                  else
                    tr(context, 'Earlier', 'Awali'),
                  term.current
                      ? tr(context, 'now', 'sasa')
                      : (term.until == null ? '…' : _date(term.until!)),
                ].join(' – '),
              ),
          ],
      ],
    );
  }
}

/// One term on a timeline: a dot (filled for current holders) and a line
/// down to the previous holder.
class _TermRow extends StatelessWidget {
  const _TermRow({required this.term, required this.dates, required this.last});

  final HistoryTerm term;
  final String dates;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: term.personId == null
          ? null
          : () => context.pushNamed(DirectoryPersonScreen.routeName,
              queryParameters: {'id': term.personId!}),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 22,
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: term.current ? c.primary : c.surface,
                      border: Border.all(
                          color: term.current ? c.primary : c.muted, width: 2),
                    ),
                  ),
                  if (!last)
                    Expanded(child: Container(width: 2, color: c.line)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(term.name,
                        style: TextStyle(
                            color: c.text,
                            fontSize: 15,
                            fontWeight: term.current
                                ? FontWeight.w700
                                : FontWeight.w500)),
                    Text(dates, style: TextStyle(color: c.muted, fontSize: 13)),
                    if (term.note.isNotEmpty)
                      Text(term.note,
                          style: TextStyle(
                              color: c.muted,
                              fontSize: 13,
                              fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
