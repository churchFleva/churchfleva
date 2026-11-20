import 'package:flutter/material.dart';

import '/shared/app_image.dart';

// pubspec.yaml:
//   flutter_animate: ^4.5.0
//   google_fonts: ^6.2.1
//   cached_network_image: ^3.3.1
//   font_awesome_flutter: ^10.7.0
//   share_plus: ^10.0.0   // for native share (WhatsApp / X / Instagram …)
//   path_provider: ^2.1.0 // temp dir for the shareable image

import 'dart:io' show File;
import 'dart:ui' as ui show ImageByteFormat;
import 'dart:ui' show ImageFilter;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

const _pDark = Color(0xFF062E3A);
const _p = Color(0xFF094859);
const _pMid = Color(0xFF0D5A70);
const _pLight = Color(0xFF1A7A96);
const _pMuted = Color(0xFF4FA3B8);
const _pPale = Color(0xFFD6EEF4);
const _pBg = Color(0xFFEDF7FA);
const _sDark = Color(0xFF065514);
const _s = Color(0xFF0A841F);
const _sMid = Color(0xFF1C9731);
const _sMuted = Color(0xFF6DC97A);
const _sPale = Color(0xFFD4F2D9);
const _sBg = Color(0xFFEDFAEF);
const _cream = Color(0xFFF5FAFB);
const _g100 = Color(0xFFE8F0F2);
const _g300 = Color(0xFFB8CDD2);
const _g500 = Color(0xFF6B8A92);
const _g700 = Color(0xFF2E4A52);
const _g900 = Color(0xFF0D1F25);
const _amber = Color(0xFFB07D0A);
const _amberBg = Color(0xFFFDF3DC);
const _red = Color(0xFFC0392B);
const _redBg = Color(0xFFFDECEA);
const _purple = Color(0xFF5B4DB5);
const _purpleBg = Color(0xFFEFEDF9);

const _darkBg = Color(0xFF071318);
const _darkSurface = Color(0xFF0C1E24);
const _darkSurfaceAlt = Color(0xFF112530);
const _darkLine = Color(0xFF183040);

class _S {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double page = 18;
  static const double section = 24;
}

class _R {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
}

class _T {
  static const double caption = 11.0;
  static const double label = 12.5;
  static const double body = 14.0;
  static const double subhead = 16.0;
  static const double title = 20.0;
  static const double display = 24.0;
}

class _L {
  static const double maxContentWidth = 560.0;
  static const double navHeight = 68.0;
  static const double navClearance = 170.0;
}

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

// Page background — host-provided via brand, falls back to named constants.
Color _cfBg(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkBg : b.lightBg;
}

// Card / sheet surface — brand-derived when host supplies custom bg, else named constant.
Color _cfSurface(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkSurface : Colors.white;
}

// Elevated surface for inner zones, rows, search fields.
Color _cfSurfaceAlt(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkSurfaceAlt : _pBg;
}

// Body text — neutral.
Color _cfText(BuildContext c) => _isDark(c) ? const Color(0xFFF0F8FA) : _g900;

// Muted / secondary text.
Color _cfMuted(BuildContext c) => _isDark(c) ? _g500 : _g500;

// Dividers and card borders.
Color _cfLine(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkLine : _g100;
}

bool _isSw(BuildContext c) =>
    Localizations.localeOf(c).languageCode.toLowerCase() == 'sw';
String _t(BuildContext c, String en, String sw) => _isSw(c) ? sw : en;

String _greeting(BuildContext c, String name, {String? salutation}) {
  final first = name.trim().split(' ').first;
  if (salutation != null && salutation.isNotEmpty) return '$salutation, $first';
  return _isSw(c) ? 'Habari, $first' : 'Hi, $first';
}

String _levelLabel(BuildContext c, String level) {
  if (!_isSw(c)) return level;
  const m = {
    'Cell': 'Kikundi',
    'Local Church': 'Kanisa la Mtaa',
    'Province': 'Jimbo',
    'National': 'Taifa',
  };
  return m[level] ?? level;
}

String _quickLabel(BuildContext c, String label) {
  if (!_isSw(c)) return label;
  const m = {
    'Evangelism': 'Uinjilisti',
    'Library': 'Maktaba',
    'News': 'Habari',
    'Events': 'Matukio',
    'Directory': 'Orodha',
    'Announcements': 'Matangazo',
    'Sermons': 'Mahubiri',
    'Schedules': 'Ratiba',
    'Attendance': 'Mahudhurio',
    'Quiz': 'Maswali',
    'Giving': 'Matoleo',
    'Prayer': 'Maombi',
    'Community': 'Jumuiya',
    'Celebrations': 'Sherehe',
  };
  return m[label] ?? label;
}

class _Sample {
  static const wod = [
    _WodItem(
      scope: 'National',
      sender: 'Bishop Miriam Kato',
      title: 'National Overseer',
      verse: 'Proverbs 3:5',
      extraVerses: ['Proverbs 3:6', 'Jeremiah 17:7'],
      message: 'Trust in the Lord with all your heart',
      content:
          'Before the noise of the day grows loud, bring your plans before God. '
          'Trust is not passive — it is choosing obedience while the path is still unfolding.',
      views: '2.4k',
      imageUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=160&h=160&fit=crop&crop=face',
      gradStart: Color(0xFF062E3A),
      gradEnd: Color(0xFF094859),
      accent: Color(0xFF4FA3B8),
    ),
    _WodItem(
      scope: 'Province',
      sender: 'Rev. Daniel Msuya',
      title: 'Dar es Salaam Province Pastor',
      verse: 'Isaiah 40:31',
      extraVerses: ['Psalm 27:14'],
      message: 'Strength returns as we wait on Him',
      content:
          'Waiting on God is not wasted time. It is where faith gets roots, '
          'courage gets renewed, and hurried hearts learn to hear His voice.',
      views: '918',
      imageUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=160&h=160&fit=crop&crop=face',
      gradStart: Color(0xFF0D3D52),
      gradEnd: Color(0xFF0A5C42),
      accent: Color(0xFF4DD87A),
    ),
    _WodItem(
      scope: 'Local Church',
      sender: 'Pastor Emmanuel Nyerere',
      title: 'Senior Pastor',
      verse: 'Psalm 37:5',
      message: 'Commit your way to the Lord',
      content:
          'This week, let every family, department, and cell group move with one posture: '
          'commit the work to God, do your part faithfully, and leave room for grace.',
      views: '1.6k',
      imageUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=160&h=160&fit=crop&crop=face',
      gradStart: Color(0xFF071F2B),
      gradEnd: Color(0xFF0D5A70),
      accent: Color(0xFF4FA3B8),
    ),
    _WodItem(
      scope: 'Cell',
      sender: 'Sarah Amani',
      title: 'Cell Leader – Umoja Cell',
      message: 'Christ meets us in faithful fellowship',
      content:
          'As we gather in homes this week, come ready to listen, pray, and carry one another. '
          'Small gatherings become holy ground when Christ is at the center.',
      views: '326',
      imageUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=160&h=160&fit=crop&crop=face',
      gradStart: Color(0xFF062E3A),
      gradEnd: Color(0xFF1A3A6B),
      accent: Color(0xFF4FA3B8),
    ),
  ];

  static const sermons = [
    _SermonData(
      id: 's1',
      title: 'The Power of Prayer',
      speaker: 'Pastor Emmanuel',
      speakerTitle: 'Senior Pastor',
      level: 'Local Church',
      verified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=160&h=160&fit=crop&crop=face',
      coverUrl:
          'https://images.unsplash.com/photo-1519817914152-22d216bb9170?w=620&h=420&fit=crop',
      style: _SermonStyle.photo,
      gradStart: Color(0xFF062E3A),
      gradEnd: Color(0xFF0A5C2E),
      viewCount: '3.2k',
      timeAgo: '2 days ago',
    ),
    _SermonData(
      id: 's2',
      title: 'Walking in Faith',
      speaker: 'Bishop Miriam Kato',
      speakerTitle: 'National Overseer',
      level: 'National',
      verified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=160&h=160&fit=crop&crop=face',
      coverUrl: null,
      style: _SermonStyle.solid,
      gradStart: Color(0xFF062E3A),
      gradEnd: Color(0xFF094859),
      viewCount: '1.8k',
      timeAgo: '1 week ago',
    ),
    _SermonData(
      id: 's3',
      title: 'Strength Returns',
      speaker: 'Rev. Daniel Msuya',
      speakerTitle: 'Province Pastor',
      level: 'Province',
      verified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=160&h=160&fit=crop&crop=face',
      coverUrl:
          'https://images.unsplash.com/photo-1470116945706-e6bf5d5a53ca?w=620&h=420&fit=crop',
      style: _SermonStyle.photo,
      gradStart: Color(0xFF0D1F25),
      gradEnd: Color(0xFF0D5A70),
      viewCount: '924',
      timeAgo: '2 weeks ago',
    ),
    _SermonData(
      id: 's4',
      title: 'Called to Serve',
      speaker: 'Pastor Grace Nyanda',
      speakerTitle: 'Associate Pastor',
      level: 'Local Church',
      verified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1508214751196-bcfd4ca60f91?w=160&h=160&fit=crop&crop=face',
      coverUrl: null,
      style: _SermonStyle.solid,
      gradStart: Color(0xFF0A3D52),
      gradEnd: Color(0xFF065514),
      viewCount: '610',
      timeAgo: '3 weeks ago',
    ),
  ];

  static const events = [
    _EvData(
      id: 'e1',
      title: 'Youth Worship Night',
      time: 'Friday – 6:30 PM · Main sanctuary',
      day: '02',
      month: 'JUN',
      going: '128',
      viewCount: '412',
      level: 'Local Church',
      color: _p,
      imageUrl:
          'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=620&h=420&fit=crop',
    ),
    _EvData(
      id: 'e2',
      title: 'Family Prayer Breakfast',
      time: 'Saturday – 8:00 AM · Fellowship hall',
      day: '08',
      month: 'JUN',
      going: '74',
      viewCount: '198',
      level: 'Cell',
      color: _s,
    ),
    _EvData(
      id: 'e3',
      title: 'Province Leaders Summit',
      time: 'Tuesday – 10:00 AM · Dar es Salaam',
      day: '11',
      month: 'JUN',
      going: '42',
      viewCount: '310',
      level: 'Province',
      color: _pMid,
      imageUrl:
          'https://images.unsplash.com/photo-1560439514-e960a3ef5019?w=620&h=420&fit=crop',
    ),
  ];

  static const announcements = [
    _AnnData(
      title: 'Annual Convention — Register Now',
      level: 'National',
      color: _red,
      pinned: true,
    ),
    _AnnData(
      title: 'Choir practice moves to Saturday',
      level: 'Local Church',
      color: _s,
    ),
    _AnnData(
      title: 'Baptism class starts next week',
      level: 'Province',
      color: _pMid,
    ),
    _AnnData(
      title: 'Tithing via M-Pesa now available',
      level: 'Cell',
      color: _sMid,
    ),
  ];

  // Celebration: photo-style presentation — avatar + "Name - Type".
  static const celebrations = [
    _CelebItem(
      initials: 'DM',
      name: 'Daniel Msuya',
      typeEn: 'Birthday',
      typeSw: 'Siku ya Kuzaliwa',
      icon: Icons.cake_rounded,
      avatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=120&h=120&fit=crop&crop=face',
    ),
    _CelebItem(
      initials: 'GN',
      name: 'Grace Nyanda',
      typeEn: 'Work Anniversary',
      typeSw: 'Mwaka wa Kazi',
      icon: Icons.workspace_premium_rounded,
      avatarUrl:
          'https://images.unsplash.com/photo-1508214751196-bcfd4ca60f91?w=120&h=120&fit=crop&crop=face',
    ),
    _CelebItem(
      initials: 'SA',
      name: 'Sarah Amani',
      typeEn: 'Graduation',
      typeSw: 'Mahafali',
      icon: Icons.school_rounded,
      avatarUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=120&h=120&fit=crop&crop=face',
    ),
    _CelebItem(
      initials: 'PE',
      name: 'Pastor Emmanuel',
      typeEn: 'Marriage',
      typeSw: 'Ndoa',
      icon: Icons.favorite_rounded,
      avatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop&crop=face',
    ),
  ];
}

class _CelebItem {
  const _CelebItem({
    required this.initials,
    required this.name,
    required this.typeEn,
    required this.typeSw,
    required this.icon,
    this.avatarUrl,
  });
  final String initials, name, typeEn, typeSw;
  final IconData icon;
  final String? avatarUrl;
}

class _WodItem {
  const _WodItem({
    required this.scope,
    required this.sender,
    required this.title,
    this.verse,
    required this.message,
    required this.content,
    required this.views,
    required this.imageUrl,
    required this.gradStart,
    required this.gradEnd,
    required this.accent,
    this.extraVerses,
  });
  final String scope, sender, title, message, content, views, imageUrl;
  final String? verse; // optional — a Word of the Day may have no scripture
  final Color gradStart, gradEnd, accent;
  // Optional additional scripture references shown as chips alongside `verse`.
  final List<String>? extraVerses;

  // All scripture references for this item (primary + any extras). Empty if
  // the item has no scripture at all.
  List<String> get verses => [if (verse != null) verse!, ...?extraVerses];
}

enum _SermonStyle { photo, solid }

class _SermonData {
  const _SermonData({
    required this.id,
    required this.title,
    required this.speaker,
    required this.speakerTitle,
    required this.level,
    required this.verified,
    required this.avatarUrl,
    required this.coverUrl,
    required this.style,
    required this.gradStart,
    required this.gradEnd,
    required this.viewCount,
    required this.timeAgo,
  });
  final String id,
      title,
      speaker,
      speakerTitle,
      level,
      avatarUrl,
      timeAgo,
      viewCount;
  final String? coverUrl;
  final bool verified;
  final _SermonStyle style;
  final Color gradStart, gradEnd;
}

enum _RsvpStatus { none, going, maybe, notGoing }

class _EvData {
  const _EvData({
    required this.id,
    required this.title,
    required this.time,
    required this.day,
    required this.month,
    required this.going,
    required this.viewCount,
    required this.level,
    required this.color,
    this.imageUrl,
  });
  final String id, title, time, day, month, going, viewCount, level;
  final Color color;
  final String? imageUrl;
}

class _AnnData {
  const _AnnData({
    required this.title,
    required this.level,
    required this.color,
    this.pinned = false,
  });
  final String title, level;
  final Color color;
  final bool pinned;
}

class _QLItem {
  const _QLItem(this.icon, this.label, this.color);
  final IconData icon;
  final String label;
  final Color color;
}

class _Brand {
  const _Brand({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    this.semantic,
    // Derived scales — populated by factory
    required this.primaryDark,
    required this.primaryMid,
    required this.primaryLight,
    required this.primaryMuted,
    required this.primaryPale,
    required this.primaryBg,
    required this.secondaryDark,
    required this.secondaryMid,
    required this.secondaryMuted,
    required this.secondaryPale,
    required this.secondaryBg,
    // Surface/background derived from primaryDark
    required this.darkBg,
    required this.darkSurface,
    required this.darkSurfaceAlt,
    required this.darkLine,
    required this.lightBg,
  });

  final Color primary, secondary, tertiary;
  // Semantic accent (levels, indicator dots). Defaults to tertiary/gold
  // when the host does not supply one.
  final Color? semantic;
  final Color primaryDark,
      primaryMid,
      primaryLight,
      primaryMuted,
      primaryPale,
      primaryBg;
  final Color secondaryDark,
      secondaryMid,
      secondaryMuted,
      secondaryPale,
      secondaryBg;
  final Color darkBg, darkSurface, darkSurfaceAlt, darkLine, lightBg;

  /// Derive a full brand palette from provided primary, secondary, optional tertiary.
  /// darkBgOverride / lightBgOverride let the host supply explicit background colors;
  /// when absent they are computed from the primary hue.
  factory _Brand.derive({
    required Color primary,
    required Color secondary,
    Color? tertiary,
    Color? semantic,
    Color? darkBgOverride,
    Color? lightBgOverride,
  }) {
    Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
    Color darken(Color c, double t) => mix(c, Colors.black, t);
    Color lighten(Color c, double t) => mix(c, Colors.white, t);

    // Primary scale
    final pDark = darken(primary, 0.42);
    final pMid = mix(primary, darken(primary, 0.2), 0.5);
    final pLight = lighten(primary, 0.28);
    final pMuted = lighten(primary, 0.52);
    final pPale = lighten(primary, 0.78);
    final pBg = lighten(primary, 0.92);

    // Secondary scale
    final sDark = darken(secondary, 0.42);
    final sMid = mix(secondary, darken(secondary, 0.2), 0.5);
    final sMuted = lighten(secondary, 0.52);
    final sPale = lighten(secondary, 0.78);
    final sBg = lighten(secondary, 0.92);

    // Dark-mode page background: host override OR the named dark constant.
    final dBg = darkBgOverride ?? _darkBg;

    // Dark-mode surface layers: host-derived or named constants.
    final dSurface =
        darkBgOverride != null ? lighten(darkBgOverride, 0.07) : _darkSurface;
    final dSurfaceAlt = darkBgOverride != null
        ? lighten(darkBgOverride, 0.12)
        : _darkSurfaceAlt;
    final dLine =
        darkBgOverride != null ? lighten(darkBgOverride, 0.18) : _darkLine;

    // Light page background: host override OR the named cream constant.
    final lBg = lightBgOverride ?? _cream;

    return _Brand(
      primary: primary,
      secondary: secondary,
      tertiary: tertiary ?? pLight,
      semantic: semantic,
      primaryDark: pDark,
      primaryMid: pMid,
      primaryLight: pLight,
      primaryMuted: pMuted,
      primaryPale: pPale,
      primaryBg: pBg,
      secondaryDark: sDark,
      secondaryMid: sMid,
      secondaryMuted: sMuted,
      secondaryPale: sPale,
      secondaryBg: sBg,
      darkBg: dBg,
      darkSurface: dSurface,
      darkSurfaceAlt: dSurfaceAlt,
      darkLine: dLine,
      lightBg: lBg,
    );
  }

  // Gold (tertiary) — legacy accent for celebration card frame, etc.
  Color get gold => tertiary;

  // Semantic accent — used for level badges (on plain cards) and indicator
  // dots (on photo/gradient cards). Falls back to gold (tertiary) when omitted.
  Color get semanticColor => semantic ?? tertiary;
}

class _BrandScope extends InheritedWidget {
  const _BrandScope({required this.brand, required super.child});
  final _Brand brand;

  static _Brand of(BuildContext ctx) =>
      ctx.dependOnInheritedWidgetOfExactType<_BrandScope>()?.brand ??
      _Brand.derive(primary: _p, secondary: _s);

  @override
  bool updateShouldNotify(_BrandScope old) =>
      brand.primary != old.brand.primary;
}

