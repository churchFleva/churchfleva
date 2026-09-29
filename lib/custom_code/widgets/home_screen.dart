// Automatic FlutterFlow imports
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  ChurchFleva — HomeScreen widget
//  Spec: ChurchFleva-AppFlow-v2 § Home screen + Word of Day
//
//  Sections (scroll order):
//   1. App bar     — hamburger · church name + greeting · notification bell
//   2. WOD stack   — animated stacked-card carousel (National → Province → Church)
//                    sender avatar · leadership title · verse · body · Read more
//                    tap to flip backward through levels + dot indicator
//   3. Quick links — Evangelism · Quiz · Library · Giving · Prayer
//   4. Directory card
//   5. Sermons strip  (2 tiles + See all)
//   6. Events card    (next event + inline RSVP)
//   7. News strip     (latest article + See all)
//   8. Announcements  (pinned ribbon)
//   9. Birthday card  (today only — privacy-gated)
//  10. Bottom nav     — Home · Community · Chat · Profile
// ─────────────────────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // ── Brand palette ─────────────────────────────────────────────────────────
  static const Color _navy900 = Color(0xFF051F2A);
  static const Color _navy800 = Color(0xFF062E3A);
  static const Color _navy700 = Color(0xFF094859);
  static const Color _navy600 = Color(0xFF0D5A70);
  static const Color _navy400 = Color(0xFF1A7A96);
  static const Color _navyMuted = Color(0xFF4FA3B8);
  static const Color _navyPale = Color(0xFFD6EEF4);
  static const Color _navyBg = Color(0xFFEDF7FA);

  static const Color _green700 = Color(0xFF065514);
  static const Color _green600 = Color(0xFF0A841F);
  static const Color _green400 = Color(0xFF1C9731);
  static const Color _greenMuted = Color(0xFF6DC97A);
  static const Color _greenPale = Color(0xFFD4F2D9);
  static const Color _greenBg = Color(0xFFEDFAEF);

  static const Color _amber = Color(0xFFB07D0A);
  static const Color _amberBg = Color(0xFFFDF3DC);
  static const Color _amberBorder = Color(0xFFF5D075);

  static const Color _purple = Color(0xFF5B4DB5);
  static const Color _purpleBg = Color(0xFFEFEDF9);
  static const Color _purpleBorder = Color(0xFFC8C3EE);

  static const Color _red = Color(0xFFC0392B);
  static const Color _g100 = Color(0xFFE8F0F2);
  static const Color _g300 = Color(0xFFB8CDD2);
  static const Color _g500 = Color(0xFF6B8A92);
  static const Color _g700 = Color(0xFF2E4A52);
  static const Color _g900 = Color(0xFF0D1F25);
  static const Color _cream = Color(0xFFF5FAFB);
  static const Color _white = Color(0xFFFFFFFF);

  // ── Screen data ───────────────────────────────────────────────────────────
  final String _memberName = 'Grace';
  final String _churchName = 'Kanisa la Kwanza';

  // WOD list: National (index 0) → Province (1) → Church (2, most personal)
  // Spec: displayed in reverse on Home — Church card is shown first (front),
  // user swipes backward to see higher-level cards.
  late final List<_WodItem> _wods = [
    _WodItem(
      level: 'National',
      orgName: 'KLPT Tanzania',
      senderName: 'Rev. James Mkwawa',
      senderTitle: 'National Overseer',
      senderInitials: 'JM',
      avatarColor: const Color(0xFF1A7A96),
      verse: '"The LORD is my shepherd; I shall not want."',
      reference: 'Psalm 23:1 · NIV',
      body: 'Today we are reminded that our Shepherd — the Lord God Almighty — '
          'provides everything we need. In a world of scarcity and uncertainty, '
          'His promise of provision never wavers. Rest in that truth as you start '
          'this week. Let your heart be anchored not in your own resources, '
          'but in the inexhaustible abundance of our Good Shepherd.',
      reactionPraying: 142,
      reactionHeart: 87,
      reactionThumb: 54,
      commentCount: 31,
      cardColor: _navy800,
      accentColor: _navyMuted,
      isDark: true,
    ),
    _WodItem(
      level: 'Province',
      orgName: 'Dar es Salaam Province',
      senderName: 'Bishop Grace Nyanda',
      senderTitle: 'Provincial Bishop',
      senderInitials: 'GN',
      avatarColor: const Color(0xFF5B4DB5),
      verse:
          '"Be strong and courageous. Do not be afraid; do not be discouraged."',
      reference: 'Joshua 1:9 · NIV',
      body:
          'Fear is one of the enemy\'s greatest tools against the people of God. '
          'But the Lord commands us — not once but repeatedly — to be strong and '
          'courageous. That command comes with a promise: God is with you wherever '
          'you go. Whatever challenge you are facing in your family, your workplace, '
          'or your ministry today, step forward in that courage.',
      reactionPraying: 98,
      reactionHeart: 63,
      reactionThumb: 40,
      commentCount: 18,
      cardColor: const Color(0xFF2D2260),
      accentColor: const Color(0xFFA99EE8),
      isDark: true,
    ),
    _WodItem(
      level: 'Church',
      orgName: 'Kanisa la Kwanza',
      senderName: 'Pastor Emmanuel Kato',
      senderTitle: 'Senior Pastor',
      senderInitials: 'EK',
      avatarColor: const Color(0xFF0A841F),
      verse:
          '"Trust in the LORD with all your heart and lean not on your own understanding."',
      reference: 'Proverbs 3:5 · NIV',
      body:
          'Today, let us reflect on what it truly means to trust. In our daily '
          'decisions — family, work, and church — we often lean on our own strength '
          'and wisdom. But God calls us to release control and surrender completely '
          'to His perfect plan. Trusting God is not passive; it is the most active '
          'and courageous thing you can do. As you go through today, pause before '
          'each decision and ask: "Lord, what do You want here?"',
      reactionPraying: 214,
      reactionHeart: 136,
      reactionThumb: 79,
      commentCount: 46,
      cardColor: _navyBg,
      accentColor: _navy700,
      isDark: false,
    ),
  ];

  // WOD carousel state
  // activeIndex tracks which card is on top (visible front card).
  // Spec order on Home: Church shown first (front), National at back.
  // So we start at index 2 (Church) and navigate backward toward 0.
  int _wodIndex = 2; // index into _wods, starts at Church
  bool _wodExpanded = false;
  late AnimationController _wodSlideCtrl;
  late Animation<double> _wodSlideAnim;
  late Animation<double> _wodFadeAnim;
  bool _wodAnimatingLeft =
      false; // true = swiping backward (toward higher level)

  // Bottom nav
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _wodSlideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _wodSlideAnim = CurvedAnimation(
      parent: _wodSlideCtrl,
      curve: Curves.easeInOutCubic,
    );
    _wodFadeAnim = CurvedAnimation(
      parent: _wodSlideCtrl,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _wodSlideCtrl.dispose();
    super.dispose();
  }

  // Navigate to a specific WOD index with animation
  void _goToWod(int newIndex) {
    if (newIndex == _wodIndex || _wodSlideCtrl.isAnimating) return;
    setState(() {
      _wodAnimatingLeft = newIndex < _wodIndex;
      _wodExpanded = false;
    });
    _wodSlideCtrl.forward(from: 0).then((_) {
      setState(() => _wodIndex = newIndex);
      _wodSlideCtrl.reset();
    });
  }

  // ── Typography helpers ────────────────────────────────────────────────────
  TextStyle _syne(double size, FontWeight weight, Color color) =>
      GoogleFonts.syne(fontSize: size, fontWeight: weight, color: color);

  TextStyle _dm(double size, FontWeight weight, Color color,
          {double? height, FontStyle? style}) =>
      GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        fontStyle: style,
      );

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWodCarousel(),
                    _buildQuickLinks(),
                    _buildDirectoryCard(),
                    _buildSermonsStrip(),
                    _buildEventsCard(),
                    _buildNewsStrip(),
                    _buildAnnouncements(),
                    if (_birthday != null) _buildBirthdayCard(_birthday!),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  // ── 1. App Bar ─────────────────────────────────────────────────────────────
  Widget _buildAppBar() {
    return Container(
      color: _navy800,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  const Icon(Icons.menu_rounded, color: Colors.white, size: 20),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_churchName,
                      style: _syne(12, FontWeight.w700, _greenMuted)),
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: _greenBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('✓', style: _dm(9, FontWeight.w700, _green700)),
                  ),
                ],
              ),
              Text('Good morning, $_memberName',
                  style:
                      _dm(11, FontWeight.w400, Colors.white.withOpacity(0.45))),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {},
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.notifications_outlined,
                      color: Colors.white, size: 20),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. WOD Stacked-Card Carousel ──────────────────────────────────────────
  //
  //  Visual design: 3 cards stacked (peek effect). The front card is fully
  //  visible. The card behind peeks out at top with a slight offset and scale.
  //  Swiping left (or tapping the next dot) slides the current card out to
  //  the left and brings the next one in — "going backward" through levels
  //  toward National. Spec says Church is most personal, shown at bottom of
  //  original stack, so Church = front on Home.
  //
  Widget _buildWodCarousel() {
    final totalWidth = (widget.width ?? MediaQuery.of(context).size.width) - 28;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section label row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: _greenBg,
                  border: Border.all(color: _greenPale),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('📖', style: TextStyle(fontSize: 11)),
                    const SizedBox(width: 5),
                    Text('Word of the Day',
                        style: _dm(10.5, FontWeight.w700, _green700)),
                  ],
                ),
              ),
              const Spacer(),
              // Dot indicators
              Row(
                children: List.generate(_wods.length, (i) {
                  final active = i == _wodIndex;
                  return GestureDetector(
                    onTap: () => _goToWod(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      margin: const EdgeInsets.only(left: 5),
                      width: active ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active ? _navy700 : _g300,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Stacked peek cards + animated front card
          GestureDetector(
            onHorizontalDragEnd: (details) {
              // Swipe left → go backward (toward National)
              // Swipe right → go forward (toward Church)
              if (details.primaryVelocity == null) return;
              if (details.primaryVelocity! < -200 && _wodIndex > 0) {
                _goToWod(_wodIndex - 1);
              } else if (details.primaryVelocity! > 200 &&
                  _wodIndex < _wods.length - 1) {
                _goToWod(_wodIndex + 1);
              }
            },
            child: SizedBox(
              width: totalWidth,
              height: _wodExpanded ? null : 260,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // ── Card at back (peek, -2 behind) ────────────────
                  if (_wodIndex > 1)
                    _buildPeekCard(
                      _wods[_wodIndex - 2],
                      depth: 2,
                      width: totalWidth,
                    ),
                  // ── Card at middle (peek, -1 behind) ──────────────
                  if (_wodIndex > 0)
                    _buildPeekCard(
                      _wods[_wodIndex - 1],
                      depth: 1,
                      width: totalWidth,
                    ),
                  // ── Front card (animated) ──────────────────────────
                  AnimatedBuilder(
                    animation: _wodSlideCtrl,
                    builder: (context, child) {
                      final t = _wodSlideAnim.value;
                      // Slide out: move left (negative x) and fade out
                      final dx =
                          _wodAnimatingLeft ? -totalWidth * t : totalWidth * t;
                      final opacity = (1.0 - t).clamp(0.0, 1.0);
                      return Transform.translate(
                        offset: Offset(dx, 0),
                        child: Opacity(opacity: opacity, child: child),
                      );
                    },
                    child: _buildFrontWodCard(_wods[_wodIndex], totalWidth),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Peek card (behind the front card)
  Widget _buildPeekCard(_WodItem wod,
      {required int depth, required double width}) {
    final scale = 1.0 - depth * 0.03;
    final topOffset = -depth * 10.0; // peeks above

    return Positioned(
      top: topOffset,
      left: depth * 8.0,
      right: depth * 8.0,
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topCenter,
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: wod.isDark ? wod.cardColor.withOpacity(0.9) : wod.cardColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _navy900.withOpacity(0.10),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              _buildAvatar(wod, radius: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${wod.level} · ${wod.orgName}',
                      style: _dm(
                        9,
                        FontWeight.w700,
                        wod.isDark ? Colors.white.withOpacity(0.5) : _g500,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      wod.verse,
                      style: _dm(
                        10.5,
                        FontWeight.w600,
                        wod.isDark ? Colors.white.withOpacity(0.75) : _navy700,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Full front card
  Widget _buildFrontWodCard(_WodItem wod, double width) {
    final textPrimary = wod.isDark ? Colors.white : _navy800;
    final textSecondary = wod.isDark ? Colors.white.withOpacity(0.55) : _g500;
    final textBody = wod.isDark ? Colors.white.withOpacity(0.82) : _g700;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: wod.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: wod.cardColor.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: _navy900.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top: level pill + decorative cross ─────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: wod.isDark
                        ? Colors.white.withOpacity(0.12)
                        : wod.accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: wod.isDark
                          ? Colors.white.withOpacity(0.15)
                          : wod.accentColor.withOpacity(0.25),
                    ),
                  ),
                  child: Text(
                    '${wod.level}  ·  ${wod.orgName}',
                    style: _dm(
                      9.5,
                      FontWeight.w700,
                      wod.isDark
                          ? Colors.white.withOpacity(0.65)
                          : wod.accentColor,
                    ),
                  ),
                ),
                const Spacer(),
                // Cross icon
                Icon(
                  Icons.add,
                  size: 18,
                  color: (wod.isDark ? Colors.white : wod.accentColor)
                      .withOpacity(0.2),
                ),
              ],
            ),
          ),

          // ── Sender row ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Row(
              children: [
                _buildAvatar(wod, radius: 22),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wod.senderName,
                        style: _syne(13, FontWeight.w700, textPrimary)),
                    const SizedBox(height: 2),
                    Text(wod.senderTitle,
                        style: _dm(11, FontWeight.w400, textSecondary)),
                  ],
                ),
              ],
            ),
          ),

          // ── Verse ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Text(
              wod.verse,
              style: GoogleFonts.dmSans(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: textPrimary,
                height: 1.55,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
            child: Text(
              wod.reference,
              style: _dm(11, FontWeight.w700, wod.accentColor),
            ),
          ),

          // ── Divider ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Container(
              height: 1,
              color: (wod.isDark ? Colors.white : _navy700).withOpacity(0.08),
            ),
          ),

          // ── Devotional body (collapsible) ─────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeInOutCubic,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wod.body,
                    style: _dm(13, FontWeight.w400, textBody, height: 1.65),
                    maxLines: _wodExpanded ? null : 3,
                    overflow: _wodExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => setState(() => _wodExpanded = !_wodExpanded),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _wodExpanded ? 'Read less' : 'Read more',
                          style: _dm(12, FontWeight.w700,
                              wod.isDark ? _greenMuted : _green600),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          _wodExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: wod.isDark ? _greenMuted : _green600,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Reactions + comments ──────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
            child: Row(
              children: [
                _reactionPill('🙏', wod.reactionPraying, wod.isDark),
                const SizedBox(width: 6),
                _reactionPill('❤️', wod.reactionHeart, wod.isDark),
                const SizedBox(width: 6),
                _reactionPill('👍', wod.reactionThumb, wod.isDark),
                const Spacer(),
                GestureDetector(
                  onTap: () {},
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 14,
                        color:
                            wod.isDark ? Colors.white.withOpacity(0.45) : _g500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${wod.commentCount}',
                        style: _dm(
                          11,
                          FontWeight.w600,
                          wod.isDark ? Colors.white.withOpacity(0.55) : _g500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(_WodItem wod, {required double radius}) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: wod.avatarColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: wod.avatarColor.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          wod.senderInitials,
          style: TextStyle(
            fontFamily: 'Syne',
            fontSize: radius * 0.72,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _reactionPill(String emoji, int count, bool isDark) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.10)
              : _navy700.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: _dm(
                11,
                FontWeight.w600,
                isDark ? Colors.white.withOpacity(0.65) : _g700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Quick Links ────────────────────────────────────────────────────────
  Widget _buildQuickLinks() {
    final links = [
      _QuickLink(
          emoji: '🕊',
          label: 'Evangelism',
          bg: const Color(0x1AB07D0A),
          border: _amberBorder,
          labelColor: _amber),
      _QuickLink(
          emoji: '🏆',
          label: 'Quiz',
          bg: const Color(0x1A5B4DB5),
          border: _purpleBorder,
          labelColor: _purple),
      _QuickLink(
          emoji: '📚',
          label: 'Library',
          bg: const Color(0x1A4A6B6E),
          border: const Color(0xFFB8D0D4),
          labelColor: _g700),
      _QuickLink(
          emoji: '💝',
          label: 'Giving',
          bg: const Color(0x1A0A841F),
          border: _greenPale,
          labelColor: _green700),
      _QuickLink(
          emoji: '🙏',
          label: 'Prayer',
          bg: const Color(0x1A5B4DB5),
          border: _purpleBorder,
          labelColor: _purple),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick links', style: _dm(11, FontWeight.w700, _g500)),
          const SizedBox(height: 8),
          Row(
            children: links.map((l) {
              return Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    margin: EdgeInsets.only(right: l == links.last ? 0 : 6),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: l.bg,
                      border: Border.all(color: l.border),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Column(
                      children: [
                        Text(l.emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(l.label,
                            style: _dm(9.5, FontWeight.w700, l.labelColor),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── 4. Directory Card ─────────────────────────────────────────────────────
  Widget _buildDirectoryCard() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: _navy800,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _navy900.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.search_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Directory',
                    style: _syne(13.5, FontWeight.w700, Colors.white)),
                Text('Explore your church & domain',
                    style: _dm(
                        11, FontWeight.w400, Colors.white.withOpacity(0.45))),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded,
                color: Colors.white.withOpacity(0.35), size: 22),
          ],
        ),
      ),
    );
  }

  // ── 5. Sermons Strip ──────────────────────────────────────────────────────
  Widget _buildSermonsStrip() {
    final sermons = [
      _SermonItem(
          title: 'The Power of Prayer',
          speaker: 'Pastor Emmanuel',
          duration: '42 min',
          format: 'Audio',
          icon: Icons.mic_rounded,
          gradient: [_navy600, _navy800]),
      _SermonItem(
          title: 'Walking in Faith',
          speaker: 'Pastor Grace',
          duration: '58 min',
          format: 'Video',
          icon: Icons.videocam_rounded,
          gradient: [_navy400, _navy800]),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      child: Column(
        children: [
          _sectionHeader('Sermons', 'See all →'),
          const SizedBox(height: 8),
          Row(
            children: sermons.map((s) {
              return Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    margin: EdgeInsets.only(right: s == sermons.last ? 0 : 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: s.gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 70,
                          child: Center(
                            child: Icon(s.icon,
                                color: Colors.white.withOpacity(0.3), size: 28),
                          ),
                        ),
                        Container(
                          height: 70,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xCC000000)],
                              stops: [0.2, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: _green600,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.play_arrow_rounded,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          right: 42,
                          bottom: 8,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(s.title,
                                  style:
                                      _dm(9.5, FontWeight.w700, Colors.white),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              Text('${s.speaker} · ${s.duration} · ${s.format}',
                                  style: _dm(8, FontWeight.w400,
                                      Colors.white.withOpacity(0.55))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── 6. Events Card ────────────────────────────────────────────────────────
  Widget _buildEventsCard() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: _amberBg,
          border: Border.all(color: _amberBorder),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📅  Sunday Service',
                      style:
                          _syne(13, FontWeight.w700, const Color(0xFF7A4E00))),
                  const SizedBox(height: 3),
                  Text('Sun 25 May · 9:00 AM',
                      style: _dm(11, FontWeight.w500, _amber)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: _amber,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('RSVP',
                    style: _dm(11.5, FontWeight.w700, Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 7. News Strip ─────────────────────────────────────────────────────────
  Widget _buildNewsStrip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Column(
        children: [
          _sectionHeader('News', 'See all →'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: _white,
                border: Border.all(color: _g100),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 64,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          colors: [_green400, _green700],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(9),
                        bottomLeft: Radius.circular(9),
                      ),
                    ),
                    child: const Center(
                        child: Text('📰', style: TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _greenBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('Church Life',
                                style: _dm(8.5, FontWeight.w700, _green700)),
                          ),
                          const SizedBox(height: 4),
                          Text('Church Newsletter — Week 21',
                              style: _dm(12, FontWeight.w600, _g900),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 3),
                          Text('Grace M. · 2 min read',
                              style: _dm(10, FontWeight.w400, _g500)),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(Icons.chevron_right_rounded,
                        color: _g300, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 8. Announcements ──────────────────────────────────────────────────────
  Widget _buildAnnouncements() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: _navyBg,
          border: Border.all(color: _navyPale),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _navy700,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Center(
                  child: Text('📢', style: TextStyle(fontSize: 13))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '📌 Youth camp registrations close Friday. Register at the office.',
                style: _dm(12, FontWeight.w500, _navy600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: _navyMuted, size: 18),
          ],
        ),
      ),
    );
  }

  // ── 9. Birthday Card ──────────────────────────────────────────────────────
  final _BirthdayItem? _birthday = _BirthdayItem(name: 'Samuel Osei');

  Widget _buildBirthdayCard(_BirthdayItem birthday) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF5B4DB5), Color(0xFF8A6FD8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _purple.withOpacity(0.25),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('🎂', style: TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("It's ${birthday.name}'s Birthday! 🎉",
                      style: _syne(13, FontWeight.w700, Colors.white)),
                  const SizedBox(height: 3),
                  Text('Send a birthday wish',
                      style: _dm(
                          11, FontWeight.w400, Colors.white.withOpacity(0.65))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Wish', style: _dm(11.5, FontWeight.w700, _purple)),
            ),
          ],
        ),
      ),
    );
  }

  // ── 10. Bottom Nav ────────────────────────────────────────────────────────
  Widget _buildBottomNav() {
    final items = [
      _NavItem(
          icon: Icons.home_rounded,
          outlineIcon: Icons.home_outlined,
          label: 'Home'),
      _NavItem(
          icon: Icons.people_rounded,
          outlineIcon: Icons.people_outline_rounded,
          label: 'Community'),
      _NavItem(
          icon: Icons.chat_bubble_rounded,
          outlineIcon: Icons.chat_bubble_outline_rounded,
          label: 'Chat',
          badge: 3),
      _NavItem(
          icon: Icons.person_rounded,
          outlineIcon: Icons.person_outline_rounded,
          label: 'Profile'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        border: Border(top: BorderSide(color: _g100, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final active = i == _navIndex;
          return GestureDetector(
            onTap: () => setState(() => _navIndex = i),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 64,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(active ? item.icon : item.outlineIcon,
                          size: 24, color: active ? _navy700 : _g300),
                      if (item.badge != null)
                        Positioned(
                          top: -4,
                          right: -6,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: _red,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text('${item.badge}',
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  )),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(item.label,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 10,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        color: active ? _navy700 : _g300,
                      )),
                  const SizedBox(height: 2),
                  if (active)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: _green600,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    const SizedBox(height: 4),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Shared section header ─────────────────────────────────────────────────
  Widget _sectionHeader(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: _dm(12, FontWeight.w700, _g500)),
        GestureDetector(
          onTap: () {},
          child: Text(action, style: _dm(11, FontWeight.w600, _navy700)),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Data models
// ─────────────────────────────────────────────────────────────────────────────

class _WodItem {
  final String level;
  final String orgName;
  final String senderName;
  final String senderTitle;
  final String senderInitials;
  final Color avatarColor;
  final String verse;
  final String reference;
  final String body;
  final int reactionPraying;
  final int reactionHeart;
  final int reactionThumb;
  final int commentCount;
  final Color cardColor;
  final Color accentColor;
  final bool isDark;
  const _WodItem({
    required this.level,
    required this.orgName,
    required this.senderName,
    required this.senderTitle,
    required this.senderInitials,
    required this.avatarColor,
    required this.verse,
    required this.reference,
    required this.body,
    required this.reactionPraying,
    required this.reactionHeart,
    required this.reactionThumb,
    required this.commentCount,
    required this.cardColor,
    required this.accentColor,
    required this.isDark,
  });
}

class _SermonItem {
  final String title;
  final String speaker;
  final String duration;
  final String format;
  final IconData icon;
  final List<Color> gradient;
  const _SermonItem({
    required this.title,
    required this.speaker,
    required this.duration,
    required this.format,
    required this.icon,
    required this.gradient,
  });
}

class _BirthdayItem {
  final String name;
  const _BirthdayItem({required this.name});
}

class _QuickLink {
  final String emoji;
  final String label;
  final Color bg;
  final Color border;
  final Color labelColor;
  const _QuickLink({
    required this.emoji,
    required this.label,
    required this.bg,
    required this.border,
    required this.labelColor,
  });
}

class _NavItem {
  final IconData icon;
  final IconData outlineIcon;
  final String label;
  final int? badge;
  const _NavItem({
    required this.icon,
    required this.outlineIcon,
    required this.label,
    this.badge,
  });
}
