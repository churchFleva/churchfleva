part of 'directory_screens.dart';

/// A person's profile (?id=…), social style (docs/profile.md): who they are,
/// their roles at every level, and their place in the church. Only what the
/// viewer may see arrives from the server; the rest is counted as private.
class DirectoryPersonScreen extends StatefulWidget {
  const DirectoryPersonScreen({super.key});

  static const routeName = 'directoryPerson';
  static const routePath = '/directory/person';

  @override
  State<DirectoryPersonScreen> createState() => _DirectoryPersonScreenState();
}

enum _ProfileTab { about, leadership, church }

class _DirectoryPersonScreenState extends State<DirectoryPersonScreen> {
  DirectoryPerson? _person;
  bool _started = false;
  bool _failed = false;
  _ProfileTab _tab = _ProfileTab.about;
  String _id = 'p-grace';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    try {
      _id = GoRouterState.of(context).uri.queryParameters['id'] ?? _id;
    } catch (_) {}
    _load();
  }

  Future<void> _load() async {
    final p = await runGuarded(
        context, () => DirectoryRepository.instance.person(_id));
    if (!mounted) return;
    setState(() {
      _person = p ?? _person;
      _failed = p == null && _person == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final p = _person;
    return Scaffold(
      backgroundColor: c.bg,
      body: _failed
          ? SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                      onPressed: () => context.safePop(),
                      icon: const Icon(Icons.arrow_back_rounded)),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: InfoBanner(
                        text: tr(context, "This profile isn't available.",
                            'Wasifu huu haupatikani.')),
                  ),
                ],
              ),
            )
          : p == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: CustomScrollView(
                    slivers: [
                      _cover(context, p),
                      SliverToBoxAdapter(child: _header(context, p)),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: SegmentedButton<_ProfileTab>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                  value: _ProfileTab.about,
                                  label: Text(tr(context, 'About', 'Kuhusu'))),
                              ButtonSegment(
                                  value: _ProfileTab.leadership,
                                  label: Text(
                                      tr(context, 'Leadership', 'Uongozi'))),
                              ButtonSegment(
                                  value: _ProfileTab.church,
                                  label: Text(tr(context, 'Church', 'Kanisa'))),
                            ],
                            selected: {_tab},
                            onSelectionChanged: (s) =>
                                setState(() => _tab = s.first),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                        sliver: SliverList.list(
                          children: switch (_tab) {
                            _ProfileTab.about => _about(context, p),
                            _ProfileTab.leadership => _leadership(context, p),
                            _ProfileTab.church => _church(context, p),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  // ── Cover and header ──

  /// A slim bar that stays at the top while scrolling.
  Widget _cover(BuildContext context, DirectoryPerson p) {
    final c = OnbColors.of(context);
    return SliverAppBar(
      pinned: true,
      backgroundColor: c.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        tooltip: tr(context, 'Back', 'Rudi'),
        onPressed: () => context.safePop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: Text(p.name,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
    );
  }

  Widget _header(BuildContext context, DirectoryPerson p) {
    final c = OnbColors.of(context);
    final titled = p.roles.isNotEmpty ? p.roles : const <ProfileRole>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The band continues the bar's colour; the photo sits across its edge.
        Stack(
          children: [
            Container(
              height: 64,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    c.primary,
                    Color.lerp(c.primary, c.accent, 0.55) ?? c.accent
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 16),
              child: Container(
                // A solid backing, so the band doesn't show through the
                // initials' tinted circle.
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.bg,
                    border: Border.all(color: c.bg, width: 4)),
                child: _Avatar(name: p.name, url: p.avatarUrl, size: 92),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Text(p.name,
                      style: TextStyle(
                          color: c.text,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          height: 1.2)),
                  if (p.isMe)
                    Text(tr(context, '(you)', '(wewe)'),
                        style: TextStyle(color: c.muted, fontSize: 15)),
                ],
              ),
              if (p.username != null)
                Text('@${p.username}',
                    style: TextStyle(color: c.muted, fontSize: 14)),
              if (p.churchName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: InkWell(
                    onTap: p.churchUnitId == null
                        ? null
                        : () => _openUnit(context, p.churchUnitId!),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.church_outlined, size: 16, color: c.primary),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(p.churchName!,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: c.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                        ),
                        if (p.verifiedMember) ...[
                          const SizedBox(width: 4),
                          Tooltip(
                            message: tr(context, 'Verified member',
                                'Mshirika aliyethibitishwa'),
                            child: Icon(Icons.verified_rounded,
                                size: 16, color: c.primary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (p.bio.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(p.bio,
                      style:
                          TextStyle(color: c.text, fontSize: 15, height: 1.45)),
                ),
              if (titled.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final r in titled.take(3))
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: c.primary
                                .withValues(alpha: c.isDark ? 0.22 : 0.09),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text('${_roleTitle(context, r)} · ${r.where}',
                              style: TextStyle(
                                  color: c.primary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              _stats(context, p),
              const SizedBox(height: 14),
              _actions(context, p),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stats(BuildContext context, DirectoryPerson p) {
    final c = OnbColors.of(context);
    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.line),
            ),
            child: Column(
              children: [
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: c.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.muted, fontSize: 12)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        if (p.memberSince != null) ...[
          stat('${p.memberSince!.year}',
              tr(context, 'Member since', 'Mshirika tangu')),
          const SizedBox(width: 8),
        ],
        stat('${p.roles.length}', tr(context, 'Roles', 'Majukumu')),
        const SizedBox(width: 8),
        stat('${p.teamsCount}', tr(context, 'Teams', 'Timu')),
      ],
    );
  }

  Widget _actions(BuildContext context, DirectoryPerson p) {
    final buttons = <Widget>[
      if (p.isMe) ...[
        FilledButton.icon(
          onPressed: () async {
            await context.pushNamed(CompleteProfileRoute.routeName);
            if (mounted) _load();
          },
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: Text(tr(context, 'Edit profile', 'Badilisha wasifu')),
        ),
        OutlinedButton.icon(
          onPressed: () => context.pushNamed(PrivacyScreen.routeName),
          icon: const Icon(Icons.lock_outline_rounded, size: 18),
          label: Text(
              tr(context, 'Who sees my details', 'Nani anaona taarifa zangu')),
        ),
      ] else ...[
        if (p.phone != null)
          FilledButton.icon(
            onPressed: () =>
                _launch(context, Uri(scheme: 'tel', path: p.phone)),
            icon: const Icon(Icons.call_outlined, size: 18),
            label: Text(tr(context, 'Call', 'Piga')),
          ),
        if (p.whatsapp != null)
          FilledButton.tonalIcon(
            onPressed: () => _launch(
                context,
                Uri.parse(
                    'https://wa.me/${p.whatsapp!.replaceAll(RegExp(r'\D'), '')}')),
            icon: const Icon(Icons.chat_outlined, size: 18),
            label: const Text('WhatsApp'),
          ),
        if (p.email != null)
          OutlinedButton.icon(
            onPressed: () =>
                _launch(context, Uri(scheme: 'mailto', path: p.email)),
            icon: const Icon(Icons.mail_outline_rounded, size: 18),
            label: Text(tr(context, 'Email', 'Barua pepe')),
          ),
      ],
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 8, children: buttons);
  }

  // ── Tabs ──

  List<Widget> _about(BuildContext context, DirectoryPerson p) {
    final c = OnbColors.of(context);
    final rows = <Widget>[
      if (p.birthday != null)
        _InfoTile(Icons.cake_outlined,
            tr(context, 'Birthday', 'Siku ya kuzaliwa'), p.birthday!),
      if (p.maritalStatus != null)
        _InfoTile(
          Icons.favorite_border_rounded,
          tr(context, 'Marital status', 'Hali ya ndoa'),
          [
            tr(context, p.maritalStatus!.$2, p.maritalStatus!.$3),
            if (p.anniversary != null)
              tr(context, 'anniversary ${p.anniversary}',
                  'kumbukumbu ${p.anniversary}'),
          ].join(' · '),
        )
      else if (p.anniversary != null)
        _InfoTile(
            Icons.favorite_border_rounded,
            tr(context, 'Wedding anniversary', 'Kumbukumbu ya ndoa'),
            p.anniversary!),
      if (p.area != null)
        _InfoTile(
            Icons.place_outlined, tr(context, 'Lives in', 'Anaishi'), p.area!),
      for (final (occupation, employer, status, current) in p.work)
        _InfoTile(
          Icons.work_outline_rounded,
          current
              ? tr(context, 'Works', 'Anafanya kazi')
              : tr(context, 'Worked', 'Alifanya kazi'),
          [
            if (occupation.isNotEmpty) occupation,
            if (employer.isNotEmpty)
              tr(context, 'at $employer', 'katika $employer'),
            if (occupation.isEmpty && employer.isEmpty) status,
          ].join(' '),
        ),
      for (final (level, institution, field, year, current) in p.education)
        _InfoTile(
          Icons.school_outlined,
          current
              ? tr(context, 'Studying', 'Anasoma')
              : tr(context, 'Studied', 'Alisoma'),
          [
            [if (level.isNotEmpty) level, if (field.isNotEmpty) field]
                .join(', '),
            if (institution.isNotEmpty) institution,
            if (year != null && !current) '$year',
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
    ];
    return [
      if (rows.isEmpty &&
          p.gifts.isEmpty &&
          p.skills.isEmpty &&
          p.hobbies.isEmpty &&
          p.socials.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
              tr(context, 'Nothing shared yet.',
                  'Bado hakuna kilichoshirikishwa.'),
              style: TextStyle(color: c.muted)),
        ),
      ...rows,
      if (p.gifts.isNotEmpty)
        _ChipSection(
            tr(context, 'Spiritual gifts', 'Karama za kiroho'), p.gifts),
      if (p.skills.isNotEmpty)
        _ChipSection(
            tr(context, 'Skills and talents', 'Ujuzi na vipaji'), p.skills),
      if (p.hobbies.isNotEmpty)
        _ChipSection(tr(context, 'Hobbies', 'Mambo anayopenda'), p.hobbies),
      if (p.socials.isNotEmpty) ...[
        _Section(tr(context, 'Social media', 'Mitandao ya kijamii')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in p.socials.entries)
              ActionChip(
                avatar: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(_socialName(e.key)),
                onPressed: () => _launch(context, _socialUrl(e.key, e.value)),
              ),
          ],
        ),
      ],
      if (p.phone != null || p.email != null) ...[
        _Section(tr(context, 'Contact', 'Mawasiliano')),
        if (p.phone != null)
          _InfoTile(
              Icons.phone_outlined, tr(context, 'Phone', 'Simu'), p.phone!),
        if (p.email != null)
          _InfoTile(Icons.alternate_email_rounded,
              tr(context, 'Email', 'Barua pepe'), p.email!),
      ],
      if (p.hidden > 0)
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: c.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  p.hidden == 1
                      ? tr(context, '1 detail is private.',
                          'Taarifa 1 ni ya faragha.')
                      : tr(context, '${p.hidden} details are private.',
                          'Taarifa ${p.hidden} ni za faragha.'),
                  style: TextStyle(color: c.muted, fontSize: 13.5),
                ),
              ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _leadership(BuildContext context, DirectoryPerson p) {
    final c = OnbColors.of(context);
    // Group by level, broadest first, teams last.
    final groups = <String, List<ProfileRole>>{};
    for (final r in p.roles) {
      (groups[r.isTeam ? tr(context, 'Teams', 'Timu') : r.level] ??= []).add(r);
    }
    return [
      if (p.roles.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
              tr(context, 'No leadership role now.',
                  'Hana jukumu la uongozi sasa.'),
              style: TextStyle(color: c.muted)),
        ),
      for (final e in groups.entries) ...[
        _Section(e.key),
        for (final r in e.value)
          _NavRow(
            icon: r.isTeam
                ? Icons.diversity_3_outlined
                : switch (r.levelType) {
                    'headquarters' => Icons.public_rounded,
                    'regional' => Icons.account_tree_outlined,
                    _ => Icons.church_outlined,
                  },
            title: _roleTitle(context, r),
            subtitle: r.where,
            onTap: r.isTeam
                ? () => context.pushNamed(TeamDetailScreen.routeName,
                    queryParameters: {'kind': r.teamKind!, 'id': r.teamId!})
                : (r.unitId == null
                    ? null
                    : () => _openUnit(context, r.unitId!)),
          ),
      ],
      if (p.pastRoles.isNotEmpty) ...[
        _Section(tr(context, 'Past roles', 'Majukumu ya awali')),
        for (final (title, where, since, until) in p.pastRoles)
          _InfoTile(
            Icons.history_rounded,
            [
              if (since != null || until != null)
                '${since?.year ?? '…'}–${until?.year ?? '…'}',
            ].join(),
            '$title · $where',
          ),
      ],
    ];
  }

  List<Widget> _church(BuildContext context, DirectoryPerson p) {
    final c = OnbColors.of(context);
    return [
      if (p.churchName != null)
        _NavRow(
          icon: Icons.church_outlined,
          title: p.churchName!,
          subtitle: [
            if (p.verifiedMember)
              tr(context, 'Verified member', 'Mshirika aliyethibitishwa'),
            if (p.memberSince != null)
              tr(context, 'since ${p.memberSince!.year}',
                  'tangu ${p.memberSince!.year}'),
          ].join(' · '),
          onTap: p.churchUnitId == null
              ? null
              : () => _openUnit(context, p.churchUnitId!),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
              tr(context, 'Not a member of a church yet.',
                  'Bado si mshirika wa kanisa.'),
              style: TextStyle(color: c.muted)),
        ),
      if (p.leads.isNotEmpty)
        _ChipSection(tr(context, 'Leads', 'Anaongoza'), p.leads),
      if (p.belongsTo.isNotEmpty)
        _ChipSection(tr(context, 'Teams', 'Timu'), p.belongsTo),
      if (p.family != null && p.family!.isNotEmpty) ...[
        _Section(tr(context, 'Family', 'Familia')),
        for (final (id, name, rel) in p.family!)
          _NavRow(
            leading: _Avatar(name: name),
            title: name,
            subtitle: _relationship(context, rel),
            onTap: id == null ? null : () => _openPerson(context, id),
          ),
      ],
    ];
  }

  String _roleTitle(BuildContext context, ProfileRole r) => r.isTeam
      ? switch (r.title.toLowerCase()) {
          'leader' => tr(context, 'Leader', 'Kiongozi'),
          'vice' => tr(context, 'Vice', 'Makamu'),
          'secretary' => tr(context, 'Secretary', 'Katibu'),
          'treasurer' => tr(context, 'Treasurer', 'Mweka hazina'),
          _ => r.title,
        }
      : tr(context, r.title, r.titleSw ?? r.title);
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: c.isDark ? 0.2 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label.isNotEmpty)
                  Text(label, style: TextStyle(color: c.muted, fontSize: 12.5)),
                Text(value,
                    style: TextStyle(color: c.text, fontSize: 15, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipSection extends StatelessWidget {
  const _ChipSection(this.title, this.items);

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Section(title),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final x in items)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: c.line),
                ),
                child: Text(x, style: TextStyle(color: c.text, fontSize: 13.5)),
              ),
          ],
        ),
      ],
    );
  }
}