/// ─────────────────────────────────────────────────────────────────────────────
/// MAIN WIDGET
/// ─────────────────────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.width,
    this.height,
    this.lifecycleState,
    this.userId,
    this.userDisplayName,
    this.userAvatarUrl,
    this.userLocale,
    this.membershipStatus,
    this.churchId,
    this.churchName,
    this.churchLogoUrl,
    this.isChurchVerified,
    this.profileComplete,
    this.profileCompletionPct,
    this.subscriptionState,
    this.trialDaysLeft,
    this.hasAdminRole,
    this.hiddenModules = const {},
    this.userRoleCode,
    this.onNavigateDrawer,
    this.onNavigateNotifications,
    this.onNavigateAuth,
    this.onNavigateCompleteProfile,
    this.onNavigateJoinChurch,
    this.onNavigateSermonDetail,
    this.onNavigateSermonsAll,
    this.onNavigateEventDetail,
    this.onNavigateEventsAll,
    this.onNavigateNewsAll,
    this.onNavigateDirectory,
    this.onNavigateEvangelism,
    this.onNavigateQuiz,
    this.onNavigateLibrary,
    this.onNavigateGiving,
    this.onNavigatePrayer,
    this.onNavigateAdmin,
    this.onNavigateWod,
    this.onShareWord,
    this.onNavigateHome,
    this.onNavigateCommunity,
    this.onNavigateChat,
    this.onNavigateProfile,
    this.onNavigateNotificationSettings,
    this.onNavigatePrivacyPolicy,
    this.onNavigateSupport,
    this.onNavigateManagement,
    this.onNavigateSchedules,
    this.onLightMode,
    this.onDarkMode,
    this.onKiswahili,
    this.onEnglish,
    this.primaryBackgroundColor,
    this.secondaryBackgroundColor,
    this.primaryBrandColor,
    this.secondaryBrandColor,
    this.semanticColor,
    this.salutation,
  });

  final double? width;
  final double? height;
  final int? lifecycleState;
  final String? userId;
  final String? userDisplayName;
  final String? userAvatarUrl;
  final String? userLocale;
  final String? membershipStatus;
  final String? churchId;
  final String? churchName;
  final String? churchLogoUrl;
  final bool? isChurchVerified;
  final bool? profileComplete;
  final int? profileCompletionPct;
  final String? subscriptionState;
  final int? trialDaysLeft;
  final bool? hasAdminRole;

  /// Modules switched off for the member's church (docs/modules.md); their
  /// quick links, create-menu items and Home sections are hidden.
  final Set<String> hiddenModules;
  final String? userRoleCode;
  final Future Function()? onNavigateDrawer;
  final Future Function()? onNavigateNotifications;
  final Future Function()? onNavigateAuth;
  final Future Function()? onNavigateCompleteProfile;
  final Future Function()? onNavigateJoinChurch;
  final Future Function(String sermonId)? onNavigateSermonDetail;
  final Future Function()? onNavigateSermonsAll;
  final Future Function(String eventId)? onNavigateEventDetail;
  final Future Function()? onNavigateEventsAll;
  final Future Function()? onNavigateNewsAll;
  final Future Function()? onNavigateDirectory;
  final Future Function()? onNavigateEvangelism;
  final Future Function()? onNavigateQuiz;
  final Future Function()? onNavigateLibrary;
  final Future Function()? onNavigateGiving;
  final Future Function()? onNavigatePrayer;
  final Future Function()? onNavigateAdmin;
  final Future Function()? onNavigateWod;
  final Future Function(String text)? onShareWord;
  final Future Function()? onNavigateHome;
  final Future Function()? onNavigateCommunity;
  final Future Function()? onNavigateChat;
  final Future Function()? onNavigateProfile;
  final Future Function()? onNavigateNotificationSettings;
  final Future Function()? onNavigatePrivacyPolicy;
  final Future Function()? onNavigateSupport;
  final Future Function()? onNavigateManagement;
  final Future Function()? onNavigateSchedules;
  final Future Function()? onLightMode;
  final Future Function()? onDarkMode;
  final Future Function()? onKiswahili;
  final Future Function()? onEnglish;
  final Color? primaryBackgroundColor;
  final Color? secondaryBackgroundColor;
  final Color? primaryBrandColor;
  final Color? secondaryBrandColor;
  final Color? semanticColor;
  final String? salutation;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _navIndex = 0;
  int _selectedQuickIdx = -1;
  bool _showCelebration = true;
  bool _createOpen = false;
  final Map<String, _RsvpStatus> _rsvp = {};

  int get _lc => widget.lifecycleState ?? 3;
  bool get _isAnon => _lc == 0;
  bool get _needsChurch => _lc == 1;
  bool get _isUnverified => _lc == 2;
  bool get _isVerified => _lc >= 3;
  bool get _isSuspended => _lc == 5;
  bool get _hasTrial =>
      widget.subscriptionState == 'trial' && (widget.trialDaysLeft ?? 0) > 0;

  Future<void> _go(Future Function()? cb) async {
    if (cb != null) await cb();
  }

  Future<void> _go1(Future Function(String id)? cb, String id) async {
    if (cb != null) await cb(id);
  }

  void _handleQuickAction(String label) {
    switch (label) {
      case 'Evangelism':
        _go(widget.onNavigateEvangelism);
        break;
      case 'Library':
        _go(widget.onNavigateLibrary);
        break;
      case 'News':
      case 'Announcements':
        _go(widget.onNavigateNewsAll);
        break;
      case 'Events':
      case 'Schedules':
        _go(widget.onNavigateEventsAll);
        break;
      case 'Sermons':
        _go(widget.onNavigateSermonsAll);
        break;
      case 'Community':
        _go(widget.onNavigateCommunity);
        break;
      case 'Directory':
      case 'Attendance':
        _go(widget.onNavigateDirectory);
        break;
      case 'Quiz':
        _go(widget.onNavigateQuiz);
        break;
      case 'Giving':
        _go(widget.onNavigateGiving);
        break;
      case 'Prayer':
        _go(widget.onNavigatePrayer);
        break;
    }
  }

  Widget? _buildBanner() {
    if (_isSuspended) return _LifecycleBanner.suspended();
    if (_isAnon)
      return _LifecycleBanner.guest(onTap: () => _go(widget.onNavigateAuth));
    if (_needsChurch)
      return _LifecycleBanner.joinChurch(
        onTap: () => _go(widget.onNavigateJoinChurch),
      );
    if (_isUnverified) return _LifecycleBanner.unverified();
    if (_isVerified && !(widget.profileComplete ?? true))
      return _ProfileCompletionBanner(
        pct: widget.profileCompletionPct ?? 40,
        onTap: () => _go(widget.onNavigateCompleteProfile),
      );
    if (_hasTrial) return _TrialBanner(days: widget.trialDaysLeft ?? 0);
    return null;
  }

  @override
  Widget build(BuildContext ctx) {
    final mq = MediaQuery.of(ctx);
    final maxW = mq.size.width >= 620 ? _L.maxContentWidth : double.infinity;
    final safeL = mq.padding.left;
    final safeR = mq.padding.right;
    final banner = _buildBanner();

    final brand = _Brand.derive(
      primary: widget.primaryBrandColor ?? _p,
      secondary: widget.secondaryBrandColor ?? _s,
      // Host-provided semantic accent → level badges + indicator dots.
      semantic: widget.semanticColor,
      // tertiary keeps the celebration-card frame consistent with semantic.
      tertiary: widget.semanticColor,
      // primaryBackgroundColor = dark mode page bg (FlutterFlow adapts it)
      // secondaryBackgroundColor = light mode page bg
      darkBgOverride: widget.primaryBackgroundColor,
      lightBgOverride: widget.secondaryBackgroundColor,
    );

    return _BrandScope(
      brand: brand,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Scaffold(
          backgroundColor: _cfBg(ctx),
          body: Builder(
            builder: (sc) {
              return SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxW),
                    child: Stack(
                      children: [
                        RefreshIndicator(
                          color: brand.primary,
                          onRefresh: () async => await Future.delayed(
                            const Duration(milliseconds: 800),
                          ),
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            slivers: [
                              SliverPersistentHeader(
                                pinned: true,
                                delegate: _StickyHeaderDelegate(
                                  userName: widget.userDisplayName ?? 'Grace',
                                  salutation: widget.salutation,
                                  churchName:
                                      widget.churchName ?? 'Kanisa la Kwanza',
                                  isVerified: _isVerified,
                                  userAvatarUrl: widget.userAvatarUrl,
                                  churchLogoUrl: widget.churchLogoUrl,
                                  brand: brand,
                                  onBellTap: () =>
                                      _go(widget.onNavigateNotifications),
                                ),
                              ),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: _S.lg),
                              ),
                              if (banner != null) ...[
                                SliverToBoxAdapter(child: banner),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.md),
                                ),
                              ],
                              if (_showCelebration &&
                                  !widget.hiddenModules
                                      .contains('birthdays')) ...[
                                SliverToBoxAdapter(
                                  child: _CelebrationCarousel(
                                    onClose: () => setState(
                                      () => _showCelebration = false,
                                    ),
                                    onBless: () {},
                                  ),
                                ),
                                // More breathing room before quick links.
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.section),
                                ),
                              ],
                              SliverToBoxAdapter(
                                child: _QuickLinks(
                                  hidden: widget.hiddenModules,
                                  selectedIndex: _selectedQuickIdx,
                                  onSelected: (i) {
                                    HapticFeedback.lightImpact();
                                    setState(() => _selectedQuickIdx = i);
                                    _handleQuickAction(
                                      _QuickLinks.visible(widget.hiddenModules)
                                          .take(8)
                                          .elementAt(i)
                                          .label,
                                    );
                                  },
                                  onSeeAll: () => _showAllLinksSheet(ctx),
                                ),
                              ),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: _S.section),
                              ),
                              if (!widget.hiddenModules
                                  .contains('word_of_day')) ...[
                                SliverToBoxAdapter(
                                  child: _WordOfDaySection(
                                    onSeeAll: () => _go(widget.onNavigateWod),
                                    churchName: widget.churchName,
                                    churchLogoUrl: widget.churchLogoUrl,
                                    onShare: (text) {
                                      if (widget.onShareWord != null) {
                                        widget.onShareWord!(text);
                                      }
                                    },
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.section),
                                ),
                              ],
                              if (!widget.hiddenModules
                                  .contains('sermons')) ...[
                                SliverToBoxAdapter(
                                  child: _SermonsSection(
                                    safeL: safeL,
                                    safeR: safeR,
                                    onSeeAll: () =>
                                        _go(widget.onNavigateSermonsAll),
                                    onSermonTap: (id) =>
                                        _go1(widget.onNavigateSermonDetail, id),
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.section),
                                ),
                              ],
                              if (!widget.hiddenModules.contains('events')) ...[
                                SliverToBoxAdapter(
                                  child: _EventsSection(
                                    safeL: safeL,
                                    safeR: safeR,
                                    responses: _rsvp,
                                    onSeeAll: () =>
                                        _go(widget.onNavigateEventsAll),
                                    onEventTap: (id) =>
                                        _go1(widget.onNavigateEventDetail, id),
                                    onRespond: (id, status) {
                                      HapticFeedback.mediumImpact();
                                      setState(() {
                                        if (status == _RsvpStatus.none) {
                                          _rsvp.remove(id);
                                        } else {
                                          _rsvp[id] = status;
                                        }
                                      });
                                    },
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.section),
                                ),
                              ],
                              if (!widget.hiddenModules
                                  .contains('announcements')) ...[
                                SliverToBoxAdapter(
                                  child: _SectionHeader(
                                    title:
                                        _t(ctx, 'Announcements', 'Matangazo'),
                                    action: _t(ctx, 'See all', 'Tazama yote'),
                                    onAction: () =>
                                        _go(widget.onNavigateNewsAll),
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.md),
                                ),
                                SliverToBoxAdapter(
                                  child: _AnnouncementsStrip(
                                    safeL: safeL,
                                    safeR: safeR,
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: _S.section + _S.lg),
                                ),
                              ],
                              if (!widget.hiddenModules.contains('social_feed'))
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: _S.page + safeL,
                                    ),
                                    child: _CommunityPulse(
                                      onOpen: () =>
                                          _go(widget.onNavigateCommunity),
                                    ),
                                  ),
                                ),
                              SliverToBoxAdapter(
                                child: SizedBox(height: _L.navClearance),
                              ),
                            ],
                          ),
                        ),
                        // Full-screen frosted scrim for the create menu —
                        // covers the entire page, blurs + dims, and closes the
                        // menu when tapped anywhere outside the panel/FAB.
                        if (_createOpen)
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () => setState(() => _createOpen = false),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 14,
                                  sigmaY: 14,
                                ),
                                child: Container(
                                  color: Colors.black.withOpacity(
                                    _isDark(ctx) ? 0.46 : 0.30,
                                  ),
                                ),
                              ),
                            ).animate().fadeIn(duration: 200.ms),
                          ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _BottomNav2(
                            selectedIndex: _navIndex,
                            onTap: _handleNav,
                            expanded: _createOpen,
                            onToggleCreate: () =>
                                setState(() => _createOpen = !_createOpen),
                            onEvangelism: () =>
                                _go(widget.onNavigateEvangelism),
                            onLibrary: () => _go(widget.onNavigateLibrary),
                            onNews: () => _go(widget.onNavigateNewsAll),
                            onEvents: () => _go(widget.onNavigateEventsAll),
                            onSermons: () => _go(widget.onNavigateSermonsAll),
                            onSchedules: () => _go(widget.onNavigateSchedules),
                            onCommunity: () => _go(widget.onNavigateCommunity),
                            onAnnouncements: () =>
                                _go(widget.onNavigateNewsAll),
                            onSettings: () => _showSettingsSheet(ctx),
                            hidden: widget.hiddenModules,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _handleNav(int i) {
    HapticFeedback.selectionClick();
    setState(() => _navIndex = i);
    switch (i) {
      case 0:
        _go(widget.onNavigateHome);
        break;
      case 1:
        _go(widget.onNavigateDirectory);
        break;
      case 2:
        _go(widget.onNavigateChat);
        break;
      case 3:
        _showSettingsSheet(context);
        break;
    }
  }

  void _showAllLinksSheet(BuildContext ctx) {
    _showBlurredSheet(
      context: ctx,
      builder: (_) =>
          _AllLinksSheet(items: _QuickLinks.visible(widget.hiddenModules)),
    );
  }

  void _showSettingsSheet(BuildContext ctx) {
    _showBlurredSheet(
      context: ctx,
      builder: (_) => _SettingsSheet(
        hasAdminRole: widget.hasAdminRole ?? false,
        onNavigateProfile: () {
          Navigator.pop(ctx);
          _go(widget.onNavigateProfile);
        },
        onNavigateAdmin: () {
          Navigator.pop(ctx);
          _go(widget.onNavigateAdmin);
        },
        onNavigateNotificationSettings: () {
          Navigator.pop(ctx);
          _go(widget.onNavigateNotificationSettings);
        },
        onNavigatePrivacyPolicy: () {
          Navigator.pop(ctx);
          _go(widget.onNavigatePrivacyPolicy);
        },
        onNavigateSupport: () {
          Navigator.pop(ctx);
          _go(widget.onNavigateSupport);
        },
        onNavigateManagement: () {
          Navigator.pop(ctx);
          _go(widget.onNavigateManagement);
        },
        onLightMode: () {
          Navigator.pop(ctx);
          _go(widget.onLightMode);
        },
        onDarkMode: () {
          Navigator.pop(ctx);
          _go(widget.onDarkMode);
        },
        onKiswahili: () {
          Navigator.pop(ctx);
          _go(widget.onKiswahili);
        },
        onEnglish: () {
          Navigator.pop(ctx);
          _go(widget.onEnglish);
        },
      ),
    );
  }
}

// Shared launcher for bottom sheets with a frosted, animated backdrop. The
// background dims AND blurs as the sheet rises (and reverses as it closes),
// giving every rising sheet the same polished glass effect.
Future<T?> _showBlurredSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final dark = _isDark(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    // We draw our own dim inside the blur layer, so keep the native one off.
    barrierColor: Colors.transparent,
    builder: (sheetCtx) {
      final anim =
          ModalRoute.of(sheetCtx)?.animation ?? kAlwaysCompleteAnimation;
      return AnimatedBuilder(
        animation: anim,
        builder: (_, child) {
          final t = Curves.easeOut.transform(anim.value.clamp(0.0, 1.0));
          return Stack(
            children: [
              // Full-screen frosted, dimmed backdrop that ramps with the sheet.
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.of(sheetCtx).maybePop(),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: (dark ? 14 : 22) * t,
                      sigmaY: (dark ? 14 : 22) * t,
                    ),
                    child: Container(
                      color: Colors.black.withOpacity((dark ? 0.55 : 0.36) * t),
                    ),
                  ),
                ),
              ),
              // The sheet itself, anchored to the bottom.
              child!,
            ],
          );
        },
        child: Align(
          alignment: Alignment.bottomCenter,
          child: builder(sheetCtx),
        ),
      );
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  STICKY HEADER
// ─────────────────────────────────────────────────────────────────────────────
Color _quickTileFill(BuildContext ctx, Color color) =>
    color.withOpacity(_isDark(ctx) ? 0.20 : 0.10);

Color _quickTileBorder(BuildContext ctx, Color color) =>
    color.withOpacity(_isDark(ctx) ? 0.24 : 0.22);

class _GlassSheetPanel extends StatelessWidget {
  const _GlassSheetPanel({
    required this.child,
    this.margin = const EdgeInsets.all(_S.md),
    this.padding = const EdgeInsets.fromLTRB(_S.lg, _S.md, _S.lg, _S.lg),
    this.constraints,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final brand = _BrandScope.of(ctx);
    final primary = brand.primary;

    // ── DARK MODE: true frosted glass — translucent layers over blurred bg ──
    // ── LIGHT MODE: frosted-solid card — fully readable white surface with
    //    just enough blur to signal elevation, plus a crisp brand-tinted
    //    border and a strong shadow to lift it clearly off the page.

    final Widget panel;

    if (dark) {
      // Dark: no BackdropFilter on the panel itself — the scrim behind the
      // modal already blurred the page. A second blur here blurs the blurred
      // scrim (not real content) and kills the glassy look. Instead the panel
      // achieves its glass feel purely through the translucent gradient +
      // brand-tinted border + shimmer stripe sitting over the blurred backdrop.
      final surfaceTop = Colors.white.withOpacity(0.10);
      final surfaceMid = primary.withOpacity(0.08);
      final surfaceBot = _cfSurface(ctx).withOpacity(0.55);
      final borderColor =
          Color.lerp(Colors.white, primary, 0.35)!.withOpacity(0.22);

      panel = ClipRRect(
        borderRadius: BorderRadius.circular(_R.lg),
        child: Container(
          constraints: constraints,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.38, 1.0],
              colors: [surfaceTop, surfaceMid, surfaceBot],
            ),
            borderRadius: BorderRadius.circular(_R.lg),
            border: Border.all(color: borderColor, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.40),
                blurRadius: 48,
                offset: const Offset(0, 20),
              ),
              BoxShadow(
                color: primary.withOpacity(0.10),
                blurRadius: 20,
                offset: const Offset(0, -4),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 1.0,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(0.30),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(_R.lg),
                      topRight: Radius.circular(_R.lg),
                    ),
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      );
    } else {
      // Light: solid white card — maximum contrast, fully readable.
      // A mild blur still runs so content underneath stays contextual,
      // but the surface itself is opaque so nothing bleeds through.
      final borderColor = primary.withOpacity(0.20);

      panel = ClipRRect(
        borderRadius: BorderRadius.circular(_R.lg),
        child: BackdropFilter(
          // Lighter blur — context hint without see-through muddiness.
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            constraints: constraints,
            padding: padding,
            decoration: BoxDecoration(
              // Pure white base — all text, icons, and controls fully legible.
              color: Colors.white,
              borderRadius: BorderRadius.circular(_R.lg),
              // Brand-tinted border: makes the sheet feel connected without
              // relying on translucency for the effect.
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: [
                // Strong diffuse shadow — the main cue that this floats above the page.
                BoxShadow(
                  color: Colors.black.withOpacity(0.13),
                  blurRadius: 40,
                  offset: const Offset(0, 16),
                ),
                // Tight contact shadow for crisp edge definition.
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
                // Very faint primary-coloured bottom glow —
                // reinforces brand without affecting readability.
                BoxShadow(
                  color: primary.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Thin top-edge highlight stripe — gives the card a
                // "glass rim" feel without making content harder to read.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          primary.withOpacity(0.18),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(_R.lg),
                        topRight: Radius.circular(_R.lg),
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: margin,
        child: panel,
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _StickyHeaderDelegate({
    required this.userName,
    required this.churchName,
    required this.isVerified,
    required this.onBellTap,
    required this.brand,
    this.userAvatarUrl,
    this.churchLogoUrl,
    this.salutation,
  });

  final String userName, churchName;
  final bool isVerified;
  final String? userAvatarUrl, churchLogoUrl, salutation;
  final VoidCallback onBellTap;
  final _Brand brand;

  @override
  double get minExtent => 62.0;
  @override
  double get maxExtent => 106.0;

  @override
  Widget build(BuildContext ctx, double shrinkOffset, bool overlapsContent) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final dark = _isDark(ctx);

    final Color surface = dark ? _cfSurface(ctx) : Colors.white;
    // Always keep a light glass blur, deepening slightly as it shrinks.
    final double surfaceOpacity = dark ? (0.32 + t * 0.40) : (0.40 + t * 0.42);
    final double blur = 16.0 + t * 12.0;
    const bool onGrad = false;

    return SizedBox.expand(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Translucent glass tint (no opaque page fill, so content
              // scrolling underneath blurs through the header).
              Positioned.fill(
                child: Container(color: surface.withOpacity(surfaceOpacity)),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Container(
                    height: 0.5,
                    color: dark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    _S.page,
                    _S.sm,
                    _S.page,
                    _S.xs,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: t > 0.56
                              ? _CompactHeader(
                                  key: const ValueKey('c'),
                                  churchName: churchName,
                                  isVerified: isVerified,
                                  logoUrl: churchLogoUrl,
                                  brand: brand,
                                  onGradient: onGrad,
                                )
                              : _ExpandedHeader(
                                  key: const ValueKey('e'),
                                  userName: userName,
                                  churchName: churchName,
                                  isVerified: isVerified,
                                  logoUrl: churchLogoUrl,
                                  salutation: salutation,
                                  brand: brand,
                                  onGradient: onGrad,
                                ),
                        ),
                      ),
                      const SizedBox(width: _S.sm),
                      _HeaderAvatar(
                        avatarUrl: userAvatarUrl,
                        userName: userName,
                        brand: brand,
                      ),
                      const SizedBox(width: _S.xs + 2),
                      _HeaderBtn(
                        icon: Icons.notifications_outlined,
                        onTap: onBellTap,
                        badge: _HeaderBadge.dot,
                        brand: brand,
                        forceLight: onGrad,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate old) => true;
}

enum _HeaderBadge { none, dot }

class _HeaderBtn extends StatelessWidget {
  const _HeaderBtn({
    required this.icon,
    required this.onTap,
    required this.brand,
    this.badge = _HeaderBadge.none,
    this.forceLight = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final _Brand brand;
  final _HeaderBadge badge;
  final bool forceLight;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final onGrad = forceLight;
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(_R.sm),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: onGrad
              ? Colors.white.withOpacity(0.18)
              : (dark
                  ? brand.primary.withOpacity(0.14)
                  : brand.primary.withOpacity(0.07)),
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(
            color: onGrad
                ? Colors.white.withOpacity(0.30)
                : (dark
                    ? brand.primary.withOpacity(0.22)
                    : brand.primary.withOpacity(0.14)),
            width: 0.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              color: onGrad
                  ? Colors.white
                  : (dark ? brand.tertiary : brand.primary),
              size: 21,
            ),
            if (badge == _HeaderBadge.dot)
              Positioned(
                right: 9,
                top: 9,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: brand.secondary,
                    border: Border.all(
                      color: onGrad
                          ? Colors.white.withOpacity(0.5)
                          : (dark ? const Color(0xFF071318) : Colors.white),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderAvatar extends StatelessWidget {
  const _HeaderAvatar({
    required this.userName,
    required this.brand,
    this.avatarUrl,
  });
  final String userName;
  final String? avatarUrl;
  final _Brand brand;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    const double size = 42.0;
    final parts = userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    String initials;
    if (parts.isEmpty) {
      initials = '?';
    } else if (parts.length == 1) {
      final p = parts[0];
      initials = p.substring(0, p.length >= 2 ? 2 : 1).toUpperCase();
    } else if (parts.length == 2) {
      initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else {
      initials =
          '${parts.first[0]}${parts[1][0]}${parts.last[0]}'.toUpperCase();
    }

    final Color bgStart = brand.primary;
    final Color bgEnd = brand.secondary;
    final ringColor =
        dark ? Colors.white.withOpacity(0.16) : Colors.white.withOpacity(0.85);

    return SizedBox(
      width: size,
      height: size,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bgStart, bgEnd],
          ),
          border: Border.all(color: ringColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: brand.primary.withOpacity(dark ? 0.0 : 0.22),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipOval(
          child: (avatarUrl != null && avatarUrl!.isNotEmpty)
              ? AppImage(
                  avatarUrl!,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  placeholder: (_) => _AvatarInitials(
                    initials: initials,
                    bgStart: bgStart,
                    bgEnd: bgEnd,
                  ),
                  errorWidget: (_) => _AvatarInitials(
                    initials: initials,
                    bgStart: bgStart,
                    bgEnd: bgEnd,
                  ),
                )
              : _AvatarInitials(
                  initials: initials,
                  bgStart: bgStart,
                  bgEnd: bgEnd,
                ),
        ),
      ),
    );
  }
}

class _AvatarInitials extends StatelessWidget {
  const _AvatarInitials({
    required this.initials,
    required this.bgStart,
    required this.bgEnd,
  });
  final String initials;
  final Color bgStart, bgEnd;

  @override
  Widget build(BuildContext ctx) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bgStart, bgEnd],
          ),
        ),
        child: Text(
          initials,
          style: GoogleFonts.inter(
            fontSize: initials.length >= 3 ? 12.5 : 14.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
            color: Colors.white,
          ),
        ),
      );
}

// Logo pill: NO background fill/gradient — it inherits the header background.
// Only the logo (or a minimal initials fallback) is shown.
class _ChurchLogoPill extends StatelessWidget {
  const _ChurchLogoPill({
    required this.logoUrl,
    required this.churchName,
    required this.brand,
    this.compact = false,
    this.onGradient = false,
  });
  final String? logoUrl;
  final String churchName;
  final _Brand brand;
  final bool compact, onGradient;

  @override
  Widget build(BuildContext ctx) {
    final outer = compact ? 34.0 : 40.0;
    final radius = compact ? 9.0 : 11.0;
    return SizedBox(
      width: outer,
      height: outer,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        // Transparent — inherits whatever sits behind the header.
        child: (logoUrl != null && logoUrl!.isNotEmpty)
            ? AppImage(
                logoUrl!,
                width: outer,
                height: outer,
                fit: BoxFit.contain,
                placeholder: (_) =>
                    _LogoFallback(name: churchName, brand: brand, size: outer),
                errorWidget: (_) =>
                    _LogoFallback(name: churchName, brand: brand, size: outer),
              )
            : _LogoFallback(name: churchName, brand: brand, size: outer),
      ),
    );
  }
}

// Minimal fallback when no logo URL — brand-tinted initials, no solid box,
// so it reads as part of the header rather than a chip.
class _LogoFallback extends StatelessWidget {
  const _LogoFallback({
    required this.name,
    required this.brand,
    required this.size,
  });
  final String name;
  final _Brand brand;
  final double size;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final parts = name.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.inter(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
          color: dark ? brand.tertiary : brand.primary,
        ),
      ),
    );
  }
}

class _ExpandedHeader extends StatelessWidget {
  const _ExpandedHeader({
    super.key,
    required this.userName,
    required this.churchName,
    required this.isVerified,
    required this.brand,
    this.logoUrl,
    this.salutation,
    this.onGradient = false,
  });
  final String userName, churchName;
  final bool isVerified, onGradient;
  final String? logoUrl, salutation;
  final _Brand brand;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _ChurchLogoPill(
          logoUrl: logoUrl,
          churchName: churchName,
          brand: brand,
          onGradient: onGradient,
        ),
        const SizedBox(width: _S.sm + 2),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _greeting(ctx, userName, salutation: salutation),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: _T.title,
                        fontWeight: FontWeight.w800,
                        color: onGradient ? Colors.white : _cfText(ctx),
                        letterSpacing: -0.5,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (isVerified) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.verified_rounded,
                      size: 16,
                      // Verified = trust/success → secondary accent.
                      color: onGradient ? Colors.white : brand.secondary,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      churchName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: _T.label,
                        fontWeight: FontWeight.w600,
                        color: onGradient
                            ? Colors.white.withOpacity(0.75)
                            : (dark
                                ? brand.tertiary.withOpacity(0.80)
                                : brand.primary.withOpacity(0.72)),
                      ),
                    ),
                  ),
                  if (isVerified) ...[
                    const SizedBox(width: 3),
                    Icon(
                      Icons.verified_rounded,
                      size: 13,
                      // Church verification → secondary trust accent.
                      color: onGradient
                          ? Colors.white.withOpacity(0.85)
                          : brand.secondary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactHeader extends StatelessWidget {
  const _CompactHeader({
    super.key,
    required this.churchName,
    required this.brand,
    this.isVerified = false,
    this.logoUrl,
    this.onGradient = false,
  });
  final String churchName;
  final _Brand brand;
  final bool isVerified;
  final String? logoUrl;
  final bool onGradient;

  @override
  Widget build(BuildContext ctx) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _ChurchLogoPill(
          logoUrl: logoUrl,
          churchName: churchName,
          brand: brand,
          compact: true,
          onGradient: onGradient,
        ),
        const SizedBox(width: _S.sm),
        Flexible(
          child: Text(
            churchName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: _T.subhead,
              fontWeight: FontWeight.w800,
              color: onGradient ? Colors.white : _cfText(ctx),
              letterSpacing: -0.3,
            ),
          ),
        ),
        if (isVerified) ...[
          const SizedBox(width: 4),
          Icon(
            Icons.verified_rounded,
            size: 15,
            color:
                onGradient ? Colors.white.withOpacity(0.85) : brand.secondary,
          ),
        ],
      ],
    );
  }
}

class _NavItem {
  const _NavItem(this.activeIcon, this.inactiveIcon, this.label, this.badge);
  final FaIconData activeIcon, inactiveIcon;
  final String label;
  final String? badge;
}

// ─────────────────────────────────────────────────────────────────────────────
//  BOTTOM NAV  (refined — flat active state, FontAwesome icons, clean create menu)
// ─────────────────────────────────────────────────────────────────────────────
class _BottomNav2 extends StatefulWidget {
  const _BottomNav2({
    required this.selectedIndex,
    required this.onTap,
    required this.expanded,
    required this.onToggleCreate,
    required this.onEvangelism,
    required this.onLibrary,
    required this.onNews,
    required this.onEvents,
    required this.onSermons,
    required this.onSchedules,
    required this.onCommunity,
    required this.onAnnouncements,
    required this.onSettings,
    this.hidden = const {},
  });

  final Set<String> hidden;

  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool expanded;
  final VoidCallback onToggleCreate;
  final VoidCallback onEvangelism,
      onLibrary,
      onNews,
      onEvents,
      onSermons,
      onSchedules,
      onCommunity,
      onAnnouncements,
      onSettings;

  @override
  State<_BottomNav2> createState() => _BottomNav2State();
}

class _BottomNav2State extends State<_BottomNav2>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;

  bool get _expanded => widget.expanded;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: widget.expanded ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(_BottomNav2 old) {
    super.didUpdateWidget(old);
    if (widget.expanded != old.expanded) {
      if (widget.expanded) {
        _ac.forward();
      } else {
        _ac.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  void _toggleCreate() {
    HapticFeedback.mediumImpact();
    widget.onToggleCreate();
  }

  void _runShortcut(VoidCallback action) {
    HapticFeedback.lightImpact();
    if (widget.expanded) widget.onToggleCreate();
    action();
  }

  List<_CreateFabItem> _actions(BuildContext ctx) => [
        for (final (label, item) in _allActions(ctx))
          if (!widget.hidden.contains(_moduleOfLink[label])) item,
      ];

  List<(String, _CreateFabItem)> _allActions(BuildContext ctx) => [
        (
          'Evangelism',
          _CreateFabItem(
            Icons.volunteer_activism_outlined,
            _t(ctx, 'Evangelism', 'Uinjilisti'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onEvangelism),
          )
        ),
        (
          'Library',
          _CreateFabItem(
            Icons.library_books_outlined,
            _t(ctx, 'Library', 'Maktaba'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onLibrary),
          )
        ),
        (
          'News',
          _CreateFabItem(
            Icons.article_outlined,
            _t(ctx, 'News', 'Habari'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onNews),
          )
        ),
        (
          'Events',
          _CreateFabItem(
            Icons.event_available_outlined,
            _t(ctx, 'Events', 'Matukio'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onEvents),
          )
        ),
        (
          'Sermons',
          _CreateFabItem(
            Icons.menu_book_outlined,
            _t(ctx, 'Sermons', 'Mahubiri'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onSermons),
          )
        ),
        (
          'Schedules',
          _CreateFabItem(
            Icons.calendar_month_outlined,
            _t(ctx, 'Schedules', 'Ratiba'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onSchedules),
          )
        ),
        (
          'Community',
          _CreateFabItem(
            Icons.groups_outlined,
            _t(ctx, 'Community', 'Jumuiya'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onCommunity),
          )
        ),
        (
          'Announcements',
          _CreateFabItem(
            Icons.campaign_outlined,
            _t(ctx, 'Announcements', 'Matangazo'),
            _BrandScope.of(ctx).primary,
            () => _runShortcut(widget.onAnnouncements),
          )
        ),
      ];

  @override
  Widget build(BuildContext ctx) {
    final mq = MediaQuery.of(ctx);
    final activeColor = _BrandScope.of(ctx).primary;
    final items = <_NavItem>[
      _NavItem(
        FontAwesomeIcons.house,
        FontAwesomeIcons.house,
        _t(ctx, 'Home', 'Nyumbani'),
        null,
      ),
      _NavItem(
        FontAwesomeIcons.sitemap,
        FontAwesomeIcons.sitemap,
        _t(ctx, 'Directory', 'Orodha'),
        null,
      ),
      _NavItem(
        FontAwesomeIcons.solidMessage,
        FontAwesomeIcons.message,
        _t(ctx, 'Chat', 'Gumzo'),
        '3',
      ),
      _NavItem(
        FontAwesomeIcons.gear,
        FontAwesomeIcons.gear,
        _t(ctx, 'Settings', 'Mipangilio'),
        null,
      ),
    ];

    return SizedBox(
      height: 360 + mq.padding.bottom,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // (Full-screen frosted scrim is rendered by the parent page so it
          // covers the entire screen and closes on tap anywhere outside.)

          // Clean create menu — a grid panel that rises above the FAB.
          Positioned(
            left: _S.md,
            right: _S.md,
            bottom: _L.navHeight + _S.md + mq.padding.bottom + 40,
            child: _CreateMenuPanel(
              controller: _ac,
              expanded: _expanded,
              actions: _actions(ctx),
            ),
          ),

          // The nav bar itself
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                _S.md,
                0,
                _S.md,
                _S.md + mq.padding.bottom,
              ),
              child: ClipPath(
                clipper: const _NavBarNotchClipper(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
                  child: Container(
                    height: _L.navHeight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: _S.sm,
                      vertical: _S.sm,
                    ),
                    decoration: BoxDecoration(
                      color: (_isDark(ctx)
                              ? const Color(0xFF071318)
                              : Colors.white)
                          .withOpacity(_isDark(ctx) ? 0.55 : 0.82),
                      borderRadius: BorderRadius.circular(_R.lg),
                      border: Border.all(
                        color: _isDark(ctx)
                            ? Colors.white.withOpacity(0.10)
                            : Colors.black.withOpacity(0.05),
                        width: 0.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(
                            _isDark(ctx) ? 0.32 : 0.10,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _BottomNavItem2(
                          item: items[0],
                          active: widget.selectedIndex == 0,
                          activeColor: activeColor,
                          onTap: () => widget.onTap(0),
                        ),
                        _BottomNavItem2(
                          item: items[1],
                          active: widget.selectedIndex == 1,
                          activeColor: activeColor,
                          onTap: () => widget.onTap(1),
                        ),
                        const SizedBox(width: 76),
                        _BottomNavItem2(
                          item: items[2],
                          active: widget.selectedIndex == 2,
                          activeColor: activeColor,
                          onTap: () => widget.onTap(2),
                        ),
                        _BottomNavItem2(
                          item: items[3],
                          active: widget.selectedIndex == 3,
                          activeColor: activeColor,
                          onTap: widget.onSettings,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Center create button (plus rotates to cross)
          Positioned(
            bottom: _S.md + mq.padding.bottom + 34,
            child: _CreateNavButton(expanded: _expanded, onTap: _toggleCreate),
          ),
        ],
      ),
    );
  }
}

// Flat active nav item — colored icon + label only, no box/layer behind it.
class _BottomNavItem2 extends StatelessWidget {
  const _BottomNavItem2({
    required this.item,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final _NavItem item;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) {
    final inactiveColor = _cfMuted(ctx);
    final color = active ? activeColor : inactiveColor;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedScale(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  scale: active ? 1.12 : 1.0,
                  child: FaIcon(
                    active ? item.activeIcon : item.inactiveIcon,
                    size: 19,
                    color: color,
                  ),
                ),
                if (item.badge != null)
                  Positioned(
                    right: -10,
                    top: -6,
                    child: _TinyBadge(text: item.badge!),
                  ),
              ],
            ),
            const SizedBox(height: _S.xs + 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: GoogleFonts.inter(
                fontSize: _T.caption + 0.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: color,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // A small dot under the active item instead of a filled box.
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: active ? 5 : 0,
              height: active ? 5 : 0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? activeColor : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarNotchClipper extends CustomClipper<Path> {
  const _NavBarNotchClipper();

  @override
  Path getClip(Size size) {
    const corner = 30.0;
    const notchRadius = 43.0;
    final centerX = size.width / 2;
    final path = Path()
      ..moveTo(corner, 0)
      ..lineTo(centerX - notchRadius - 18, 0)
      ..cubicTo(
        centerX - notchRadius,
        0,
        centerX - notchRadius,
        notchRadius,
        centerX,
        notchRadius,
      )
      ..cubicTo(
        centerX + notchRadius,
        notchRadius,
        centerX + notchRadius,
        0,
        centerX + notchRadius + 18,
        0,
      )
      ..lineTo(size.width - corner, 0)
      ..quadraticBezierTo(size.width, 0, size.width, corner)
      ..lineTo(size.width, size.height - corner)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - corner,
        size.height,
      )
      ..lineTo(corner, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - corner)
      ..lineTo(0, corner)
      ..quadraticBezierTo(0, 0, corner, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _CreateNavButton extends StatelessWidget {
  const _CreateNavButton({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) {
    final primary = _BrandScope.of(ctx).primary;
    final secondary = _BrandScope.of(ctx).secondary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: expanded ? [secondary, primary] : [primary, secondary],
          ),
          border: Border.all(
            color: Colors.white.withOpacity(_isDark(ctx) ? 0.16 : 0.86),
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(_isDark(ctx) ? 0.40 : 0.32),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: AnimatedRotation(
          turns: expanded ? 0.375 : 0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutBack,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 34),
        ),
      ),
    );
  }
}

// Clean, modern create menu — a rounded panel with a labelled grid of
// shortcuts that scales/fades up from the FAB with a staggered reveal.
class _CreateMenuPanel extends StatelessWidget {
  const _CreateMenuPanel({
    required this.controller,
    required this.expanded,
    required this.actions,
  });

  final AnimationController controller;
  final bool expanded;
  final List<_CreateFabItem> actions;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    return IgnorePointer(
      ignoring: !expanded,
      child: AnimatedBuilder(
        animation: controller,
        builder: (ctx, child) {
          final v = Curves.easeOutCubic.transform(controller.value);
          return Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, (1 - v) * 24),
              child: Transform.scale(
                scale: 0.96 + v * 0.04,
                alignment: Alignment.bottomCenter,
                child: child,
              ),
            ),
          );
        },
        child: dark
            // Dark: no panel BackdropFilter — the page scrim already blurred
            // everything behind _BottomNav2. A second blur here blurs the
            // blurred scrim and kills the glass clarity. The translucent
            // gradient + border + shimmer sitting over the scrim IS the glass.
            ? ClipRRect(
                borderRadius: BorderRadius.circular(_R.lg),
                child: Container(
                  padding:
                      const EdgeInsets.fromLTRB(_S.lg, _S.lg, _S.lg, _S.lg),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.38, 1.0],
                      colors: [
                        Colors.white.withOpacity(0.10),
                        _BrandScope.of(ctx).primary.withOpacity(0.08),
                        _cfSurface(ctx).withOpacity(0.55),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(_R.lg),
                    border: Border.all(
                      color: Color.lerp(
                        Colors.white,
                        _BrandScope.of(ctx).primary,
                        0.35,
                      )!
                          .withOpacity(0.22),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.40),
                        blurRadius: 48,
                        offset: const Offset(0, 20),
                      ),
                      BoxShadow(
                        color: _BrandScope.of(ctx).primary.withOpacity(0.10),
                        blurRadius: 20,
                        offset: const Offset(0, -4),
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 1.0,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.white.withOpacity(0.30),
                                Colors.transparent,
                              ],
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(_R.lg),
                              topRight: Radius.circular(_R.lg),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _t(ctx, 'Quick create', 'Tengeneza haraka'),
                            style: GoogleFonts.inter(
                              fontSize: _T.caption,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: Colors.white.withOpacity(0.55),
                            ),
                          ),
                          const SizedBox(height: _S.md),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: actions.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: _S.lg,
                              crossAxisSpacing: _S.sm,
                              childAspectRatio: 0.82,
                            ),
                            itemBuilder: (ctx, i) {
                              // Staggered per-tile reveal.
                              final start = (i / actions.length) * 0.5;
                              final tileAnim = CurvedAnimation(
                                parent: controller,
                                curve: Interval(
                                  start,
                                  (start + 0.5).clamp(0.0, 1.0),
                                  curve: Curves.easeOutBack,
                                ),
                              );
                              return AnimatedBuilder(
                                animation: tileAnim,
                                builder: (ctx, child) => Opacity(
                                  opacity: tileAnim.value.clamp(0.0, 1.0),
                                  child: Transform.scale(
                                    scale: 0.6 +
                                        tileAnim.value.clamp(0.0, 1.0) * 0.4,
                                    child: child,
                                  ),
                                ),
                                child: _CreateMiniAction(item: actions[i]),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            // Light: keeps its own BackdropFilter — no scrim behind it in light
            // mode, so the panel needs its own blur for the frosted-solid feel.
            : ClipRRect(
                borderRadius: BorderRadius.circular(_R.lg),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding:
                        const EdgeInsets.fromLTRB(_S.lg, _S.lg, _S.lg, _S.lg),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(_R.lg),
                      border: Border.all(
                        color: _BrandScope.of(ctx).primary.withOpacity(0.20),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.13),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: _BrandScope.of(ctx).primary.withOpacity(0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                          spreadRadius: -4,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 1.5,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  _BrandScope.of(ctx).primary.withOpacity(0.18),
                                  Colors.transparent,
                                ],
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(_R.lg),
                                topRight: Radius.circular(_R.lg),
                              ),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _t(ctx, 'Quick create', 'Tengeneza haraka'),
                              style: GoogleFonts.inter(
                                fontSize: _T.caption,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: _cfMuted(ctx),
                              ),
                            ),
                            const SizedBox(height: _S.md),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: actions.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                mainAxisSpacing: _S.lg,
                                crossAxisSpacing: _S.sm,
                                childAspectRatio: 0.82,
                              ),
                              itemBuilder: (ctx, i) {
                                final start = (i / actions.length) * 0.5;
                                final tileAnim = CurvedAnimation(
                                  parent: controller,
                                  curve: Interval(
                                    start,
                                    (start + 0.5).clamp(0.0, 1.0),
                                    curve: Curves.easeOutBack,
                                  ),
                                );
                                return AnimatedBuilder(
                                  animation: tileAnim,
                                  builder: (ctx, child) => Opacity(
                                    opacity: tileAnim.value.clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale: 0.6 +
                                          tileAnim.value.clamp(0.0, 1.0) * 0.4,
                                      child: child,
                                    ),
                                  ),
                                  child: _CreateMiniAction(item: actions[i]),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _CreateMiniAction extends StatelessWidget {
  const _CreateMiniAction({required this.item});

  final _CreateFabItem item;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final primary = _BrandScope.of(ctx).primary;
    // In dark glass the standard _quickTileFill is too dim to read —
    // boost opacity so the well is clearly visible over the translucent panel.
    final wellFill =
        dark ? primary.withOpacity(0.28) : _quickTileFill(ctx, primary);
    final wellBorder =
        dark ? primary.withOpacity(0.40) : _quickTileBorder(ctx, primary);
    final labelColor = dark ? Colors.white.withOpacity(0.90) : _cfText(ctx);

    return GestureDetector(
      onTap: item.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: wellFill,
              borderRadius: BorderRadius.circular(_R.md),
              border: Border.all(
                color: wellBorder,
                width: 0.7,
              ),
            ),
            child: Center(
              child: Icon(
                item.icon,
                color: primary,
                size: 21,
              ),
            ),
          ),
          const SizedBox(height: _S.xs + 2),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: _T.caption - 0.5,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateFabItem {
  const _CreateFabItem(this.icon, this.label, this.color, this.onTap);

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({required this.text});
  final String text;

  @override
  Widget build(BuildContext ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
        decoration: BoxDecoration(
          color: _BrandScope.of(ctx).secondary,
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: _cfSurface(ctx), width: 1.5),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      );
}

class _LifecycleBanner extends StatelessWidget {
  const _LifecycleBanner._({
    required this.icon,
    required this.color,
    required this.bg,
    required this.border,
    required this.text,
    required this.textColor,
    this.actionLabel,
    this.onTap,
  });

  factory _LifecycleBanner.guest({VoidCallback? onTap}) => _LifecycleBanner._(
        icon: Icons.person_outline_rounded,
        color: _amber,
        bg: _amberBg,
        border: const Color(0xFFF3D392),
        textColor: const Color(0xFF6F4B00),
        text: 'Sign in or create an account to access all features.',
        actionLabel: 'Sign in',
        onTap: onTap,
      );

  factory _LifecycleBanner.joinChurch({VoidCallback? onTap}) =>
      _LifecycleBanner._(
        icon: Icons.church_rounded,
        color: _p,
        bg: _pBg,
        border: _pPale,
        textColor: _pDark,
        text: 'Join a church to unlock sermons, events, and community.',
        actionLabel: 'Join church',
        onTap: onTap,
      );

  factory _LifecycleBanner.unverified() => const _LifecycleBanner._(
        icon: Icons.hourglass_empty_rounded,
        color: _amber,
        bg: _amberBg,
        border: Color(0xFFF3D392),
        textColor: Color(0xFF6F4B00),
        text: 'Awaiting verification by church leadership.',
      );

  factory _LifecycleBanner.suspended() => const _LifecycleBanner._(
        icon: Icons.block_rounded,
        color: _red,
        bg: _redBg,
        border: Color(0xFFF5B7B1),
        textColor: Color(0xFF922B21),
        text: 'Your account is suspended. Contact your church administrator.',
      );

  final IconData icon;
  final Color color, bg, border, textColor;
  final String text;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_S.page, 0, _S.page, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: _S.lg, vertical: _S.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: border, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: _S.sm + 2),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: _T.label,
                  color: textColor,
                  height: 1.4,
                ),
              ),
            ),
            if (actionLabel != null && onTap != null) ...[
              const SizedBox(width: _S.sm),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _S.sm + 2,
                    vertical: _S.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(_R.sm),
                  ),
                  child: Text(
                    actionLabel!,
                    style: GoogleFonts.inter(
                      fontSize: _T.caption + 1,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 280.ms).slideY(begin: -0.08, end: 0);
  }
}

class _ProfileCompletionBanner extends StatelessWidget {
  const _ProfileCompletionBanner({required this.pct, required this.onTap});
  final int pct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) {
    final primary = _BrandScope.of(ctx).primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_S.page, 0, _S.page, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: _S.lg,
            vertical: _S.md,
          ),
          decoration: BoxDecoration(
            color: _quickTileFill(ctx, primary),
            borderRadius: BorderRadius.circular(_R.sm),
            border: Border.all(
              color: _quickTileBorder(ctx, primary),
              width: 0.7,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: pct / 100,
                      strokeWidth: 2.5,
                      backgroundColor: primary.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(primary),
                    ),
                    Text(
                      '$pct%',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: _S.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _t(ctx, 'Complete your profile', 'Kamilisha wasifu wako'),
                      style: GoogleFonts.inter(
                        fontSize: _T.body,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                    Text(
                      _t(
                        ctx,
                        'Add photo and bio to get full access.',
                        'Ongeza picha na maelezo.',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: _T.caption,
                        color: primary.withOpacity(0.72),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: primary.withOpacity(0.52),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrialBanner extends StatelessWidget {
  const _TrialBanner({required this.days});
  final int days;

  @override
  Widget build(BuildContext ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(_S.page, 0, _S.page, 0),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: _S.lg, vertical: _S.md),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFE8F5E9), _sBg]),
            borderRadius: BorderRadius.circular(_R.sm),
            border: Border.all(color: _sPale, width: 0.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.celebration_rounded, color: _s, size: 18),
              const SizedBox(width: _S.sm + 2),
              Expanded(
                child: Text(
                  _t(
                    ctx,
                    '$days days left in your free trial.',
                    'Siku $days zimebaki katika jaribio lako.',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: _T.label,
                    color: _sDark,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  CELEBRATION CAROUSEL
//  Photo-style row: avatar + "Name - Type". Shows count, supports swiping to
//  the next celebration, close dismisses the current card (advancing until the
//  last is dismissed), and "Send a blessing" is clickable text (no button).
// ─────────────────────────────────────────────────────────────────────────────
class _CelebrationCarousel extends StatefulWidget {
  const _CelebrationCarousel({required this.onClose, required this.onBless});
  final VoidCallback onClose; // dismisses the entire celebration strip
  final VoidCallback onBless;

  @override
  State<_CelebrationCarousel> createState() => _CelebrationCarouselState();
}

class _CelebrationCarouselState extends State<_CelebrationCarousel> {
  late final PageController _pc;
  late List<_CelebItem> _items;
  int _index = 0;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _items = List.of(_Sample.celebrations);
    _pc = PageController(viewportFraction: 1.0);
    _startAuto();
  }

  void _startAuto() async {
    while (!_disposed && _items.length > 1) {
      await Future.delayed(const Duration(seconds: 4));
      if (_disposed || !_pc.hasClients || _items.length <= 1) continue;
      final next = (_index + 1) % _items.length;
      _pc.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pc.dispose();
    super.dispose();
  }

  // A single close dismisses the entire celebration strip.
  void _closeAll() {
    HapticFeedback.lightImpact();
    _disposed = true;
    widget.onClose();
  }

  String _typeLabel(BuildContext ctx, _CelebItem c) =>
      _isSw(ctx) ? c.typeSw : c.typeEn;

  @override
  Widget build(BuildContext ctx) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final total = _items.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _S.page),
      child: Container(
        padding: const EdgeInsets.fromLTRB(_S.md, _S.sm + 2, _S.md, _S.md),
        decoration: BoxDecoration(
          color: _cfSurface(ctx),
          borderRadius: BorderRadius.circular(_R.lg),
          border: Border.all(
            color: _BrandScope.of(ctx).gold.withOpacity(0.22),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _BrandScope.of(
                ctx,
              ).gold.withOpacity(_isDark(ctx) ? 0.0 : 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header row INSIDE the card: label + count + single close.
            Row(
              children: [
                Text(
                  _t(ctx, 'Celebrations today', 'Sherehe leo'),
                  style: GoogleFonts.inter(
                    fontSize: _T.label,
                    fontWeight: FontWeight.w800,
                    color: _cfText(ctx),
                  ),
                ),
                const SizedBox(width: _S.xs + 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _S.xs + 2,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: _BrandScope.of(ctx).secondary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(_R.sm),
                    border: Border.all(
                      color: _BrandScope.of(ctx).secondary.withOpacity(0.30),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    '$total',
                    style: GoogleFonts.inter(
                      fontSize: _T.caption,
                      fontWeight: FontWeight.w900,
                      color: _BrandScope.of(ctx).secondary,
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: _closeAll,
                  borderRadius: BorderRadius.circular(_R.sm),
                  child: Padding(
                    padding: const EdgeInsets.all(_S.xs),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: _cfMuted(ctx),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: _S.sm),
            SizedBox(
              height: 60,
              child: PageView.builder(
                controller: _pc,
                itemCount: total,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (ctx, i) {
                  final c = _items[i];
                  return _CelebCard(
                    item: c,
                    typeLabel: _typeLabel(ctx, c),
                    onBless: widget.onBless,
                  );
                },
              ),
            ),
            if (total > 1) ...[
              const SizedBox(height: _S.sm + 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  total,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _index == i ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _index == i
                          ? _BrandScope.of(ctx).semanticColor
                          : _g300,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _CelebCard extends StatelessWidget {
  const _CelebCard({
    required this.item,
    required this.typeLabel,
    required this.onBless,
  });
  final _CelebItem item;
  final String typeLabel;
  final VoidCallback onBless;

  @override
  Widget build(BuildContext ctx) {
    final primary = _BrandScope.of(ctx).primary;
    final secondary = _BrandScope.of(ctx).secondary;
    return Row(
      children: [
        // Avatar with secondary-coloured border + badge.
        SizedBox(
          width: 46,
          height: 46,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // Secondary color for avatar ring.
                  border: Border.all(color: secondary, width: 1.5),
                ),
                child: ClipOval(
                  child: (item.avatarUrl != null)
                      ? CachedNetworkImage(
                          imageUrl: item.avatarUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => _CelebInitials(item: item),
                          errorWidget: (_, __, ___) =>
                              _CelebInitials(item: item),
                        )
                      : _CelebInitials(item: item),
                ),
              ),
              // Type badge — secondary fill, white icon.
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 19,
                  height: 19,
                  decoration: BoxDecoration(
                    color: secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: _cfSurface(ctx), width: 1.5),
                  ),
                  child: Icon(item.icon, size: 10, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: _S.sm + 2),
        // Name · Type label  +  "Send a blessing".
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: item.name,
                      style: GoogleFonts.inter(
                        fontSize: _T.body,
                        fontWeight: FontWeight.w800,
                        color: _cfText(ctx),
                      ),
                    ),
                    TextSpan(
                      // Type label uses secondary — matches badge + avatar ring.
                      text: '  ·  $typeLabel',
                      style: GoogleFonts.inter(
                        fontSize: _T.label,
                        fontWeight: FontWeight.w700,
                        color: secondary,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: onBless,
                child: Text(
                  _t(ctx, 'Send a blessing', 'Tuma baraka'),
                  style: GoogleFonts.inter(
                    fontSize: _T.label,
                    fontWeight: FontWeight.w700,
                    // "Send a blessing" uses primary — distinct CTA color.
                    color: primary,
                    decoration: TextDecoration.underline,
                    decorationColor: primary.withOpacity(0.5),
                    decorationThickness: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CelebInitials extends StatelessWidget {
  const _CelebInitials({required this.item});
  final _CelebItem item;
  @override
  Widget build(BuildContext ctx) {
    final secondary = _BrandScope.of(ctx).secondary;
    return Container(
      // Secondary-tinted background + secondary initials text.
      color: secondary.withOpacity(0.14),
      alignment: Alignment.center,
      child: Text(
        item.initials,
        style: GoogleFonts.inter(
          color: secondary,
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SECTION HEADER
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.action,
    this.actionIcon,
    this.onAction,
    this.hPad = _S.page,
  });
  final String title;
  final String? action;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final double hPad;

  @override
  Widget build(BuildContext ctx) => Padding(
        padding: EdgeInsets.symmetric(horizontal: hPad),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: _T.subhead + 1,
                  fontWeight: FontWeight.w800,
                  color: _cfText(ctx),
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (action != null)
              GestureDetector(
                onTap: onAction,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _S.sm + 2,
                    vertical: _S.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: _BrandScope.of(
                      ctx,
                    ).primary.withOpacity(_isDark(ctx) ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(_R.md),
                    border: Border.all(
                      color: _BrandScope.of(ctx).primary.withOpacity(0.22),
                      width: 0.7,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        actionIcon ?? Icons.arrow_forward_rounded,
                        size: 13,
                        color: _BrandScope.of(ctx).primary,
                      ),
                      const SizedBox(width: _S.xs),
                      Text(
                        action!,
                        style: GoogleFonts.inter(
                          fontSize: _T.label,
                          fontWeight: FontWeight.w700,
                          color: _BrandScope.of(ctx).primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  QUICK LINKS
// ─────────────────────────────────────────────────────────────────────────────
/// The module behind each quick link or create-menu item.
const _moduleOfLink = {
  'Evangelism': 'evangelism',
  'Library': 'library',
  'News': 'news',
  'Events': 'events',
  'Sermons': 'sermons',
  'Schedules': 'schedules',
  'Community': 'social_feed',
  'Announcements': 'announcements',
  'Celebrations': 'birthdays',
  'Directory': 'directory',
  'Attendance': 'attendance',
  'Quiz': 'quiz',
  'Giving': 'giving',
  'Prayer': 'prayer_requests',
};

class _QuickLinks extends StatelessWidget {
  const _QuickLinks({
    required this.selectedIndex,
    required this.onSelected,
    required this.onSeeAll,
    this.hidden = const {},
  });
  final Set<String> hidden;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onSeeAll;

  static const allActions = [
    _QLItem(Icons.volunteer_activism_outlined, 'Evangelism', _p),
    _QLItem(Icons.library_books_outlined, 'Library', _p),
    _QLItem(Icons.article_outlined, 'News', _p),
    _QLItem(Icons.event_available_outlined, 'Events', _p),
    _QLItem(Icons.menu_book_outlined, 'Sermons', _p),
    _QLItem(Icons.calendar_month_outlined, 'Schedules', _p),
    _QLItem(Icons.groups_outlined, 'Community', _p),
    _QLItem(Icons.campaign_outlined, 'Announcements', _p),
    _QLItem(Icons.celebration_outlined, 'Celebrations', _p),
    _QLItem(Icons.account_tree_outlined, 'Directory', _p),
    _QLItem(Icons.how_to_reg_outlined, 'Attendance', _p),
    _QLItem(Icons.quiz_outlined, 'Quiz', _p),
    _QLItem(Icons.volunteer_activism_outlined, 'Giving', _p),
    _QLItem(Icons.self_improvement_outlined, 'Prayer', _p),
  ];

  static List<_QLItem> visible(Set<String> hidden) => [
        for (final a in allActions)
          if (!hidden.contains(_moduleOfLink[a.label])) a,
      ];

  List<_QLItem> get priorityActions => visible(hidden).take(8).toList();

  @override
  Widget build(BuildContext ctx) => Column(
        children: [
          _SectionHeader(
            title: _t(ctx, 'Quick Links', 'Viungo vya Haraka'),
            action: _t(ctx, 'See all', 'Tazama yote'),
            actionIcon: Icons.apps_rounded,
            onAction: onSeeAll,
          ),
          const SizedBox(height: _S.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _S.page),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: _S.sm + 2,
                crossAxisSpacing: _S.sm + 2,
                childAspectRatio: 0.82,
              ),
              itemCount: priorityActions.length,
              itemBuilder: (ctx, i) {
                final item = priorityActions[i];
                final active = i == selectedIndex;
                return GestureDetector(
                  onTap: () => onSelected(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: active
                              ? _BrandScope.of(ctx).primary
                              : _BrandScope.of(ctx).primary.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(_R.md),
                          border: Border.all(
                            color: active
                                ? _BrandScope.of(ctx).primary
                                : _BrandScope.of(ctx).primary.withOpacity(0.18),
                            width: active ? 0 : 1,
                          ),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: _BrandScope.of(
                                      ctx,
                                    ).primary.withOpacity(0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          item.icon,
                          size: 22,
                          color: active
                              ? Colors.white
                              : _BrandScope.of(ctx).primary,
                        ),
                      ),
                      const SizedBox(height: _S.xs + 2),
                      Text(
                        _quickLabel(ctx, item.label),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: _T.caption + 0.5,
                          fontWeight: FontWeight.w700,
                          color: _cfText(ctx),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      );
}

class _AllLinksSheet extends StatelessWidget {
  const _AllLinksSheet({required this.items});
  final List<_QLItem> items;

  @override
  Widget build(BuildContext ctx) {
    final primary = _BrandScope.of(ctx).primary;
    return _GlassSheetPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: _S.md),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _BrandScope.of(ctx).primary.withOpacity(0.45),
                    _BrandScope.of(ctx).secondary.withOpacity(0.45),
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  _t(ctx, 'All Quick Links', 'Viungo Vyote'),
                  style: GoogleFonts.inter(
                    fontSize: _T.subhead + 1,
                    fontWeight: FontWeight.w800,
                    color: _cfText(ctx),
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(ctx).pop(),
                borderRadius: BorderRadius.circular(_R.sm),
                child: Padding(
                  padding: const EdgeInsets.all(_S.xs + 2),
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: _cfMuted(ctx),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: _S.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: _S.lg,
              crossAxisSpacing: _S.sm + 2,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (ctx, i) {
              final item = items[i];
              // Uniform primary across the whole grid.
              final tileColor = _BrandScope.of(ctx).primary;
              return GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _quickTileFill(ctx, tileColor),
                        borderRadius: BorderRadius.circular(_R.md),
                        border: Border.all(
                          color: _quickTileBorder(ctx, tileColor),
                          width: 0.7,
                        ),
                      ),
                      child: Icon(item.icon, size: 22, color: tileColor),
                    ),
                    const SizedBox(height: _S.xs + 2),
                    Text(
                      _quickLabel(ctx, item.label),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: _T.caption + 0.5,
                        fontWeight: FontWeight.w700,
                        color: _cfText(ctx),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WordOfDaySection extends StatefulWidget {
  const _WordOfDaySection({
    this.onSeeAll,
    this.onShare,
    this.churchName,
    this.churchLogoUrl,
  });
  final VoidCallback? onSeeAll;
  final ValueChanged<String>? onShare;
  final String? churchName, churchLogoUrl;

  @override
  State<_WordOfDaySection> createState() => _WordOfDaySectionState();
}

class _WordOfDaySectionState extends State<_WordOfDaySection>
    with SingleTickerProviderStateMixin {
  int _active = 0;
  int? _expanded;
  double _dragX = 0;
  bool _isSending = false;
  double _sendDir = 1;
  ScrollPosition? _scrollPosition;

  // Off-screen shareable card capture.
  final GlobalKey _shareKey = GlobalKey();
  _WodItem? _shareItem;
  bool _sharing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Track the enclosing scroll view so we can collapse an expanded card when
    // the user scrolls above or below the Word of the Day section.
    final next = Scrollable.maybeOf(context)?.position;
    if (identical(next, _scrollPosition)) return;
    _scrollPosition?.isScrollingNotifier.removeListener(_onScrollChanged);
    _scrollPosition = next;
    _scrollPosition?.isScrollingNotifier.addListener(_onScrollChanged);
  }

  void _onScrollChanged() {
    if (!mounted || _expanded == null) return;
    final scrolling = _scrollPosition?.isScrollingNotifier.value ?? false;
    if (scrolling) setState(() => _expanded = null);
  }

  @override
  void dispose() {
    _scrollPosition?.isScrollingNotifier.removeListener(_onScrollChanged);
    super.dispose();
  }

  void _advance(double dir) {
    setState(() {
      _isSending = true;
      _sendDir = dir;
      _dragX = 0;
    });
    Future.delayed(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      setState(() {
        _active = dir > 0
            ? (_active + 1) % _Sample.wod.length
            : (_active - 1 + _Sample.wod.length) % _Sample.wod.length;
        _isSending = false;
        _expanded = null;
      });
    });
  }

  // Opens the Word of the Day in a focused dialog with plenty of reading room
  // and a thumbnail strip to browse the other cards.
  void _openWodDialog(BuildContext ctx, int initialIndex) {
    HapticFeedback.lightImpact();
    showGeneralDialog(
      context: ctx,
      barrierDismissible: true,
      barrierLabel: 'Word of the Day',
      barrierColor: Colors.black.withOpacity(0.0),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (dialogCtx, anim, __, ___) {
        final curved = Curves.easeOutCubic.transform(anim.value);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16 * curved, sigmaY: 16 * curved),
          child: Container(
            color: Colors.black.withOpacity(0.42 * curved),
            child: Opacity(
              opacity: curved,
              child: Transform.scale(
                scale: 0.94 + 0.06 * curved,
                child: _WodDialog(
                  items: _Sample.wod,
                  initialIndex: initialIndex,
                  onShareIndex: (i) => _shareWod(_Sample.wod[i]),
                  onClose: () => Navigator.of(dialogCtx).pop(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Renders a clean, branded image of the Word of the Day off-screen, captures
  // it to a PNG, and opens the OS share sheet with the image + a text caption.
  // Works on WhatsApp, X, and Instagram (Stories/Feed accept the image).
  Future<void> _shareWod(_WodItem item) async {
    if (_sharing) return;
    HapticFeedback.lightImpact();

    final refs =
        item.verses.isNotEmpty ? '— ${item.verses.join(' · ')}\n\n' : '';
    final caption = '${item.message}\n\n"${item.content}"\n'
        '$refs${item.sender}, ${item.title}';

    // 1) Mount the off-screen shareable card for this item.
    setState(() {
      _shareItem = item;
      _sharing = true;
    });

    try {
      // Precache the church logo so it's painted before we capture.
      final logo = widget.churchLogoUrl;
      if (logo != null && logo.isNotEmpty) {
        try {
          await precacheImage(
            appImageProvider(logo),
            context,
          ).timeout(const Duration(seconds: 2));
        } catch (_) {
          /* fall through — fallback icon will render */
        }
      }

      // 2) Wait for the off-screen card to lay out and paint.
      await Future.delayed(const Duration(milliseconds: 120));
      await WidgetsBinding.instance.endOfFrame;

      final boundary = _shareKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary != null) {
        // 3) Capture at ~3x for crisp social-media resolution.
        final image = await boundary.toImage(pixelRatio: 3.0);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

        if (bytes != null) {
          final dir = await getTemporaryDirectory();
          final file = File(
            '${dir.path}/wod_${DateTime.now().millisecondsSinceEpoch}.png',
          );
          await file.writeAsBytes(bytes.buffer.asUint8List());

          // 4) Native share sheet with the image + caption.
          await Share.shareXFiles(
            [XFile(file.path)],
            text: caption,
            subject: item.message,
          );
        }
      } else {
        // Fallback to text if capture wasn't possible.
        await Share.share(caption, subject: item.message);
      }
    } catch (_) {
      await Share.share(caption, subject: item.message);
    } finally {
      // Notify host app, then tear down the off-screen card.
      widget.onShare?.call(caption);
      if (mounted) {
        setState(() {
          _shareItem = null;
          _sharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TapRegion(
          onTapOutside: (_) {
            if (_expanded != null) setState(() => _expanded = null);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: _t(ctx, 'Word of the Day', 'Neno la Siku'),
                action: _t(ctx, 'See all', 'Tazama yote'),
                actionIcon: Icons.open_in_full_rounded,
                onAction: widget.onSeeAll,
              ),
              const SizedBox(height: _S.lg),
              // The front card sizes to its own content (so a short verse has
              // no empty space and the action row hugs the bottom). The back
              // layers are painted behind it via a non-sized Stack child and
              // peek out a few px below — Clip.none lets that peek render.
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned.fill(child: _buildBackLayers()),
                  _buildFrontCard(),
                ],
              ),
              // Reserve room for the back layers peeking below the front card.
              SizedBox(height: _Sample.wod.length > 1 ? 30 : 0),
              const SizedBox(height: _S.sm + 2),
              _WodDots(active: _active, total: _Sample.wod.length),
            ],
          ),
        ),
        // Off-screen shareable card — mounted only while sharing, positioned
        // far off-screen so it paints (for capture) but is never visible.
        if (_shareItem != null)
          Positioned(
            left: -3000,
            top: 0,
            child: RepaintBoundary(
              key: _shareKey,
              child: _WodShareCard(
                item: _shareItem!,
                brand: _BrandScope.of(ctx),
                churchName: widget.churchName,
                churchLogoUrl: widget.churchLogoUrl,
              ),
            ),
          ),
      ],
    );
  }

  // Front card: in normal flow, wraps its content. Carries the swipe gesture.
  Widget _buildFrontCard() {
    final index = _active % _Sample.wod.length;
    final sendX = _isSending ? _sendDir * 300 : _dragX;
    final sendY = _isSending ? 36.0 : 0.0;
    final rot = sendX / 1100;

    Widget card = Padding(
      padding: const EdgeInsets.fromLTRB(_S.page, _S.xs, _S.page + 22, 0),
      child: _WodCard(
        item: _Sample.wod[index],
        isTop: true,
        expanded: _expanded == index,
        position: '${index + 1}/${_Sample.wod.length}',
        showPosition: _Sample.wod.length > 1,
        churchName: widget.churchName,
        onReadMore: () =>
            setState(() => _expanded = _expanded == index ? null : index),
        onOpen: () => _openWodDialog(context, index),
        onShare: () => _shareWod(_Sample.wod[index]),
      ),
    );

    card = GestureDetector(
      onHorizontalDragUpdate: (d) => setState(() => _dragX += d.delta.dx),
      onHorizontalDragEnd: (_) {
        if (_dragX.abs() > 55) {
          HapticFeedback.lightImpact();
          _advance(_dragX > 0 ? 1 : -1);
        } else {
          setState(() => _dragX = 0);
        }
      },
      child: card,
    );

    return Transform.translate(
      offset: Offset(sendX, sendY),
      child: Transform.rotate(angle: rot, child: card),
    );
  }

  // Back layers: simplified stacked sheets peeking out behind the front card.
  // Only as many layers as there are *additional* cards (capped at 3), so a
  // single card shows no stack and two cards show just one layer behind.
  Widget _buildBackLayers() {
    final total = _Sample.wod.length;
    final layerCount = (total - 1).clamp(0, 3);
    if (layerCount == 0) return const SizedBox.shrink();
    final depths = List.generate(layerCount, (i) => layerCount - i);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: depths.map((depth) {
        final index = (_active + depth) % total;
        final opacity = depth == 1
            ? 0.94
            : depth == 2
                ? 0.88
                : 0.78;
        const peekY = 9.0;
        const peekX = 7.0;
        // Back layers match the front card's width but are nudged DOWN and to
        // the RIGHT, so each peeks out along the bottom and the right edge as a
        // clean corner stack. The front card reserves a right-side strip so the
        // deepest layer still keeps a comfortable margin from the screen edge.
        return Positioned(
          top: _S.xs + (depth * peekY),
          left: _S.page + (depth * peekX),
          right: (_S.page + 22) - (depth * peekX),
          bottom: -(depth * peekY),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: opacity,
            child: _WodCard(
              item: _Sample.wod[index],
              isTop: false,
              depth: depth,
              expanded: false,
              onReadMore: () {},
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Page dots for the Word of the Day stack. For a handful of cards it shows one
// dot each; once there are many it caps the visible dots to a sliding window
// (so the row never overflows) and adds a "current / total" counter.
class _WodDots extends StatelessWidget {
  const _WodDots({required this.active, required this.total});
  final int active, total;

  static const int _maxDots = 7;

  @override
  Widget build(BuildContext ctx) {
    if (total <= 1) return const SizedBox(height: 7);

    if (total <= _maxDots) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          total,
          (i) => _dot(ctx, i == active, edge: false),
        ),
      );
    }

    // Many cards: show a sliding window of dots centered on the active one,
    // with shrunken edge dots to hint there's more, plus a counter.
    final half = _maxDots ~/ 2;
    var start = active - half;
    if (start < 0) start = 0;
    if (start > total - _maxDots) start = total - _maxDots;
    final end = start + _maxDots;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_maxDots, (k) {
            final i = start + k;
            // Shrink the outermost dots when more cards exist beyond the window.
            final isLeftEdge = k == 0 && start > 0;
            final isRightEdge = k == _maxDots - 1 && end < total;
            return _dot(ctx, i == active, edge: isLeftEdge || isRightEdge);
          }),
        ),
        const SizedBox(height: _S.xs),
        Text(
          '${active + 1} / $total',
          style: GoogleFonts.inter(
            fontSize: _T.caption,
            fontWeight: FontWeight.w700,
            color: _cfMuted(ctx),
          ),
        ),
      ],
    );
  }

  Widget _dot(BuildContext ctx, bool isActive, {required bool edge}) =>
      AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: isActive ? 20 : (edge ? 4 : 7),
        height: edge && !isActive ? 4 : 7,
        decoration: BoxDecoration(
          color: isActive ? _BrandScope.of(ctx).semanticColor : _g300,
          borderRadius: BorderRadius.circular(8),
        ),
      );
}

class _GradientCardBackdrop extends StatelessWidget {
  const _GradientCardBackdrop({
    required this.gStart,
    required this.gEnd,
    required this.accent,
  });
  final Color gStart, gEnd, accent;

  @override
  Widget build(BuildContext ctx) {
    return Positioned.fill(
      child: Stack(
        children: [
          // Base directional sheen top→bottom
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.08),
                    Colors.transparent,
                    Colors.black.withOpacity(0.18),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          // Right-edge accent wash so the right side is fully covered — no
          // narrow flat band along the trailing edge.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    accent.withOpacity(0.22),
                    gEnd.withOpacity(0.42),
                  ],
                  stops: const [0.0, 0.55, 0.82, 1.0],
                ),
              ),
            ),
          ),
          // Big radial glow anchored to the right that fills the top-right void
          Positioned(
            right: -60,
            top: -50,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [accent.withOpacity(0.30), accent.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          // Large lower-left arc that grounds the bottom of the card
          Positioned(
            left: -70,
            bottom: -90,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [gEnd.withOpacity(0.55), gEnd.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          // Faint concentric rings sweeping across the card for texture
          Positioned(
            right: -120,
            bottom: -120,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.06),
                  width: 28,
                ),
              ),
            ),
          ),
          Positioned(
            right: -40,
            top: 40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.05),
                  width: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WodCard extends StatelessWidget {
  const _WodCard({
    required this.item,
    required this.isTop,
    required this.expanded,
    required this.onReadMore,
    this.depth = 0,
    this.position = '',
    this.showPosition = false,
    this.onOpen,
    this.onShare,
    this.churchName,
  });
  final _WodItem item;
  final bool isTop, expanded;
  final int depth;
  final String position;
  final bool showPosition;
  final VoidCallback onReadMore;
  final VoidCallback? onOpen, onShare;
  final String? churchName;

  String _short(String s) {
    const limit = 88;
    if (s.length <= limit) return s;
    final t = s.substring(0, limit).trimRight();
    final sp = t.lastIndexOf(' ');
    return '${sp > 0 ? t.substring(0, sp) : t}...';
  }

  @override
  Widget build(BuildContext ctx) {
    final brand = _BrandScope.of(ctx);
    final hasBrand = brand.primary != _p || brand.secondary != _s;
    final Color gStart = (isTop && hasBrand) ? brand.primary : item.gradStart;
    final Color gEnd = (isTop && hasBrand) ? brand.secondary : item.gradEnd;
    final Color accent = (isTop && hasBrand) ? brand.tertiary : item.accent;

    if (!isTop) {
      final dark = _isDark(ctx);

      if (dark) {
        // Dark mode already reads well: dark sheets with bright edges.
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [gStart.withOpacity(0.76), gEnd.withOpacity(0.74)],
            ),
            borderRadius: BorderRadius.circular(_R.md),
            border: Border.all(
              color: Colors.white.withOpacity(0.28),
              width: 1.35,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.40),
                blurRadius: 7,
                spreadRadius: -2,
                offset: const Offset(-7, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.16),
                blurRadius: 1.5,
                offset: const Offset(-2, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              _GradientCardBackdrop(gStart: gStart, gEnd: gEnd, accent: accent),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.white.withOpacity(0.08),
                      width: 0.7,
                    ),
                    borderRadius: BorderRadius.circular(_R.md),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Light mode: instead of dark sheets that blend together, each deeper
      // layer is a progressively LIGHTER tint of the brand colour (lerped
      // toward the page surface). That makes the stack read as distinct sheets
      // of paper, lightest at the back, with a crisp white top edge and a soft
      // grey shadow for separation.
      final lift = (0.34 + depth * 0.16).clamp(0.0, 0.82);
      final faceTop = Color.lerp(gStart, Colors.white, lift)!;
      final faceBottom = Color.lerp(gEnd, Colors.white, lift)!;
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [faceTop, faceBottom],
          ),
          borderRadius: BorderRadius.circular(_R.md),
          border: Border.all(color: Colors.white.withOpacity(0.9), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 8,
              spreadRadius: -1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Subtle top sheen so the layer isn't flat.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withOpacity(0.5), Colors.transparent],
                    stops: const [0.0, 0.4],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gStart, gEnd],
        ),
        borderRadius: BorderRadius.circular(_R.md),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.16), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: gStart.withOpacity(0.45),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: gEnd.withOpacity(0.20),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Full-bleed decorative backdrop — no large empty space.
          _GradientCardBackdrop(gStart: gStart, gEnd: gEnd, accent: accent),
          Padding(
            padding: const EdgeInsets.fromLTRB(_S.lg, _S.lg, _S.lg, _S.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withOpacity(0.55),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: item.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: accent.withOpacity(0.2)),
                          errorWidget: (_, __, ___) => Container(
                            color: accent.withOpacity(0.2),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white54,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: _S.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item.sender,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: _T.body,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: _S.xs),
                              const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: _T.caption,
                              color: Colors.white.withOpacity(0.58),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _LevelBadge(level: item.scope, dark: true),
                  ],
                ),
                const SizedBox(height: _S.lg),
                _VerseChips(verses: item.verses, accent: accent),
                const SizedBox(height: _S.sm),
                Text(
                  item.message,
                  style: GoogleFonts.inter(
                    fontSize: _T.subhead + 1,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.22,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: _S.sm),
                AnimatedCrossFade(
                  firstChild: GestureDetector(
                    onTap: onReadMore,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _short(item.content),
                            style: GoogleFonts.inter(
                              fontSize: _T.label,
                              color: Colors.white.withOpacity(0.74),
                              height: 1.45,
                            ),
                          ),
                          const TextSpan(text: ' '),
                          TextSpan(
                            text: _t(ctx, 'Read more', 'Soma zaidi'),
                            style: GoogleFonts.inter(
                              fontSize: _T.label,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Expanded body opens to a fixed range of lines; beyond
                      // that the user scrolls within the card to read more.
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: _T.label * 1.45 * 6,
                        ),
                        child: Scrollbar(
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(right: _S.sm),
                            child: Text(
                              item.content,
                              style: GoogleFonts.inter(
                                fontSize: _T.label,
                                color: Colors.white.withOpacity(0.82),
                                height: 1.45,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: _S.xs + 2),
                      GestureDetector(
                        onTap: onReadMore,
                        child: Text(
                          _t(ctx, 'Show less', 'Funga'),
                          style: GoogleFonts.inter(
                            fontSize: _T.label,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  crossFadeState: expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 220),
                  sizeCurve: Curves.easeOutCubic,
                ),
                const SizedBox(height: _S.md),
                Row(
                  children: [
                    _WodPill(
                      icon: Icons.visibility_rounded,
                      label: item.views,
                      accent: accent,
                    ),
                    const Spacer(),
                    if (showPosition)
                      Text(
                        position,
                        style: GoogleFonts.inter(
                          fontSize: _T.label,
                          fontWeight: FontWeight.w800,
                          color: Colors.white.withOpacity(0.85),
                          letterSpacing: 0.4,
                        ),
                      ),
                    const Spacer(),
                    if (onOpen != null) ...[
                      _WodBtn(icon: Icons.open_in_full_rounded, onTap: onOpen!),
                      const SizedBox(width: _S.xs + 2),
                    ],
                    if (onShare != null)
                      _WodBtn(icon: Icons.share_outlined, onTap: onShare!),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WodPill extends StatelessWidget {
  const _WodPill({
    required this.icon,
    required this.label,
    required this.accent,
  });
  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext ctx) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: _S.sm, vertical: _S.xs + 1),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: accent),
            const SizedBox(width: _S.xs),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: _T.caption + 0.5,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      );
}

class _WodBtn extends StatelessWidget {
  const _WodBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.13),
            borderRadius: BorderRadius.circular(_R.sm),
            border:
                Border.all(color: Colors.white.withOpacity(0.14), width: 0.5),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      );
}

// Scripture references shown as small chips/tags (supports one or many).
class _VerseChips extends StatelessWidget {
  const _VerseChips({
    required this.verses,
    required this.accent,
    this.compact = false,
  });
  final List<String> verses;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext ctx) {
    if (verses.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: _S.xs + 2,
      runSpacing: _S.xs,
      children: verses
          .map(
            (v) => Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : _S.sm,
                vertical: compact ? 2 : 3,
              ),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.16),
                borderRadius: BorderRadius.circular(_R.sm),
                border: Border.all(color: accent.withOpacity(0.45), width: 0.7),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: compact ? 9 : 11,
                    color: accent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    v,
                    style: GoogleFonts.inter(
                      fontSize: compact ? 9.5 : _T.caption,
                      fontWeight: FontWeight.w700,
                      color: accent,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// Focused reading dialog for the Word of the Day. Shows the full message with
// generous room to read (scrolls if long), a share action, a close button, and
// a horizontal thumbnail strip so the user can browse and switch to any other
// Word of the Day card.
class _WodDialog extends StatefulWidget {
  const _WodDialog({
    required this.items,
    required this.initialIndex,
    required this.onShareIndex,
    required this.onClose,
  });
  final List<_WodItem> items;
  final int initialIndex;
  final ValueChanged<int> onShareIndex;
  final VoidCallback onClose;

  @override
  State<_WodDialog> createState() => _WodDialogState();
}

class _WodDialogState extends State<_WodDialog> {
  late int _i = widget.initialIndex;

  @override
  Widget build(BuildContext ctx) {
    final mq = MediaQuery.of(ctx);
    final brand = _BrandScope.of(ctx);
    final hasBrand = brand.primary != _p || brand.secondary != _s;
    final item = widget.items[_i];
    final gStart = hasBrand ? brand.primary : item.gradStart;
    final gEnd = hasBrand ? brand.secondary : item.gradEnd;
    final accent = hasBrand ? brand.tertiary : item.accent;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _S.lg,
          vertical: _S.xxl + mq.padding.top,
        ),
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 460,
              maxHeight: mq.size.height * 0.82,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [gStart, gEnd],
                      ),
                      borderRadius: BorderRadius.circular(_R.lg),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 40,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        _GradientCardBackdrop(
                          gStart: gStart,
                          gEnd: gEnd,
                          accent: accent,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(_S.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Sender row
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: accent.withOpacity(0.55),
                                        width: 2,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: item.imageUrl,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => Container(
                                          color: accent.withOpacity(0.2),
                                          child: const Icon(
                                            Icons.person,
                                            color: Colors.white54,
                                            size: 22,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: _S.sm + 2),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item.sender,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.inter(
                                                  fontSize: _T.subhead,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: _S.xs),
                                            const Icon(
                                              Icons.verified_rounded,
                                              size: 14,
                                              color: Colors.white70,
                                            ),
                                          ],
                                        ),
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: _T.label,
                                            color: Colors.white.withOpacity(
                                              0.62,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: _S.xs + 2),
                                        _LevelBadge(
                                          level: item.scope,
                                          dark: true,
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: widget.onClose,
                                    borderRadius: BorderRadius.circular(_R.sm),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.14),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: _S.lg),
                              // Scripture chips (scripture may be absent).
                              _VerseChips(verses: item.verses, accent: accent),
                              const SizedBox(height: _S.md),
                              Text(
                                item.message,
                                style: GoogleFonts.inter(
                                  fontSize: _T.title,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.25,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: _S.md),
                              // Full content with generous reading room (scrolls).
                              Flexible(
                                child: Scrollbar(
                                  thumbVisibility: true,
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    padding: const EdgeInsets.only(
                                      right: _S.sm,
                                    ),
                                    child: Text(
                                      item.content,
                                      style: GoogleFonts.inter(
                                        fontSize: _T.body,
                                        color: Colors.white.withOpacity(0.88),
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: _S.lg),
                              // Share action.
                              SizedBox(
                                width: double.infinity,
                                child: GestureDetector(
                                  onTap: () => widget.onShareIndex(_i),
                                  child: Container(
                                    height: 46,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(
                                        _R.sm,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.share_rounded,
                                          size: 18,
                                          color: gStart,
                                        ),
                                        const SizedBox(width: _S.sm),
                                        Text(
                                          _t(ctx, 'Share', 'Shiriki'),
                                          style: GoogleFonts.inter(
                                            fontSize: _T.body,
                                            fontWeight: FontWeight.w800,
                                            color: gStart,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Independent browse strip — sits BELOW the card, not inside it.
                if (widget.items.length > 1) ...[
                  const SizedBox(height: _S.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _S.xs),
                    child: Row(
                      children: [
                        Text(
                          _t(ctx, 'More words', 'Maneno zaidi'),
                          style: GoogleFonts.inter(
                            fontSize: _T.label,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_i + 1}/${widget.items.length}',
                          style: GoogleFonts.inter(
                            fontSize: _T.caption,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: _S.sm),
                  SizedBox(
                    height: 70,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: widget.items.length,
                      separatorBuilder: (_, __) => const SizedBox(width: _S.sm),
                      itemBuilder: (_, i) => _WodThumb(
                        item: widget.items[i],
                        active: i == _i,
                        onTap: () => setState(() => _i = i),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A thumbnail chip in the dialog's browse strip.
class _WodThumb extends StatelessWidget {
  const _WodThumb({
    required this.item,
    required this.active,
    required this.onTap,
  });
  final _WodItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) {
    final brand = _BrandScope.of(ctx);
    final hasBrand = brand.primary != _p || brand.secondary != _s;
    final gStart = hasBrand ? brand.primary : item.gradStart;
    final gEnd = hasBrand ? brand.secondary : item.gradEnd;
    final accent = hasBrand ? brand.tertiary : item.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 116,
        padding: const EdgeInsets.all(_S.sm),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gStart, gEnd],
          ),
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(
            color: active ? Colors.white : Colors.white.withOpacity(0.18),
            width: active ? 2 : 0.7,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              item.verses.isNotEmpty ? item.verses.first : item.scope,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: accent,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Clean, branded card rendered off-screen and captured to a PNG for sharing.
// Intentionally has NO view count and NO share/close buttons — just the verse,
// message, reflection, author, and an app footer. Uses an initials avatar so
// capture never waits on a network image. Fixed square-ish size reads well on
// WhatsApp, X and Instagram.
class _WodShareCard extends StatelessWidget {
  const _WodShareCard({
    required this.item,
    required this.brand,
    this.churchName,
    this.churchLogoUrl,
  });
  final _WodItem item;
  final _Brand brand;
  final String? churchName, churchLogoUrl;

  @override
  Widget build(BuildContext ctx) {
    final hasBrand = brand.primary != _p || brand.secondary != _s;
    final gStart = hasBrand ? brand.primary : item.gradStart;
    final gEnd = hasBrand ? brand.secondary : item.gradEnd;
    final accent = hasBrand ? brand.tertiary : item.accent;

    final parts =
        item.sender.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final initials = parts.isEmpty
        ? '?'
        : parts.length == 1
            ? parts.first.substring(0, 1).toUpperCase()
            : '${parts.first[0]}${parts.last[0]}'.toUpperCase();

    return Container(
      width: 360,
      height: 446,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gStart, gEnd],
        ),
      ),
      child: Stack(
        children: [
          _GradientCardBackdrop(gStart: gStart, gEnd: gEnd, accent: accent),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // "WORD OF THE DAY" label.
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 3,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'WORD OF THE DAY',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: accent,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.16),
                        border: Border.all(
                          color: accent.withOpacity(0.7),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        initials,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item.sender,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: Colors.white.withOpacity(0.62),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _VerseChips(verses: item.verses, accent: accent, compact: true),
                const SizedBox(height: 8),
                Text(
                  item.message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.22,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    item.content,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.86),
                      height: 1.5,
                    ),
                  ),
                ),
                // Footer: church logo + domain acronym + app name.
                Container(height: 0.7, color: Colors.white.withOpacity(0.16)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Church logo (or a church-icon fallback).
                    Container(
                      width: 28,
                      height: 28,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.30),
                          width: 0.7,
                        ),
                      ),
                      child:
                          (churchLogoUrl != null && churchLogoUrl!.isNotEmpty)
                              ? AppImage(
                                  churchLogoUrl!,
                                  fit: BoxFit.contain,
                                  errorWidget: (_) => const Icon(
                                    Icons.church_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.church_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                    ),
                    const SizedBox(width: 9),
                    // Church domain acronym — e.g. KLPT, EAGT
                    if (churchName != null && churchName!.isNotEmpty) ...[
                      Text(
                        churchName!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.40),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      _levelLabel(ctx, item.scope),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.72),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'ChurchFleva',
                      style: GoogleFonts.inter(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.5),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SermonsSection extends StatelessWidget {
  const _SermonsSection({
    required this.safeL,
    required this.safeR,
    this.onSeeAll,
    this.onSermonTap,
  });
  final double safeL, safeR;
  final VoidCallback? onSeeAll;
  final ValueChanged<String>? onSermonTap;

  @override
  Widget build(BuildContext ctx) => Column(
        children: [
          _SectionHeader(
            title: _t(ctx, 'Latest Sermons', 'Mahubiri Mapya'),
            action: _t(ctx, 'See all', 'Tazama yote'),
            onAction: onSeeAll,
          ),
          const SizedBox(height: _S.md),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                _S.page + safeL,
                0,
                _S.page + safeR,
                _S.lg,
              ),
              itemCount: _Sample.sermons.length,
              separatorBuilder: (_, __) => const SizedBox(width: _S.md),
              itemBuilder: (ctx, i) {
                final s = _Sample.sermons[i];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onSermonTap?.call(s.id);
                  },
                  child: (s.style == _SermonStyle.photo && s.coverUrl != null)
                      ? _SermonPhotoCard(s: s)
                      : _SermonNoPhotoCard(s: s),
                );
              },
            ),
          ),
        ],
      );
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level, required this.dark});
  final String level;
  final bool dark;

  // Semantic color drives level badges on plain (non-photo) cards.
  static Color _dot(BuildContext ctx) => _BrandScope.of(ctx).semanticColor;

  @override
  Widget build(BuildContext ctx) {
    final dot = _LevelBadge._dot(ctx);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _S.xs + 2, vertical: 2),
      decoration: BoxDecoration(
        color: dark ? Colors.white.withOpacity(0.14) : dot.withOpacity(0.12),
        borderRadius: BorderRadius.circular(_R.sm - 2),
        border: Border.all(
          color: dark ? Colors.white.withOpacity(0.18) : dot.withOpacity(0.35),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
          ),
          const SizedBox(width: 4),
          Text(
            _levelLabel(ctx, level),
            style: GoogleFonts.inter(
              fontSize: _T.caption - 0.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color:
                  dark ? Colors.white.withOpacity(0.88) : dot.withOpacity(0.90),
            ),
          ),
        ],
      ),
    );
  }
}

class _SermonPhotoCard extends StatelessWidget {
  const _SermonPhotoCard({required this.s});
  final _SermonData s;

  @override
  Widget build(BuildContext ctx) => Container(
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_R.md),
          boxShadow: [
            BoxShadow(
              color: s.gradStart.withOpacity(0.22),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: s.coverUrl!,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  Container(color: s.gradStart.withOpacity(0.3)),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.04),
                    Colors.black.withOpacity(0.20),
                    Colors.black.withOpacity(0.68),
                    Colors.black.withOpacity(0.90),
                  ],
                  stops: const [0.0, 0.38, 0.68, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(_S.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.65),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: s.avatarUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: _S.xs + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    s.speaker,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: _T.label,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withOpacity(0.90),
                                    ),
                                  ),
                                ),
                                if (s.verified) ...[
                                  const SizedBox(width: _S.xs),
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 12,
                                    color: Colors.white.withOpacity(0.75),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              s.speakerTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: _T.caption,
                                color: Colors.white.withOpacity(0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Off-white title — same font size as no-photo card
                  Text(
                    s.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: _T.subhead,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFF0F4F8),
                      height: 1.22,
                    ),
                  ),
                  const Spacer(),
                  // Stats row: views · timeAgo · level
                  Row(
                    children: [
                      _SermonPill(
                        icon: Icons.visibility_rounded,
                        label: s.viewCount,
                      ),
                      const Spacer(),
                      Text(
                        s.timeAgo,
                        style: GoogleFonts.inter(
                          fontSize: _T.caption,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.70),
                        ),
                      ),
                      const Spacer(),
                      _LevelBadge(level: s.level, dark: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SermonNoPhotoCard extends StatelessWidget {
  const _SermonNoPhotoCard({required this.s});
  final _SermonData s;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final brand = _BrandScope.of(ctx);
    final Color accent = brand.primary;
    final Color strip = brand.secondary;
    // Same background approach as EventPlainCard:
    // white surface card + neutral border + secondary accent strip at top.
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: _cfSurface(ctx),
        borderRadius: BorderRadius.circular(_R.md),
        border: Border.all(color: _cfLine(ctx), width: 0.5),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Secondary accent strip at top — card surface stays _cfSurface,
          // matching announcements & community pulse.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [strip, strip.withOpacity(0.45)],
                ),
              ),
            ),
          ),
          // Content — sermon arrangement: speaker top, title centered, stats bottom
          Padding(
            padding: const EdgeInsets.fromLTRB(_S.md, _S.md + 3, _S.md, _S.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Speaker row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withOpacity(dark ? 0.20 : 0.10),
                        border: Border.all(
                          color: accent.withOpacity(0.30),
                          width: 1,
                        ),
                      ),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: s.avatarUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            alignment: Alignment.center,
                            child: Text(
                              s.speaker
                                  .split(' ')
                                  .take(2)
                                  .map((w) => w[0])
                                  .join(),
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Icon(
                            Icons.person_rounded,
                            color: accent,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: _S.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  s.speaker,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: _T.body,
                                    fontWeight: FontWeight.w800,
                                    color: _cfText(ctx),
                                  ),
                                ),
                              ),
                              if (s.verified) ...[
                                const SizedBox(width: _S.xs),
                                Icon(
                                  Icons.verified_rounded,
                                  size: 12,
                                  color: _BrandScope.of(ctx).secondary,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            s.speakerTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: _T.caption,
                              color: _cfMuted(ctx),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Title centered between speaker and stats
                const Spacer(),
                Text(
                  s.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: _T.subhead,
                    fontWeight: FontWeight.w900,
                    color: _isDark(ctx)
                        ? const Color(0xFFD8E4EC)
                        : const Color(0xFF1C2B36),
                    height: 1.22,
                  ),
                ),
                const Spacer(),
                // Stats row — views · timeAgo · level spread across full width
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _S.xs + 2,
                        vertical: _S.xs,
                      ),
                      decoration: BoxDecoration(
                        // Neutral off-white (light) / off-black (dark) — not branded.
                        color: _isDark(ctx)
                            ? Colors.white.withOpacity(0.07)
                            : const Color(0xFFF0F4F5),
                        borderRadius: BorderRadius.circular(_R.md),
                        border: Border.all(
                          color: _isDark(ctx)
                              ? Colors.white.withOpacity(0.12)
                              : const Color(0xFFE2E8EA),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 11,
                            color: _isDark(ctx)
                                ? const Color(0xFF8A99A6)
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: _S.xs),
                          Text(
                            s.viewCount,
                            style: GoogleFonts.inter(
                              fontSize: _T.caption,
                              fontWeight: FontWeight.w700,
                              color: _isDark(ctx)
                                  ? const Color(0xFF9DABB6)
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      s.timeAgo,
                      style: GoogleFonts.inter(
                        fontSize: _T.caption,
                        fontWeight: FontWeight.w600,
                        color: _cfMuted(ctx),
                      ),
                    ),
                    const Spacer(),
                    _LevelBadge(level: s.level, dark: false),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SermonPill extends StatelessWidget {
  const _SermonPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext ctx) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: _S.xs + 2, vertical: _S.xs),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.28),
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: Colors.white.withOpacity(0.80)),
            const SizedBox(width: _S.xs),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: _T.caption,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  EVENTS
// ─────────────────────────────────────────────────────────────────────────────
class _EventsSection extends StatefulWidget {
  const _EventsSection({
    required this.safeL,
    required this.safeR,
    required this.responses,
    required this.onRespond,
    this.onSeeAll,
    this.onEventTap,
  });
  final double safeL, safeR;
  final Map<String, _RsvpStatus> responses;
  final void Function(String id, _RsvpStatus status) onRespond;
  final VoidCallback? onSeeAll;
  final ValueChanged<String>? onEventTap;

  @override
  State<_EventsSection> createState() => _EventsSectionState();
}

class _EventsSectionState extends State<_EventsSection> {
  final _ctrl = ScrollController();
  int _idx = 0;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _active = false;
    _ctrl.dispose();
    super.dispose();
  }

  void _startAutoScroll() async {
    while (_active) {
      await Future.delayed(const Duration(seconds: 4));
      if (!_active || !mounted || !_ctrl.hasClients) continue;
      _idx = (_idx + 1) % _Sample.events.length;
      _ctrl.animateTo(
        _idx * 312.0,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext ctx) => Column(
        children: [
          _SectionHeader(
            title: _t(ctx, 'Events', 'Matukio'),
            action: _t(ctx, 'See all', 'Tazama yote'),
            onAction: widget.onSeeAll,
          ),
          const SizedBox(height: _S.md),
          SizedBox(
            height: 190,
            child: ListView.separated(
              controller: _ctrl,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                _S.page + widget.safeL,
                0,
                _S.page + widget.safeR,
                0,
              ),
              itemCount: _Sample.events.length,
              separatorBuilder: (_, __) => const SizedBox(width: _S.md),
              itemBuilder: (ctx, i) {
                final e = _Sample.events[i];
                final status = widget.responses[e.id] ?? _RsvpStatus.none;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    widget.onEventTap?.call(e.id);
                  },
                  child: e.imageUrl != null
                      ? _EventPhotoCard(
                          e: e,
                          status: status,
                          onRespond: () => _openRespond(ctx, e, status),
                        )
                      : _EventPlainCard(
                          e: e,
                          status: status,
                          onRespond: () => _openRespond(ctx, e, status),
                        ),
                );
              },
            ),
          ),
        ],
      );

  void _openRespond(BuildContext ctx, _EvData e, _RsvpStatus current) {
    HapticFeedback.lightImpact();
    _showBlurredSheet(
      context: ctx,
      builder: (_) => _RsvpSheet(
        event: e,
        current: current,
        onPick: (s) {
          Navigator.pop(ctx);
          widget.onRespond(e.id, s == current ? _RsvpStatus.none : s);
        },
      ),
    );
  }
}

class _RsvpInfo {
  const _RsvpInfo(this.label, this.labelSw, this.icon, this.color);
  final String label, labelSw;
  final IconData icon;
  final Color color;
}

_RsvpInfo _rsvpInfo(_RsvpStatus s) {
  switch (s) {
    case _RsvpStatus.going:
      return const _RsvpInfo(
        'Going',
        'Nitahudhuria',
        Icons.check_circle_rounded,
        _s,
      );
    case _RsvpStatus.maybe:
      return const _RsvpInfo('Maybe', 'Huenda', Icons.help_rounded, _amber);
    case _RsvpStatus.notGoing:
      return const _RsvpInfo(
        'Can\'t go',
        'Sitahudhuria',
        Icons.cancel_rounded,
        _red,
      );
    case _RsvpStatus.none:
      return const _RsvpInfo(
        'Respond',
        'Jibu',
        Icons.event_available_rounded,
        _s,
      );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({
    required this.day,
    required this.month,
    required this.color,
    this.glassy = false,
  });
  final String day, month;
  final Color color;
  final bool glassy;

  @override
  Widget build(BuildContext ctx) {
    if (glassy) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(_R.sm),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: 50,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(_R.sm),
              border: Border.all(
                color: Colors.white.withOpacity(0.28),
                width: 0.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                Text(
                  month,
                  style: GoogleFonts.inter(
                    fontSize: _T.caption,
                    fontWeight: FontWeight.w800,
                    color: Colors.white.withOpacity(0.82),
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      width: 50,
      height: 56,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_R.sm),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          Text(
            month,
            style: GoogleFonts.inter(
              fontSize: _T.caption,
              fontWeight: FontWeight.w800,
              color: Colors.white.withOpacity(0.72),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventPhotoCard extends StatelessWidget {
  const _EventPhotoCard({
    required this.e,
    required this.status,
    required this.onRespond,
  });
  final _EvData e;
  final _RsvpStatus status;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext ctx) => Container(
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_R.md),
          border: Border.all(color: _cfLine(ctx), width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: e.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    Container(color: e.color.withOpacity(0.2)),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.18),
                      Colors.black.withOpacity(0.72),
                      Colors.black.withOpacity(0.88),
                    ],
                    stops: const [0.0, 0.38, 0.72, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              left: _S.md,
              top: _S.md,
              child: _DateBadge(
                day: e.day,
                month: e.month,
                color: e.color,
                glassy: true,
              ),
            ),
            Positioned(
              right: _S.md,
              top: _S.md,
              child: _GlassLevelBadge(level: e.level),
            ),
            Positioned(
              left: _S.md,
              right: _S.md,
              bottom: _S.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: _T.subhead,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFF0F4F8),
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: _S.xs),
                  Text(
                    e.time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: _T.label,
                      color: Colors.white.withOpacity(0.72),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: _S.sm + 2),
                  _EventActions(
                    e: e,
                    glassy: true,
                    status: status,
                    onRespond: onRespond,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _EventPlainCard extends StatelessWidget {
  const _EventPlainCard({
    required this.e,
    required this.status,
    required this.onRespond,
  });
  final _EvData e;
  final _RsvpStatus status;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final secondary = _BrandScope.of(ctx).secondary;
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: _cfSurface(ctx),
        borderRadius: BorderRadius.circular(_R.md),
        border: Border.all(color: _cfLine(ctx), width: 0.5),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Card surface stays _cfSurface — matches announcements & community pulse.
          // Secondary accent strip at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [secondary, secondary.withOpacity(0.45)],
                ),
              ),
            ),
          ),
          // Date badge — top left, secondary-colored numerals
          Positioned(
            left: _S.md,
            top: _S.md + 3,
            child: Container(
              width: 52,
              height: 58,
              decoration: BoxDecoration(
                color: _cfSurface(ctx),
                borderRadius: BorderRadius.circular(_R.sm),
                border: Border.all(color: _cfLine(ctx), width: 0.7),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    e.day,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: secondary,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    e.month,
                    style: GoogleFonts.inter(
                      fontSize: _T.caption,
                      fontWeight: FontWeight.w800,
                      color: secondary.withOpacity(0.75),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Level badge — top right
          Positioned(
            right: _S.md,
            top: _S.md + 3,
            child: _LevelBadge(level: e.level, dark: false),
          ),
          // Title + time + actions — bottom
          Positioned(
            left: _S.md,
            right: _S.md,
            bottom: _S.md,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: _T.subhead,
                    fontWeight: FontWeight.w900,
                    color: dark
                        ? const Color(0xFFD8E4EC)
                        : const Color(0xFF1C2B36),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: _S.xs),
                Text(
                  e.time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: _T.label,
                    color: _cfMuted(ctx),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: _S.sm + 2),
                _EventActions(
                  e: e,
                  glassy: false,
                  status: status,
                  onRespond: onRespond,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassLevelBadge extends StatelessWidget {
  const _GlassLevelBadge({required this.level});
  final String level;

  @override
  Widget build(BuildContext ctx) => ClipRRect(
        borderRadius: BorderRadius.circular(_R.sm - 2),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: _S.xs + 2, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(_R.sm - 2),
              border:
                  Border.all(color: Colors.white.withOpacity(0.28), width: 0.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _BrandScope.of(ctx).gold,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _levelLabel(ctx, level),
                  style: GoogleFonts.inter(
                    fontSize: _T.caption - 0.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _EventActions extends StatelessWidget {
  const _EventActions({
    required this.e,
    required this.glassy,
    required this.status,
    required this.onRespond,
  });
  final _EvData e;
  final bool glassy;
  final _RsvpStatus status;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext ctx) {
    final responded = status != _RsvpStatus.none;
    final info = _rsvpInfo(status);

    final metricBg =
        glassy ? Colors.white.withOpacity(0.14) : _cfSurfaceAlt(ctx);
    final metricBorder = glassy ? Colors.white.withOpacity(0.20) : _cfLine(ctx);
    final metricText = glassy ? Colors.white : _cfText(ctx);
    final metricMuted = glassy ? Colors.white.withOpacity(0.66) : _cfMuted(ctx);

    Widget metric(String val, String lbl) {
      final inner = Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: _S.sm),
        decoration: BoxDecoration(
          color: metricBg,
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: metricBorder, width: 0.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              val,
              style: GoogleFonts.inter(
                fontSize: _T.body,
                fontWeight: FontWeight.w900,
                color: metricText,
                height: 1.1,
              ),
            ),
            Text(
              lbl,
              style: GoogleFonts.inter(
                fontSize: _T.caption,
                color: metricMuted,
              ),
            ),
          ],
        ),
      );
      return Expanded(
        child: glassy
            ? ClipRRect(
                borderRadius: BorderRadius.circular(_R.sm),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: inner,
                ),
              )
            : inner,
      );
    }

    Widget respondButton() {
      final Color primary = _BrandScope.of(ctx).primary;
      final bool dark = _isDark(ctx);

      // Default (no-photo): SAME neutral well as the views/going metric chips,
      //   but with primary-colored text so it reads as the action.
      // Glassy (photo card): white semi-transparent.
      // Responded: status color tint.
      final Color fillColor = glassy
          ? Colors.white.withOpacity(dark ? 0.20 : 0.14)
          : (responded ? info.color.withOpacity(dark ? 0.20 : 0.10) : metricBg);
      final Color borderColor = glassy
          ? Colors.white.withOpacity(0.22)
          : (responded ? info.color.withOpacity(0.22) : metricBorder);
      final Color textColor =
          glassy ? Colors.white : (responded ? info.color : primary);

      final Widget content = Text(
        _t(ctx, info.label, info.labelSw),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: _T.label,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      );

      final box = AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: _S.sm),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(_R.md),
          border: Border.all(color: borderColor, width: 0.7),
        ),
        child: content,
      );

      return Expanded(
        child: GestureDetector(
          onTap: onRespond,
          child: glassy
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(_R.md),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: box,
                  ),
                )
              : box,
        ),
      );
    }

    return Row(
      children: [
        metric(e.going, _t(ctx, 'Going', 'Watahudhuria')),
        const SizedBox(width: _S.sm),
        metric(e.viewCount, _t(ctx, 'Views', 'Miatazamo')),
        const SizedBox(width: _S.sm),
        respondButton(),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  RSVP RESPONSE SHEET
// ─────────────────────────────────────────────────────────────────────────────
class _RsvpSheet extends StatelessWidget {
  const _RsvpSheet({
    required this.event,
    required this.current,
    required this.onPick,
  });
  final _EvData event;
  final _RsvpStatus current;
  final void Function(_RsvpStatus) onPick;

  @override
  Widget build(BuildContext ctx) {
    return _GlassSheetPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: _S.md),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _BrandScope.of(ctx).primary.withOpacity(0.45),
                    _BrandScope.of(ctx).secondary.withOpacity(0.45),
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _t(ctx, 'Will you attend?', 'Utahudhuria?'),
              style: GoogleFonts.inter(
                fontSize: _T.subhead + 1,
                fontWeight: FontWeight.w800,
                color: _cfText(ctx),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              event.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: _T.label,
                color: _cfMuted(ctx),
              ),
            ),
          ),
          const SizedBox(height: _S.lg),
          _RsvpOption(
            status: _RsvpStatus.going,
            selected: current == _RsvpStatus.going,
            onTap: () => onPick(_RsvpStatus.going),
          ),
          const SizedBox(height: _S.sm),
          _RsvpOption(
            status: _RsvpStatus.maybe,
            selected: current == _RsvpStatus.maybe,
            onTap: () => onPick(_RsvpStatus.maybe),
          ),
          const SizedBox(height: _S.sm),
          _RsvpOption(
            status: _RsvpStatus.notGoing,
            selected: current == _RsvpStatus.notGoing,
            onTap: () => onPick(_RsvpStatus.notGoing),
          ),
        ],
      ),
    );
  }
}

class _RsvpOption extends StatelessWidget {
  const _RsvpOption({
    required this.status,
    required this.selected,
    required this.onTap,
  });
  final _RsvpStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) {
    final info = _rsvpInfo(status);
    final primary = _BrandScope.of(ctx).primary;
    final optionColor = selected ? info.color : primary;
    final full = status == _RsvpStatus.going
        ? _t(ctx, 'I will attend', 'Nitahudhuria')
        : status == _RsvpStatus.maybe
            ? _t(ctx, 'Maybe I will attend', 'Huenda nitahudhuria')
            : _t(ctx, 'I will not attend', 'Sitahudhuria');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_R.md),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: _S.md),
        decoration: BoxDecoration(
          color: selected
              ? _quickTileFill(ctx, info.color)
              : _quickTileFill(ctx, primary),
          borderRadius: BorderRadius.circular(_R.md),
          border: Border.all(
            color: selected
                ? info.color.withOpacity(_isDark(ctx) ? 0.58 : 0.45)
                : _quickTileBorder(ctx, primary),
            width: selected ? 1.0 : 0.7,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _quickTileFill(ctx, optionColor),
                borderRadius: BorderRadius.circular(_R.sm),
                border: Border.all(
                  color: _quickTileBorder(ctx, optionColor),
                  width: 0.7,
                ),
              ),
              child: Icon(info.icon, size: 19, color: optionColor),
            ),
            const SizedBox(width: _S.md),
            Expanded(
              child: Text(
                full,
                style: GoogleFonts.inter(
                  fontSize: _T.body,
                  fontWeight: FontWeight.w700,
                  color: _cfText(ctx),
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 20, color: info.color),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ANNOUNCEMENTS
// ─────────────────────────────────────────────────────────────────────────────
class _AnnouncementsStrip extends StatelessWidget {
  const _AnnouncementsStrip({required this.safeL, required this.safeR});
  final double safeL, safeR;

  @override
  Widget build(BuildContext ctx) => SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(_S.page + safeL, 0, _S.page + safeR, 0),
          itemCount: _Sample.announcements.length,
          separatorBuilder: (_, __) => const SizedBox(width: _S.sm + 2),
          itemBuilder: (ctx, i) => _AnnCard(item: _Sample.announcements[i]),
        ),
      );
}

class _AnnCard extends StatelessWidget {
  const _AnnCard({required this.item});
  final _AnnData item;

  @override
  Widget build(BuildContext ctx) {
    final secondary = _BrandScope.of(ctx).secondary;
    return Container(
      width: 224,
      padding: const EdgeInsets.all(_S.md),
      decoration: BoxDecoration(
        color: _cfSurface(ctx),
        borderRadius: BorderRadius.circular(_R.md),
        border: Border.all(
          color: item.pinned ? secondary.withOpacity(0.30) : _cfLine(ctx),
          width: item.pinned ? 0.7 : 0.5,
        ),
        boxShadow: item.pinned && !_isDark(ctx)
            ? [
                BoxShadow(
                  color: secondary.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Pin badge — only for pinned items
          if (item.pinned)
            Row(
              children: [
                Icon(Icons.push_pin_rounded, size: 11, color: secondary),
                const SizedBox(width: _S.xs),
                Text(
                  _t(ctx, 'Pinned', 'Imewekwa'),
                  style: GoogleFonts.inter(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: secondary,
                  ),
                ),
              ],
            ),
          if (item.pinned) const SizedBox(height: _S.xs),
          // Title — full width, no icon competing
          Expanded(
            child: Text(
              item.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: _T.label,
                fontWeight: FontWeight.w700,
                color: _cfText(ctx),
                height: 1.38,
              ),
            ),
          ),
          const SizedBox(height: _S.xs + 2),
          _LevelBadge(level: item.level, dark: false),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  COMMUNITY PULSE
// ─────────────────────────────────────────────────────────────────────────────
class _CommunityPulse extends StatelessWidget {
  const _CommunityPulse({this.onOpen});
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext ctx) => Container(
        padding: const EdgeInsets.all(_S.lg),
        decoration: BoxDecoration(
          color: _cfSurface(ctx),
          borderRadius: BorderRadius.circular(_R.md),
          border: Border.all(color: _cfLine(ctx), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: _BrandScope.of(ctx).primary.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: _t(ctx, 'Community Pulse', 'Jumuiya Leo'),
              action: _t(ctx, 'Open', 'Fungua'),
              actionIcon: Icons.arrow_outward_rounded,
              onAction: onOpen,
              hPad: 0,
            ),
            const SizedBox(height: _S.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _quickTileFill(ctx, _BrandScope.of(ctx).primary),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _quickTileBorder(ctx, _BrandScope.of(ctx).primary),
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    'NM',
                    style: GoogleFonts.inter(
                      fontSize: _T.label,
                      fontWeight: FontWeight.w900,
                      color: _BrandScope.of(ctx).primary,
                    ),
                  ),
                ),
                const SizedBox(width: _S.sm + 2),
                Expanded(
                  child: Text(
                    _t(
                      ctx,
                      'Naomi requested prayer for her mother. 24 members have joined in prayer.',
                      'Naomi ameomba maombi kwa ajili ya mama yake. Washirika 24 wameungana.',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: _T.body,
                      color: _cfText(ctx),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: _S.md),
            Container(height: 0.5, color: _cfLine(ctx)),
            const SizedBox(height: _S.md),
            Row(
              children: [
                _Pill(
                  icon: Icons.forum_rounded,
                  label: _t(ctx, 'Forum active', 'Mjadala unaendelea'),
                  bg: _sBg,
                  fg: _s,
                ),
                const SizedBox(width: _S.sm),
                _Pill(
                  icon: Icons.favorite_border_rounded,
                  label: _t(ctx, '18 prayers', 'Maombi 18'),
                  bg: _redBg,
                  fg: _red,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _S.sm + 2,
                      vertical: _S.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: _BrandScope.of(ctx).primary.withOpacity(0.09),
                      borderRadius: BorderRadius.circular(_R.sm),
                      border: Border.all(
                        color: _BrandScope.of(ctx).primary.withOpacity(0.18),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 13,
                          color: _BrandScope.of(ctx).primary,
                        ),
                        const SizedBox(width: _S.xs),
                        Text(
                          _t(ctx, 'Prayer request', 'Omba maombi'),
                          style: GoogleFonts.inter(
                            fontSize: _T.caption + 0.5,
                            fontWeight: FontWeight.w700,
                            color: _BrandScope.of(ctx).primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });
  final IconData icon;
  final String label;
  final Color bg, fg;

  @override
  Widget build(BuildContext ctx) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: _S.sm + 1,
          vertical: _S.xs + 2,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(_R.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: _S.xs + 1),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: _T.caption + 0.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  DRAWER
// ─────────────────────────────────────────────────────────────────────────────
class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer({
    required this.onHome,
    required this.onCommunity,
    required this.onChat,
    required this.onProfile,
    required this.onAdmin,
    required this.onLightMode,
    required this.onDarkMode,
    required this.onKiswahili,
    required this.onEnglish,
    this.userName,
    this.churchName,
    this.hasAdminRole = false,
  });

  final VoidCallback onHome,
      onCommunity,
      onChat,
      onProfile,
      onAdmin,
      onLightMode,
      onDarkMode,
      onKiswahili,
      onEnglish;
  final String? userName, churchName;
  final bool hasAdminRole;

  @override
  Widget build(BuildContext ctx) => Drawer(
        backgroundColor: _cfSurface(ctx),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(_R.lg),
            bottomRight: Radius.circular(_R.lg),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_S.page, _S.xl, _S.page, _S.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _BrandScope.of(ctx).primary,
                            _BrandScope.of(ctx).secondary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(_R.sm),
                      ),
                      child: const Icon(
                        Icons.church_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: _S.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ChurchFleva',
                            style: GoogleFonts.inter(
                              fontSize: _T.subhead,
                              fontWeight: FontWeight.w900,
                              color: _cfText(ctx),
                            ),
                          ),
                          if (churchName != null)
                            Text(
                              churchName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: _T.label,
                                color: _cfMuted(ctx),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _S.xxl),
                _DrawerTile(
                  icon: Icons.home_rounded,
                  label: _t(ctx, 'Home', 'Nyumbani'),
                  onTap: onHome,
                ),
                _DrawerTile(
                  icon: Icons.groups_rounded,
                  label: _t(ctx, 'Community', 'Jumuiya'),
                  onTap: onCommunity,
                ),
                _DrawerTile(
                  icon: Icons.chat_bubble_rounded,
                  label: _t(ctx, 'Chat', 'Gumzo'),
                  onTap: onChat,
                ),
                _DrawerTile(
                  icon: Icons.person_rounded,
                  label: _t(ctx, 'Profile', 'Wasifu'),
                  onTap: onProfile,
                ),
                if (hasAdminRole)
                  _DrawerTile(
                    icon: Icons.admin_panel_settings_rounded,
                    label: _t(ctx, 'Admin', 'Msimamizi'),
                    onTap: onAdmin,
                  ),
                const SizedBox(height: _S.lg),
                Container(height: 0.5, color: _cfLine(ctx)),
                const SizedBox(height: _S.lg),
                _DrawerToggleGroup(
                  title: _t(ctx, 'Appearance', 'Muonekano'),
                  firstIcon: Icons.light_mode_rounded,
                  firstLabel: _t(ctx, 'Light', 'Mwanga'),
                  secondIcon: Icons.dark_mode_rounded,
                  secondLabel: _t(ctx, 'Dark', 'Giza'),
                  onFirst: () {
                    Navigator.of(ctx).pop();
                    onLightMode();
                  },
                  onSecond: () {
                    Navigator.of(ctx).pop();
                    onDarkMode();
                  },
                ),
                const SizedBox(height: _S.sm + 2),
                _DrawerToggleGroup(
                  title: _t(ctx, 'Language', 'Lugha'),
                  firstIcon: Icons.language_rounded,
                  firstLabel: 'English',
                  secondIcon: Icons.translate_rounded,
                  secondLabel: 'Kiswahili',
                  onFirst: () {
                    Navigator.of(ctx).pop();
                    onEnglish();
                  },
                  onSecond: () {
                    Navigator.of(ctx).pop();
                    onKiswahili();
                  },
                ),
                const Spacer(),
                Text(
                  _t(
                    ctx,
                    'ChurchFleva connects your church life in one place.',
                    'ChurchFleva inaunganisha maisha ya kanisa sehemu moja.',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: _T.caption + 0.5,
                    color: _cfMuted(ctx),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) => Padding(
        padding: const EdgeInsets.only(bottom: _S.xs),
        child: InkWell(
          onTap: () {
            Navigator.of(ctx).pop();
            onTap();
          },
          borderRadius: BorderRadius.circular(_R.sm),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: _S.md),
            decoration: BoxDecoration(
              color: _cfSurfaceAlt(ctx),
              borderRadius: BorderRadius.circular(_R.sm),
              border: Border.all(color: _cfLine(ctx), width: 0.5),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: _BrandScope.of(ctx).primary),
                const SizedBox(width: _S.md),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: _T.body,
                    fontWeight: FontWeight.w700,
                    color: _cfText(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _DrawerToggleGroup extends StatelessWidget {
  const _DrawerToggleGroup({
    required this.title,
    required this.firstIcon,
    required this.firstLabel,
    required this.secondIcon,
    required this.secondLabel,
    required this.onFirst,
    required this.onSecond,
  });
  final String title, firstLabel, secondLabel;
  final IconData firstIcon, secondIcon;
  final VoidCallback onFirst, onSecond;

  @override
  Widget build(BuildContext ctx) => Container(
        padding: const EdgeInsets.all(_S.sm + 2),
        decoration: BoxDecoration(
          color: _cfSurfaceAlt(ctx),
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: _cfLine(ctx), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: _T.caption,
                fontWeight: FontWeight.w700,
                color: _cfMuted(ctx),
              ),
            ),
            const SizedBox(height: _S.sm),
            Row(
              children: [
                Expanded(
                  child: _ToggleBtn(
                    icon: firstIcon,
                    label: firstLabel,
                    onTap: onFirst,
                  ),
                ),
                const SizedBox(width: _S.sm),
                Expanded(
                  child: _ToggleBtn(
                    icon: secondIcon,
                    label: secondLabel,
                    onTap: onSecond,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _ToggleBtn extends StatelessWidget {
  const _ToggleBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext ctx) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_R.sm),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: _cfSurface(ctx),
            borderRadius: BorderRadius.circular(_R.sm),
            border: Border.all(color: _cfLine(ctx), width: 0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: _BrandScope.of(ctx).primary),
              const SizedBox(width: _S.xs + 1),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: _T.label,
                    fontWeight: FontWeight.w700,
                    color: _cfText(ctx),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  SETTINGS BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────────────────
class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({
    required this.onNavigateProfile,
    required this.onNavigateAdmin,
    required this.onNavigateNotificationSettings,
    required this.onNavigatePrivacyPolicy,
    required this.onNavigateSupport,
    required this.onNavigateManagement,
    required this.onLightMode,
    required this.onDarkMode,
    required this.onKiswahili,
    required this.onEnglish,
    this.hasAdminRole = false,
  });
  final VoidCallback onNavigateProfile,
      onNavigateAdmin,
      onNavigateNotificationSettings,
      onNavigatePrivacyPolicy,
      onNavigateSupport,
      onNavigateManagement,
      onLightMode,
      onDarkMode,
      onKiswahili,
      onEnglish;
  final bool hasAdminRole;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _notify = true;

  @override
  Widget build(BuildContext ctx) {
    final mq = MediaQuery.of(ctx);
    return _GlassSheetPanel(
      margin: const EdgeInsets.fromLTRB(_S.md, 0, _S.md, _S.md),
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.82),
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: _S.md),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _BrandScope.of(ctx).primary.withOpacity(0.45),
                    _BrandScope.of(ctx).secondary.withOpacity(0.45),
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: _S.md),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(_S.lg, 0, _S.lg, _S.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _t(ctx, 'Settings', 'Mipangilio'),
                    style: GoogleFonts.inter(
                      fontSize: _T.subhead + 1,
                      fontWeight: FontWeight.w800,
                      color: _cfText(ctx),
                    ),
                  ),
                  const SizedBox(height: _S.lg),
                  _SettingsLabel(text: _t(ctx, 'Account', 'Akaunti')),
                  _SettingsRow(
                    icon: Icons.person_rounded,
                    label: _t(ctx, 'My Profile', 'Wasifu Wangu'),
                    onTap: widget.onNavigateProfile,
                    // Account rows use primary.
                  ),
                  _SettingsRow(
                    icon: Icons.notifications_active_rounded,
                    label: _t(
                      ctx,
                      'Notification settings',
                      'Mipangilio ya arifa',
                    ),
                    onTap: widget.onNavigateNotificationSettings,
                  ),
                  const SizedBox(height: _S.sm),
                  Container(height: 0.5, color: _cfLine(ctx)),
                  const SizedBox(height: _S.md),
                  _SettingsLabel(text: _t(ctx, 'Notifications', 'Arifa')),
                  _SettingsToggleRow(
                    icon: Icons.notifications_active_rounded,
                    label: _t(ctx, 'Allow notifications', 'Ruhusu arifa'),
                    value: _notify,
                    onChanged: (v) => setState(() => _notify = v),
                    // Notification toggle uses secondary (green = "active").
                    iconColor: _BrandScope.of(ctx).secondary,
                  ),
                  const SizedBox(height: _S.sm),
                  Container(height: 0.5, color: _cfLine(ctx)),
                  const SizedBox(height: _S.md),
                  _SettingsLabel(text: _t(ctx, 'Management', 'Usimamizi')),
                  _SettingsRow(
                    icon: Icons.tune_rounded,
                    label: _t(ctx, 'Management', 'Usimamizi'),
                    onTap: widget.onNavigateManagement,
                    // Management uses amber — a distinct "control" semantic.
                    iconColor: _amber,
                  ),
                  if (widget.hasAdminRole)
                    _SettingsRow(
                      icon: Icons.admin_panel_settings_rounded,
                      label: _t(ctx, 'Admin panel', 'Paneli ya msimamizi'),
                      onTap: widget.onNavigateAdmin,
                      iconColor: _amber,
                    ),
                  const SizedBox(height: _S.sm),
                  Container(height: 0.5, color: _cfLine(ctx)),
                  const SizedBox(height: _S.md),
                  _SettingsLabel(text: _t(ctx, 'Support', 'Msaada')),
                  _SettingsRow(
                    icon: Icons.help_outline_rounded,
                    label: _t(ctx, 'Help & support', 'Msaada'),
                    onTap: widget.onNavigateSupport,
                    // Support uses purple — neutral / informational.
                    iconColor: _purple,
                  ),
                  _SettingsRow(
                    icon: Icons.privacy_tip_rounded,
                    label: _t(ctx, 'Privacy & policies', 'Faragha na sera'),
                    onTap: widget.onNavigatePrivacyPolicy,
                    iconColor: _purple,
                  ),
                  const SizedBox(height: _S.sm),
                  Container(height: 0.5, color: _cfLine(ctx)),
                  const SizedBox(height: _S.md),
                  _SettingsLabel(text: _t(ctx, 'Appearance', 'Muonekano')),
                  Row(
                    children: [
                      Expanded(
                        child: _SettingsPill(
                          icon: Icons.light_mode_rounded,
                          label: _t(ctx, 'Light', 'Mwanga'),
                          onTap: widget.onLightMode,
                        ),
                      ),
                      const SizedBox(width: _S.sm),
                      Expanded(
                        child: _SettingsPill(
                          icon: Icons.dark_mode_rounded,
                          label: _t(ctx, 'Dark', 'Giza'),
                          onTap: widget.onDarkMode,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: _S.md),
                  _SettingsLabel(text: _t(ctx, 'Language', 'Lugha')),
                  Row(
                    children: [
                      Expanded(
                        child: _SettingsPill(
                          icon: Icons.language_rounded,
                          label: 'English',
                          onTap: widget.onEnglish,
                        ),
                      ),
                      const SizedBox(width: _S.sm),
                      Expanded(
                        child: _SettingsPill(
                          icon: Icons.translate_rounded,
                          label: 'Kiswahili',
                          onTap: widget.onKiswahili,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel({required this.text});
  final String text;
  @override
  Widget build(BuildContext ctx) {
    final secondary = _BrandScope.of(ctx).secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: _S.sm),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: _T.caption,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          // Use a desaturated secondary tint — visible but not overpowering.
          color: _isDark(ctx)
              ? secondary.withOpacity(0.70)
              : secondary.withOpacity(0.80),
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.iconColor,
  });
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? iconColor;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final wellColor = iconColor ?? _BrandScope.of(ctx).primary;
    // Both modes use a calm, neutral well + icon — no saturated brand colors
    // on the row icons. Dark: faint white-tinted well + light-grey icon.
    // Light: off-white well + slate-grey icon.
    final wellFill =
        dark ? Colors.white.withOpacity(0.06) : const Color(0xFFF0F4F5);
    final wellBorder =
        dark ? Colors.white.withOpacity(0.10) : const Color(0xFFE2E8EA);
    final iconCol = dark ? const Color(0xFFB8C4CC) : const Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _S.xs),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: wellFill,
              borderRadius: BorderRadius.circular(_R.sm),
              border: Border.all(color: wellBorder, width: 0.7),
            ),
            child: Icon(icon, size: 18, color: iconCol),
          ),
          const SizedBox(width: _S.md),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: _T.body,
                fontWeight: FontWeight.w600,
                color: _cfText(ctx),
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: (v) {
              HapticFeedback.lightImpact();
              onChanged(v);
            },
            activeColor: wellColor,
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    final wellFill =
        dark ? Colors.white.withOpacity(0.06) : const Color(0xFFF0F4F5);
    final wellBorder =
        dark ? Colors.white.withOpacity(0.10) : const Color(0xFFE2E8EA);
    // Neutral icon in both modes — light-grey in dark, slate-grey in light.
    final iconCol = dark ? const Color(0xFFB8C4CC) : const Color(0xFF64748B);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_R.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _S.sm + 2),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: wellFill,
                borderRadius: BorderRadius.circular(_R.sm),
                border: Border.all(color: wellBorder, width: 0.7),
              ),
              child: Icon(icon, size: 18, color: iconCol),
            ),
            const SizedBox(width: _S.md),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: _T.body,
                  fontWeight: FontWeight.w600,
                  color: _cfText(ctx),
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: _cfMuted(ctx)),
          ],
        ),
      ),
    );
  }
}

class _SettingsPill extends StatelessWidget {
  const _SettingsPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.pillColor,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? pillColor;

  @override
  Widget build(BuildContext ctx) {
    final dark = _isDark(ctx);
    // Calm neutral toggle in both modes — no bright brand fills.
    final pillFill =
        dark ? Colors.white.withOpacity(0.06) : const Color(0xFFF0F4F5);
    final pillBorder =
        dark ? Colors.white.withOpacity(0.10) : const Color(0xFFE2E8EA);
    final iconCol = dark ? const Color(0xFFB8C4CC) : const Color(0xFF64748B);
    final textCol = dark ? Colors.white.withOpacity(0.80) : _cfText(ctx);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_R.sm),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: pillFill,
          borderRadius: BorderRadius.circular(_R.sm),
          border: Border.all(color: pillBorder, width: 0.7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: iconCol),
            const SizedBox(width: _S.xs + 1),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: _T.label,
                  fontWeight: FontWeight.w700,
                  color: textCol,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
