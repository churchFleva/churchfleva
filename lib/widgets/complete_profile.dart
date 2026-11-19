import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// ─── Design tokens (bold refresh) ─────────────────────────────────────────────
// Deeper teal core + vivid emerald accent + warm amber highlight for an
// energetic, modern church-community feel.
// ─── Brand palette (shared with the Home design system) ──────────────────────
// Primary teal + secondary emerald + semantic accent, with full derived scales
// and dark-mode surface tokens. The host can override primary / secondary /
// semantic at runtime via the widget params; everything else derives.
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

const _darkBg = Color(0xFF071318);
const _darkSurface = Color(0xFF0C1E24);
const _darkSurfaceAlt = Color(0xFF112530);
const _darkLine = Color(0xFF183040);

// Neutral icon/well tones shared with Home (off-white in light, off-black in dark).
const _wellFillLight = Color(0xFFF0F4F5);
const _wellBorderLight = Color(0xFFE2E8EA);
const _iconNeutralLight = Color(0xFF64748B);
const _iconNeutralDark = Color(0xFFB8C4CC);

// ─── Theme-aware helpers (mirror Home's _cf* system) ─────────────────────────
bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

Color _cfBg(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkBg : b.lightBg;
}

Color _cfSurface(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkSurface : Colors.white;
}

Color _cfSurfaceAlt(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkSurfaceAlt : _pBg;
}

Color _cfText(BuildContext c) => _isDark(c) ? const Color(0xFFF0F8FA) : _g900;
Color _cfMuted(BuildContext c) => _g500;
Color _cfLine(BuildContext c) {
  final b = _BrandScope.of(c);
  return _isDark(c) ? b.darkLine : _g100;
}

// Neutral icon well fill / border / icon color — calm, monochrome (both modes).
Color _wellFill(BuildContext c) =>
    _isDark(c) ? Colors.white.withOpacity(0.06) : _wellFillLight;
Color _wellBorder(BuildContext c) =>
    _isDark(c) ? Colors.white.withOpacity(0.10) : _wellBorderLight;
Color _iconNeutral(BuildContext c) =>
    _isDark(c) ? _iconNeutralDark : _iconNeutralLight;

// Brand accessors.
/// Brand primary. In dark mode a deep brand colour (the default teal is ~19%
/// lightness) disappears against the dark surfaces, so it is lifted to a
/// readable tone of the same hue.
Color _cfPrimary(BuildContext c) {
  final primary = _BrandScope.of(c).primary;
  if (!_isDark(c)) return primary;
  final hsl = HSLColor.fromColor(primary);
  return hsl.lightness >= 0.45 ? primary : hsl.withLightness(0.45).toColor();
}

Color _cfSecondary(BuildContext c) => _BrandScope.of(c).secondary;
Color _cfSemantic(BuildContext c) => _BrandScope.of(c).semanticColor;

// Tinted tile fill/border for brand-colored wells (matches Home).
Color _tileFill(BuildContext c, Color color) =>
    color.withOpacity(_isDark(c) ? 0.20 : 0.10);
Color _tileBorder(BuildContext c, Color color) =>
    color.withOpacity(_isDark(c) ? 0.24 : 0.22);

// Soft tinted backgrounds (selected states, info tiles, chips). Theme-aware.
Color _softPrimary(BuildContext c) =>
    _cfPrimary(c).withOpacity(_isDark(c) ? 0.16 : 0.10);
Color _softSecondary(BuildContext c) =>
    _cfSecondary(c).withOpacity(_isDark(c) ? 0.18 : 0.10);
Color _softSemantic(BuildContext c) =>
    _cfSemantic(c).withOpacity(_isDark(c) ? 0.18 : 0.12);
Color _softWarn(BuildContext c) => _amber.withOpacity(_isDark(c) ? 0.20 : 0.12);
Color _softDanger(BuildContext c) => _red.withOpacity(_isDark(c) ? 0.20 : 0.12);

// ─── Brand model + scope (ported from Home) ──────────────────────────────────
class _Brand {
  const _Brand({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    this.semantic,
    required this.darkBg,
    required this.darkSurface,
    required this.darkSurfaceAlt,
    required this.darkLine,
    required this.lightBg,
  });

  final Color primary, secondary, tertiary;
  final Color? semantic;
  final Color darkBg, darkSurface, darkSurfaceAlt, darkLine, lightBg;

  factory _Brand.derive({
    required Color primary,
    required Color secondary,
    Color? tertiary,
    Color? semantic,
    Color? darkBgOverride,
    Color? lightBgOverride,
  }) {
    Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
    Color lighten(Color c, double t) => mix(c, Colors.white, t);

    final dBg = darkBgOverride ?? _darkBg;
    final dSurface =
        darkBgOverride != null ? lighten(darkBgOverride, 0.07) : _darkSurface;
    final dSurfaceAlt = darkBgOverride != null
        ? lighten(darkBgOverride, 0.12)
        : _darkSurfaceAlt;
    final dLine =
        darkBgOverride != null ? lighten(darkBgOverride, 0.18) : _darkLine;
    final lBg = lightBgOverride ?? _cream;

    return _Brand(
      primary: primary,
      secondary: secondary,
      tertiary: tertiary ?? lighten(primary, 0.28),
      semantic: semantic,
      darkBg: dBg,
      darkSurface: dSurface,
      darkSurfaceAlt: dSurfaceAlt,
      darkLine: dLine,
      lightBg: lBg,
    );
  }

  Color get gold => tertiary;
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

// ─── Legacy aliases ──────────────────────────────────────────────────────────
// Kept so existing const sites compile; theme-sensitive sites are migrated to
// the _cf* helpers above. Brand accents map to the new palette.
const _primaryDark = _pDark;
const _primary = _p;
const _primaryBright = _pMid;
const _primarySoft = _pPale;
const _accent = _s;
const _accentBright = _sMid;
const _accentSoft = _sPale;
const _gold = Color(0xFFF5A524);
const _goldSoft = Color(0xFFFFF4E0);
const _surface = Color(0xFFFFFFFF);
const _background = _cream;
const _border = _g100;
const _muted = _g500;
const _text = _g900;
const _warning = _amber;
const _warningSoft = _amberBg;
const _danger = _red;
const _dangerSoft = _redBg;

// ─── Privacy levels (single source of truth) ─────────────────────────────────
const _kPrivacyLevels = [
  _PrivacyLevel(
    'public',
    'Everyone',
    'Any profile viewer',
    Icons.public_rounded,
  ),
  _PrivacyLevel(
    'members',
    'Members',
    'Verified church members',
    Icons.groups_rounded,
  ),
  _PrivacyLevel(
    'leaders',
    'Leaders',
    'Pastors & approved leaders',
    Icons.admin_panel_settings_rounded,
  ),
  _PrivacyLevel(
    'senior_pastor',
    'Sr. Pastor',
    'Senior pastor only',
    Icons.church_rounded,
  ),
  _PrivacyLevel(
    'private',
    'Only me',
    'Hidden from everyone',
    Icons.lock_rounded,
  ),
];

_PrivacyLevel _levelFor(String id) => _kPrivacyLevels.firstWhere(
      (l) => l.id == id,
      orElse: () => _kPrivacyLevels[1],
    );

// ─── Localization (English + Swahili) ─────────────────────────────────────────
// Lightweight, dependency-free i18n. Detects the active locale from the widget
// tree; falls back to English. `t()` returns a localized string, `tr()`
// translates known database content (option labels) when in Swahili.
class _L10n {
  _L10n(this.context);
  final BuildContext context;

  bool get isSwahili {
    try {
      return Localizations.localeOf(context).languageCode == 'sw';
    } catch (_) {
      return false;
    }
  }

  String t(String key) => (isSwahili ? _sw : _en)[key] ?? _en[key] ?? key;

  String tr(String englishText) {
    if (!isSwahili || englishText.isEmpty) return englishText;
    return _dbTranslations[englishText] ?? englishText;
  }

  static const Map<String, String> _dbTranslations = {
    'Male': 'Mwanaume',
    'Female': 'Mwanamke',
    'Other': 'Nyingine',
    'Single': 'Hajaoa',
    'Married': 'Ameoa',
    'Divorced': 'Ametaliki',
    'Widowed': 'Mfiwa',
    'Primary': 'Msingi',
    'Secondary': 'Sekondari',
    'Certificate': 'Cheti',
    'Diploma': 'Stashahada',
    "Bachelor's": 'Shahada ya Kwanza',
    "Master's": 'Shahada ya Uzamili',
    'PhD': 'Uzamivu',
    'Employed': 'Ameajiriwa',
    'Self-employed': 'Anajiajiri',
    'Student': 'Mwanafunzi',
    'Unemployed': 'Hana ajira',
    'Retired': 'Amestaafu',
    'Father': 'Baba',
    'Mother': 'Mama',
    'Son': 'Mwana',
    'Daughter': 'Binti',
    'Husband': 'Mume',
    'Wife': 'Mke',
    'Brother': 'Kaka',
    'Sister': 'Dada',
  };

  static const Map<String, String> _en = {
    'personal_details': 'Personal details',
    'personal_sub': 'Start with who you are. This is what people see first.',
    'church_connection': 'Church connection',
    'church_sub': 'Connect to your cell, groups, and departments.',
    'family_care': 'Family care',
    'family_sub': 'Helps pastoral care, attendance, and household follow-up.',
    'gifts_service': 'Gifts & service',
    'gifts_sub': 'Capture skills, spiritual gifts, talents, and interests.',
    'work_privacy': 'Work & education',
    'work_sub': 'Optional background information about you.',
    'complete_profile': 'Complete your profile',
    'help_church': 'Help your church know you better',
    'continue': 'Continue',
    'complete_profile_btn': 'Complete profile',
    'save_exit': 'Save & exit',
    'back': 'Back',
    'review': 'Review',
    'ready_complete': 'Ready to complete?',
    'review_summary': 'Review your summary below',
    'resume_title': 'Welcome back!',
    'resume_body':
        'You have unsaved progress from your last session. Continue where you left off?',
    'resume_continue': 'Continue',
    'resume_startover': 'Start over',
    'autosaving': 'Saving…',
    'saved': 'Saved',
    'all_saved': 'All progress saved',
    'photo_updated': 'Profile photo updated',
    'photo_pending': 'Photo selected — will upload when saving.',
    'save_failed': 'Could not save profile. Please try again.',
    'complete_celebrate': 'You\'re all set! 🎉',
    'complete_celebrate_sub':
        'Your profile is complete. Welcome to the community.',
    'continue_to_app': 'Continue to app',
    '%_complete': '% complete',
  };

  static const Map<String, String> _sw = {
    'personal_details': 'Taarifa zako',
    'personal_sub': 'Anza na wewe ni nani. Hiki ndicho watu huona kwanza.',
    'church_connection': 'Muunganiko wa kanisa',
    'church_sub': 'Ungana na seli, makundi, na idara zako.',
    'family_care': 'Huduma ya familia',
    'family_sub': 'Husaidia uchungaji, mahudhurio, na ufuatiliaji wa kaya.',
    'gifts_service': 'Karama na huduma',
    'gifts_sub': 'Weka ujuzi, karama za kiroho, talanta, na mapendeleo.',
    'work_privacy': 'Kazi na elimu',
    'work_sub': 'Taarifa za hiari kukuhusu.',
    'complete_profile': 'Kamilisha wasifu wako',
    'help_church': 'Saidia kanisa lako kukufahamu vyema',
    'continue': 'Endelea',
    'complete_profile_btn': 'Kamilisha wasifu',
    'save_exit': 'Hifadhi na toka',
    'back': 'Nyuma',
    'review': 'Kagua',
    'ready_complete': 'Tayari kukamilisha?',
    'review_summary': 'Kagua muhtasari wako hapa chini',
    'resume_title': 'Karibu tena!',
    'resume_body':
        'Una maendeleo ambayo hujahifadhi kutoka kikao cha mwisho. Ungependa kuendelea?',
    'resume_continue': 'Endelea',
    'resume_startover': 'Anza upya',
    'autosaving': 'Inahifadhi…',
    'saved': 'Imehifadhiwa',
    'all_saved': 'Maendeleo yote yamehifadhiwa',
    'photo_updated': 'Picha ya wasifu imebadilishwa',
    'photo_pending': 'Picha imechaguliwa — itapakiwa wakati wa kuhifadhi.',
    'save_failed': 'Imeshindwa kuhifadhi wasifu. Tafadhali jaribu tena.',
    'complete_celebrate': 'Umemaliza! 🎉',
    'complete_celebrate_sub': 'Wasifu wako umekamilika. Karibu kwenye jumuiya.',
    'continue_to_app': 'Endelea kwenye programu',
    '%_complete': '% imekamilika',
  };
}

// ─── Session persistence (auto-save + resume) ─────────────────────────────────
// Stores the in-progress profile draft locally so a half-finished registration
// survives an app restart. Keyed per user so multiple accounts don't collide.
class _ProfileSession {
  static const _prefix = 'complete_profile_';

  static String _dataKey(String uid) => '$_prefix${uid}_data';
  static String _stepKey(String uid) => '$_prefix${uid}_step';
  static String _timeKey(String uid) => '$_prefix${uid}_time';

  static Future<void> save({
    required String userId,
    required int step,
    required Map<String, dynamic> data,
  }) async {
    if (userId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_dataKey(userId), jsonEncode(data));
      await prefs.setInt(_stepKey(userId), step);
      await prefs.setString(_timeKey(userId), DateTime.now().toIso8601String());
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> load(String userId) async {
    if (userId.isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_dataKey(userId));
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  static Future<int> step(String userId) async {
    if (userId.isEmpty) return 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_stepKey(userId)) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<DateTime?> lastSaved(String userId) async {
    if (userId.isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_timeKey(userId));
      return raw == null ? null : DateTime.tryParse(raw);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear(String userId) async {
    if (userId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_dataKey(userId));
      await prefs.remove(_stepKey(userId));
      await prefs.remove(_timeKey(userId));
    } catch (_) {}
  }
}

/// ══════════════════════════════════════════════════════════════════════════
class CompleteProfile extends StatefulWidget {
  const CompleteProfile({
    super.key,
    this.width,
    this.height,
    this.userId,
    this.churchId,
    this.churchName,
    this.bucketName,
    this.primaryBrandColor,
    this.secondaryBrandColor,
    this.semanticColor,
    this.primaryBackgroundColor,
    this.secondaryBackgroundColor,
    this.initialFirstName,
    this.initialMiddleName,
    this.initialLastName,
    this.initialPreferredUsername,
    this.initialGenderId,
    this.initialAgeGroupId,
    this.initialDateOfBirth,
    this.initialDobPrivacy,
    this.initialPhotoBytes,
    this.authEmail,
    this.authPhoneNumber,
    this.lockAuthEmail = true,
    this.lockAuthPhone = true,
    this.genderOptionsJson,
    this.ageGroupOptionsJson,
    this.maritalStatusOptionsJson,
    this.cellOptionsJson,
    this.groupOptionsJson,
    this.departmentOptionsJson,
    this.familyOptionsJson,
    this.relationshipOptionsJson,
    this.educationLevelOptionsJson,
    this.employmentStatusOptionsJson,
    this.occupationOptionsJson,
    this.skillOptionsJson,
    this.giftOptionsJson,
    this.talentOptionsJson,
    this.hobbyOptionsJson,
    this.onCompleted,
    this.onSaveExit,
  });

  final double? width;
  final double? height;
  final String? userId;
  final String? churchId;
  final String? churchName;
  final String? bucketName;
  final Color? primaryBrandColor;
  final Color? secondaryBrandColor;
  final Color? semanticColor;
  final Color? primaryBackgroundColor;
  final Color? secondaryBackgroundColor;
  final String? initialFirstName;
  final String? initialMiddleName;
  final String? initialLastName;
  final String? initialPreferredUsername;

  /// From Tell us about you; when gender and a birthday or age group are
  /// known, Complete profile doesn't ask for them again.
  final String? initialGenderId;
  final String? initialAgeGroupId;
  final DateTime? initialDateOfBirth;
  final String? initialDobPrivacy;
  final Uint8List? initialPhotoBytes;
  final String? authEmail;
  final String? authPhoneNumber;
  final bool lockAuthEmail;
  final bool lockAuthPhone;
  final String? genderOptionsJson;
  final String? ageGroupOptionsJson;
  final String? maritalStatusOptionsJson;
  final String? cellOptionsJson;
  final String? groupOptionsJson;
  final String? departmentOptionsJson;
  final String? familyOptionsJson;
  final String? relationshipOptionsJson;
  final String? educationLevelOptionsJson;
  final String? employmentStatusOptionsJson;
  final String? occupationOptionsJson;
  final String? skillOptionsJson;
  final String? giftOptionsJson;
  final String? talentOptionsJson;
  final String? hobbyOptionsJson;
  final Future Function()? onCompleted;
  final Future Function()? onSaveExit;

  @override
  State<CompleteProfile> createState() => _CompleteProfileState();
}

// ══════════════════════════════════════════════════════════════════════════
class _CompleteProfileState extends State<CompleteProfile>
    with TickerProviderStateMixin {
  // Text controllers
  final _firstNameCtrl = TextEditingController();
  final _middleNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _preferredUsernameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _occupationCtrl = TextEditingController();
  final _employerCtrl = TextEditingController();
  final _institutionCtrl = TextEditingController();
  final _fieldOfStudyCtrl = TextEditingController();
  final _completionYearCtrl = TextEditingController();
  final _facebookCtrl = TextEditingController();
  final _instagramCtrl = TextEditingController();
  final _twitterCtrl = TextEditingController();
  final _youtubeCtrl = TextEditingController();
  final _tiktokCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _newFamilyNameCtrl = TextEditingController();
  final _newFamilyDescriptionCtrl = TextEditingController();
  final _customRelationshipCtrl = TextEditingController();
  final _familyMemberNameCtrl = TextEditingController();
  final _familyMemberRelationshipCtrl = TextEditingController();
  final _familyMemberContactCtrl = TextEditingController();
  final _customSkillCtrl = TextEditingController();
  final _customGiftCtrl = TextEditingController();
  final _customTalentCtrl = TextEditingController();
  final _customHobbyCtrl = TextEditingController();

  // Animation controllers
  late final AnimationController _slideCtrl;
  late final AnimationController _progressCtrl;
  late final AnimationController _pulseCtrl;

  // Each screen shows one subsection; sections (Personal, Church, Family,
  // Gifts, Work, then Review) group them in the progress bar.
  int _page = 0;
  bool _forward = true;

  /// Collected on Tell us about you, so not asked again here.
  bool _basicsKnown = false;
  bool _namesKnown = false;

  // Personal
  DateTime? _dob;
  DateTime? _anniversary;
  String? _genderId;
  String? _ageGroupId;
  String? _maritalStatusId;

  // Church
  String? _cellId;

  // Family
  String? _familyId;
  String? _relationshipId;
  bool _createNewFamily = false;
  bool _isFamilyHead = false;
  // Which linked family the next household member will be added to.
  String? _memberTargetFamily;

  // Education
  String? _educationLevelId;
  String? _educationRecordLevelId;
  bool _educationInProgress = false;

  // Employment
  String? _employmentStatusId;
  String? _occupationId;

  // Visibility settings - field-level only. Contact and family details stay visible
  // through the normal profile rules; there is no whole-profile visibility switch here.
  final Map<String, String> _privacyByField = {
    'date_of_birth': 'private',
    'marital_status': 'members',
    'anniversary': 'members',
    'employment_status': 'members',
    'occupation': 'members',
    'education': 'members',
  };

  // Collections
  final Set<String> _departmentIds = {};
  final Set<String> _groupIds = {};
  final Set<String> _skillIds = {};
  final Set<String> _giftIds = {};
  final Set<String> _talentIds = {};
  final Set<String> _hobbyIds = {};
  final Set<String> _customSkills = {};
  final Set<String> _customGifts = {};
  final Set<String> _customTalents = {};
  final Set<String> _customHobbies = {};
  final List<Map<String, dynamic>> _familyMembers = [];
  final List<Map<String, dynamic>> _linkedFamilies = [];
  final List<Map<String, dynamic>> _educationRecords = [];
  // A member may hold multiple jobs; one is flagged primary.
  final List<Map<String, dynamic>> _jobs = [];

  // Media
  Uint8List? _avatarBytes;
  String? _avatarUrl;
  bool _uploadingImage = false;

  // Save state
  bool _saving = false;

  // Auto-save / resume state
  Timer? _autoSaveTimer;
  bool _isAutoSaving = false;
  bool _hasUnsavedChanges = false;
  DateTime? _lastSavedAt;
  bool _restoring = false;

  // Localization (resolved in build via context)
  _L10n? _lResolved;
  _L10n get _l => _lResolved ?? _L10n(context);
  set _l(_L10n v) => _lResolved = v;

  // Options
  late final List<_Option> _genderOptions;
  late final List<_Option> _ageGroupOptions;
  late final List<_Option> _maritalStatusOptions;
  late final List<_Option> _cellOptions;
  late final List<_Option> _groupOptions;
  late final List<_Option> _departmentOptions;
  late final List<_Option> _familyOptions;
  late final List<_Option> _relationshipOptions;
  late final List<_Option> _educationOptions;
  late final List<_Option> _employmentOptions;
  late final List<_Option> _occupationOptions;
  late final List<_Option> _skillOptions;
  late final List<_Option> _giftOptions;
  late final List<_Option> _talentOptions;
  late final List<_Option> _hobbyOptions;

  // ── Validation helpers ──────────────────────────────────────────────────────
  bool get _canContinue =>
      _pages[_page.clamp(0, _pages.length - 1)].canNext?.call() ?? true;

  bool get _identityValid =>
      _firstNameCtrl.text.trim().isNotEmpty &&
      _lastNameCtrl.text.trim().isNotEmpty &&
      _preferredUsernameCtrl.text.trim().isNotEmpty;

  // Family is optional; an added family needs your role in it.
  bool get _familiesValid => _linkedFamilies.every(
        (f) => (f['relationship']?.toString().trim().isNotEmpty ?? false),
      );

  bool get _requiredComplete =>
      _identityValid &&
      _genderId != null &&
      _ageGroupId != null &&
      _cellId != null &&
      _familiesValid;

  String _s(String en, String sw) => _l.isSwahili ? sw : en;

  static const _sectionNames = [
    ('Personal', 'Binafsi'),
    ('Church', 'Kanisa'),
    ('Family', 'Familia'),
    ('Gifts', 'Karama'),
    ('Work', 'Kazi'),
  ];

  List<_Page> get _pages => [
        _Page(
          0,
          _s('How you appear', 'Jinsi utakavyoonekana'),
          _s(
            'Your username is shown in chats, groups and member lists.',
            'Jina lako la mtumiaji huonekana kwenye mazungumzo, vikundi na '
                'orodha za washirika.',
          ),
          _profilePage,
          canNext: () => _identityValid,
        ),
        if (!_basicsKnown)
          _Page(
            0,
            _s('Birthday and gender', 'Kuzaliwa na jinsia'),
            _s(
              'Your date of birth is optional, and you choose who sees it.',
              'Tarehe ya kuzaliwa si lazima, na unachagua nani anaiona.',
            ),
            _basicsPage,
            canNext: () => _genderId != null && _ageGroupId != null,
          ),
        _Page(
          0,
          _s('Marital status', 'Hali ya ndoa'),
          _s(
            'Helps your church celebrate and care for your family.',
            'Husaidia kanisa kusherehekea na kuhudumia familia yako.',
          ),
          _maritalPage,
          optional: true,
        ),
        _Page(
          0,
          _s('Contact', 'Mawasiliano'),
          _s('How your church can reach you.',
              'Jinsi kanisa lako linavyoweza kukufikia.'),
          _contactPage,
          optional: true,
        ),
        _Page(
          0,
          _s('Social accounts', 'Mitandao ya kijamii'),
          _s('Help others connect with you.',
              'Wasaidie wengine kuungana nawe.'),
          _socialPage,
          optional: true,
        ),
        _Page(
          1,
          _s('Your cell', 'Seli yako'),
          _s(
            'Fellowship, attendance and care happen through your cell.',
            'Ushirika, mahudhurio na huduma hupitia seli yako.',
          ),
          _cellPage,
          canNext: () => _cellId != null,
        ),
        _Page(
          1,
          _s('Fellowship groups', 'Vikundi vya ushirika'),
          _s('Choose the groups you belong to.',
              'Chagua vikundi unavyoshiriki.'),
          _groupsPage,
          optional: true,
        ),
        _Page(
          1,
          _s('Departments', 'Idara'),
          _s('Where you serve in the church.', 'Mahali unapohudumu kanisani.'),
          _departmentsPage,
          optional: true,
        ),
        _Page(
          2,
          _s('Your family', 'Familia yako'),
          _s(
            'Link the families you belong to and your role in each.',
            'Unganisha familia unazohusika nazo na nafasi yako katika kila '
                'moja.',
          ),
          _familyPage,
          optional: true,
          canNext: () => _familiesValid,
        ),
        if (_linkedFamilies.isNotEmpty)
          _Page(
            2,
            _s('Household members', 'Wanakaya'),
            _s(
              'Add children and anyone without a smartphone.',
              'Ongeza watoto na yeyote asiye na simu janja.',
            ),
            _membersPage,
            optional: true,
          ),
        _Page(
          3,
          _s('Skills', 'Ujuzi'),
          _s("What you're good at.", 'Unachokiweza vizuri.'),
          () => _chipsPage(_skillOptions, _skillIds, _customSkillCtrl,
              _s('Add a skill', 'Ongeza ujuzi'), _customSkills),
          optional: true,
        ),
        _Page(
          3,
          _s('Spiritual gifts', 'Karama za kiroho'),
          _s('Your gifts for ministry.', 'Karama zako kwa huduma.'),
          () => _chipsPage(_giftOptions, _giftIds, _customGiftCtrl,
              _s('Add a gift', 'Ongeza karama'), _customGifts),
          optional: true,
        ),
        _Page(
          3,
          _s('Talents', 'Talanta'),
          _s('Natural abilities you bring.', 'Vipaji vya asili unavyoleta.'),
          () => _chipsPage(_talentOptions, _talentIds, _customTalentCtrl,
              _s('Add a talent', 'Ongeza talanta'), _customTalents),
          optional: true,
        ),
        _Page(
          3,
          _s('Hobbies and interests', 'Mapendeleo'),
          _s('What you enjoy outside church.',
              'Unachokipenda nje ya kanisa.'),
          () => _chipsPage(_hobbyOptions, _hobbyIds, _customHobbyCtrl,
              _s('Add a hobby', 'Ongeza pendeleo'), _customHobbies),
          optional: true,
        ),
        _Page(
          4,
          _s('Education', 'Elimu'),
          _s(
            'Add each qualification. We mark your highest.',
            'Ongeza kila sifa ya elimu. Tunaweka alama kwenye ya juu zaidi.',
          ),
          _educationPage,
          optional: true,
        ),
        _Page(
          4,
          _s('Work', 'Kazi'),
          _s(
            'Helps your church connect with you and care for you.',
            'Husaidia kanisa kukuunganisha na kukuhudumia.',
          ),
          _workPage,
          optional: true,
        ),
        _Page(
          _sectionNames.length,
          _s('Review', 'Kagua'),
          _s(
            'Check your details, then complete your profile.',
            'Hakiki taarifa zako, kisha kamilisha wasifu wako.',
          ),
          _reviewPage,
          canNext: () => _requiredComplete,
        ),
      ];

  // Completion score (0..1) — drives the ring in the header
  double get _completionScore {
    double score = 0;
    const total = 14.0;
    if (_firstNameCtrl.text.trim().isNotEmpty) score++;
    if (_lastNameCtrl.text.trim().isNotEmpty) score++;
    if (_preferredUsernameCtrl.text.trim().isNotEmpty) score++;
    if (_avatarBytes != null) score++;
    if (_dob != null) score++;
    if (_genderId != null) score++;
    if (_ageGroupId != null) score++;
    if (_maritalStatusId != null) score++;
    if (_cellId != null) score++;
    if (_linkedFamilies.isNotEmpty) score++;
    if (_skillIds.isNotEmpty || _customSkills.isNotEmpty) score++;
    if (_giftIds.isNotEmpty || _customGifts.isNotEmpty) score++;
    if (_jobs.isNotEmpty ||
        _occupationCtrl.text.trim().isNotEmpty ||
        _employmentStatusId != null) score++;
    if (_bioCtrl.text.trim().isNotEmpty) score++;
    return (score / total).clamp(0, 1);
  }

  // ── Lifecycle ───────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _hydrateInitialIdentity();
    _initOptions();
    _hydrateBasics();

    // Auto-save every 25s when there are unsaved changes.
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (_hasUnsavedChanges && !_saving) _autoSave();
    });

    // Offer to resume a previous draft after first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOfferResume());
  }

  void _initOptions() {
    _genderOptions = _optionsFromJson(widget.genderOptionsJson, const [
      _Option('male', 'Male'),
      _Option('female', 'Female'),
    ]);
    _ageGroupOptions =
        _ageGroupOptionsFromJson(widget.ageGroupOptionsJson, const [
      _Option('child', 'Child (0–12)'),
      _Option('teen', 'Teen (13–17)'),
      _Option('young-adult', 'Young Adult (18–35)'),
      _Option('adult', 'Adult (36–59)'),
      _Option('senior', 'Senior (60+)'),
    ]);
    _maritalStatusOptions =
        _optionsFromJson(widget.maritalStatusOptionsJson, const [
      _Option('single', 'Single'),
      _Option('married', 'Married'),
      _Option('divorced', 'Divorced'),
      _Option('widowed', 'Widowed'),
    ]);
    _cellOptions = _optionsFromJson(widget.cellOptionsJson, const [
      _Option('morning-star', 'Morning Star'),
      _Option('cornerstone', 'Cornerstone'),
      _Option('new-life', 'New Life'),
    ]);
    _groupOptions = _optionsFromJson(widget.groupOptionsJson, const [
      _Option('men', 'Men Fellowship'),
      _Option('women', 'Women Fellowship'),
      _Option('youth', 'Youth Group'),
      _Option('choir', 'Choir'),
      _Option('intercession', 'Intercession'),
    ]);
    _departmentOptions = _optionsFromJson(widget.departmentOptionsJson, const [
      _Option('worship', 'Worship & Music'),
      _Option('children', 'Children Ministry'),
      _Option('youth', 'Youth Ministry'),
      _Option('ushering', 'Ushering'),
      _Option('media', 'Media & Tech'),
      _Option('prayer', 'Prayer Team'),
    ]);
    _familyOptions = _optionsFromJson(widget.familyOptionsJson, const [
      _Option('fam_mushi', 'The Mushi Family'),
      _Option('fam_kimaro', 'The Kimaro Family'),
      _Option('fam_mwakasege', 'The Mwakasege Family'),
      _Option('fam_juma', 'The Juma Family'),
      _Option('fam_massawe', 'The Massawe Family'),
      _Option('fam_shirima', 'The Shirima Family'),
      _Option('fam_mollel', 'The Mollel Family'),
    ]);
    _relationshipOptions =
        _optionsFromJson(widget.relationshipOptionsJson, const [
      _Option('father', 'Father'),
      _Option('mother', 'Mother'),
      _Option('son', 'Son'),
      _Option('daughter', 'Daughter'),
      _Option('husband', 'Husband'),
      _Option('wife', 'Wife'),
      _Option('brother', 'Brother'),
      _Option('sister', 'Sister'),
      _Option('other', 'Other'),
    ]);
    _educationOptions =
        _optionsFromJson(widget.educationLevelOptionsJson, const [
      _Option('primary', 'Primary'),
      _Option('secondary', 'Secondary'),
      _Option('certificate', 'Certificate'),
      _Option('diploma', 'Diploma'),
      _Option('bachelor', "Bachelor's"),
      _Option('masters', "Master's"),
      _Option('phd', 'PhD'),
    ]);
    _employmentOptions =
        _optionsFromJson(widget.employmentStatusOptionsJson, const [
      _Option('employed', 'Employed'),
      _Option('self-employed', 'Self-employed'),
      _Option('student', 'Student'),
      _Option('unemployed', 'Unemployed'),
      _Option('retired', 'Retired'),
    ]);
    _occupationOptions = _optionsFromJson(widget.occupationOptionsJson, const [
      _Option('teacher', 'Teacher'),
      _Option('doctor', 'Doctor'),
      _Option('nurse', 'Nurse'),
      _Option('engineer', 'Engineer'),
      _Option('accountant', 'Accountant'),
      _Option('business_owner', 'Business owner'),
      _Option('trader', 'Trader'),
      _Option('farmer', 'Farmer'),
      _Option('driver', 'Driver'),
      _Option('pastor', 'Pastor / minister'),
      _Option('student', 'Student'),
      _Option('homemaker', 'Homemaker'),
      _Option('other', 'Other / custom'),
    ]);
    _skillOptions = _optionsFromJson(widget.skillOptionsJson, const [
      _Option('leadership', 'Leadership'),
      _Option('communication', 'Communication'),
      _Option('teaching', 'Teaching'),
      _Option('counselling', 'Counselling'),
      _Option('media', 'Media'),
      _Option('administration', 'Administration'),
    ]);
    _giftOptions = _optionsFromJson(widget.giftOptionsJson, const [
      _Option('prophecy', 'Prophecy'),
      _Option('serving', 'Serving'),
      _Option('teaching', 'Teaching'),
      _Option('encouragement', 'Encouragement'),
      _Option('giving', 'Giving'),
      _Option('leadership', 'Leadership'),
      _Option('mercy', 'Mercy'),
      _Option('faith', 'Faith'),
    ]);
    _talentOptions = _optionsFromJson(widget.talentOptionsJson, const [
      _Option('singing', 'Singing'),
      _Option('instruments', 'Instruments'),
      _Option('writing', 'Writing'),
      _Option('photography', 'Photography'),
      _Option('drama', 'Drama'),
      _Option('design', 'Design'),
    ]);
    _hobbyOptions = _optionsFromJson(widget.hobbyOptionsJson, const [
      _Option('reading', 'Reading'),
      _Option('sports', 'Sports'),
      _Option('music', 'Music'),
      _Option('travelling', 'Travelling'),
      _Option('volunteering', 'Volunteering'),
      _Option('gardening', 'Gardening'),
    ]);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    // Flush a final snapshot synchronously-ish (fire and forget).
    if (_hasUnsavedChanges) {
      final uid = widget.userId;
      if (uid != null && uid.isNotEmpty) {
        _ProfileSession.save(userId: uid, step: _page, data: _collectDraft());
      }
    }
    _slideCtrl.dispose();
    _progressCtrl.dispose();
    _pulseCtrl.dispose();
    for (final c in [
      _firstNameCtrl,
      _middleNameCtrl,
      _lastNameCtrl,
      _preferredUsernameCtrl,
      _bioCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
      _occupationCtrl,
      _employerCtrl,
      _institutionCtrl,
      _fieldOfStudyCtrl,
      _completionYearCtrl,
      _facebookCtrl,
      _instagramCtrl,
      _twitterCtrl,
      _youtubeCtrl,
      _tiktokCtrl,
      _whatsappCtrl,
      _newFamilyNameCtrl,
      _newFamilyDescriptionCtrl,
      _customRelationshipCtrl,
      _familyMemberNameCtrl,
      _familyMemberRelationshipCtrl,
      _familyMemberContactCtrl,
      _customSkillCtrl,
      _customGiftCtrl,
      _customTalentCtrl,
      _customHobbyCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CompleteProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFirstName != widget.initialFirstName ||
        oldWidget.initialLastName != widget.initialLastName ||
        oldWidget.authEmail != widget.authEmail) {
      _hydrateInitialIdentity();
    }
  }

  // ── Navigation ──────────────────────────────────────────────────────────────
  void _goToPage(int value, {bool forward = true}) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = forward;
      _page = value.clamp(0, _pages.length - 1);
    });
    _slideCtrl.forward(from: 0);
    _progressCtrl.animateTo(_completionScore);
    // Persist a snapshot whenever the user moves between screens.
    _markDirty();
    _autoSave();
  }

  /// First screen of a section, e.g. from the progress bar or Review.
  void _goToSection(int section) {
    final i = _pages.indexWhere((p) => p.section == section);
    if (i != -1) _goToPage(i, forward: false);
  }

  void _back() {
    if (_saving) return;
    if (_page > 0) {
      _goToPage(_page - 1, forward: false);
    } else {
      _exitFlow();
    }
  }

  // ── Identity hydration ──────────────────────────────────────────────────────
  void _hydrateInitialIdentity() {
    _setIfEmpty(_firstNameCtrl, widget.initialFirstName);
    _setIfEmpty(_middleNameCtrl, widget.initialMiddleName);
    _setIfEmpty(_lastNameCtrl, widget.initialLastName);
    _setIfEmpty(
      _preferredUsernameCtrl,
      widget.initialPreferredUsername ??
          _suggestUsername(
            widget.initialFirstName,
            widget.initialLastName,
            widget.authEmail,
            widget.authPhoneNumber,
          ),
    );
    _setIfEmpty(_emailCtrl, widget.authEmail);
    _setIfEmpty(_phoneCtrl, widget.authPhoneNumber);
  }

  void _hydrateBasics() {
    _genderId ??= widget.initialGenderId;
    _dob ??= widget.initialDateOfBirth;
    _ageGroupId ??= widget.initialAgeGroupId ??
        (_dob == null ? null : _ageGroupFor(_dob!));
    if (widget.initialDobPrivacy != null) {
      _privacyByField['date_of_birth'] = widget.initialDobPrivacy!;
    }
    _avatarBytes ??= widget.initialPhotoBytes;
    _basicsKnown = _genderId != null && _ageGroupId != null;
    _namesKnown = _firstNameCtrl.text.trim().isNotEmpty &&
        _lastNameCtrl.text.trim().isNotEmpty;
  }

  /// The church's age group for a birthday, when it uses the standard ones.
  String? _ageGroupFor(DateTime dob) {
    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    final id = age <= 12
        ? 'child'
        : age <= 17
            ? 'teen'
            : age <= 35
                ? 'young-adult'
                : age <= 59
                    ? 'adult'
                    : 'senior';
    return _ageGroupOptions.any((o) => o.id == id) ? id : null;
  }

  void _setIfEmpty(TextEditingController c, String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty || c.text.isNotEmpty) return;
    c.text = v;
  }

  // ── Photo ───────────────────────────────────────────────────────────────────
  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 84,
      maxWidth: 900,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _avatarBytes = bytes;
      _uploadingImage = true;
    });
    try {
      final uid = widget.userId;
      if (uid != null && uid.isNotEmpty) {
        final bucket = widget.bucketName ?? 'profiles';
        // Delete the previous avatar so storage doesn't accumulate orphans.
        await _deletePreviousAvatar(bucket);
        final path = '$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await Supabase.instance.client.storage.from(bucket).uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(
                upsert: true,
                contentType: 'image/jpeg',
              ),
            );
        _avatarUrl =
            Supabase.instance.client.storage.from(bucket).getPublicUrl(path);
        _toast(_l.t('photo_updated'));
      }
    } catch (_) {
      _toast(_l.t('photo_pending'));
    } finally {
      _markDirty();
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  // Remove the prior avatar object from Supabase storage (best-effort).
  Future<void> _deletePreviousAvatar(String bucket) async {
    final url = _avatarUrl;
    if (url == null || url.isEmpty) return;
    try {
      // Public URL form: .../storage/v1/object/public/<bucket>/<objectPath>
      final marker = '/object/public/$bucket/';
      final idx = url.indexOf(marker);
      if (idx == -1) return;
      final objectPath = url.substring(idx + marker.length).split('?').first;
      if (objectPath.isEmpty) return;
      await Supabase.instance.client.storage.from(bucket).remove([objectPath]);
    } catch (_) {
      // Non-fatal — continue with the new upload.
    }
  }

  // ── Auto-save / resume ──────────────────────────────────────────────────────
  void _markDirty() {
    _hasUnsavedChanges = true;
  }

  Future<void> _autoSave() async {
    final uid = widget.userId;
    if (uid == null || uid.isEmpty || _isAutoSaving || !mounted) return;
    setState(() => _isAutoSaving = true);
    try {
      await _ProfileSession.save(
        userId: uid,
        step: _page,
        data: _collectDraft(),
      );
      _hasUnsavedChanges = false;
      _lastSavedAt = DateTime.now();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isAutoSaving = false);
    }
  }

  Future<void> _maybeOfferResume() async {
    final uid = widget.userId;
    if (uid == null || uid.isEmpty) return;
    final saved = await _ProfileSession.load(uid);
    if (saved == null || saved.isEmpty || !mounted) return;
    final last = await _ProfileSession.lastSaved(uid);
    // Only offer if the draft is fresh (< 7 days).
    if (last != null && DateTime.now().difference(last).inDays > 7) return;
    final savedStep = await _ProfileSession.step(uid);
    if (!mounted) return;
    final resume = await _showResumeSheet(last);
    if (resume == true) {
      _restoreDraft(saved, savedStep);
    } else if (resume == false) {
      await _ProfileSession.clear(uid);
    }
  }

  // Snapshot of every editable value (mirrors _restoreDraft).
  Map<String, dynamic> _collectDraft() {
    return {
      'firstName': _firstNameCtrl.text,
      'middleName': _middleNameCtrl.text,
      'lastName': _lastNameCtrl.text,
      'preferredUsername': _preferredUsernameCtrl.text,
      'bio': _bioCtrl.text,
      'email': _emailCtrl.text,
      'phone': _phoneCtrl.text,
      'address': _addressCtrl.text,
      'occupation': _occupationCtrl.text,
      'institution': _institutionCtrl.text,
      'fieldOfStudy': _fieldOfStudyCtrl.text,
      'completionYear': _completionYearCtrl.text,
      'facebook': _facebookCtrl.text,
      'instagram': _instagramCtrl.text,
      'twitter': _twitterCtrl.text,
      'youtube': _youtubeCtrl.text,
      'tiktok': _tiktokCtrl.text,
      'whatsapp': _whatsappCtrl.text,
      'newFamilyName': _newFamilyNameCtrl.text,
      'newFamilyDescription': _newFamilyDescriptionCtrl.text,
      'dob': _dob?.toIso8601String(),
      'anniversary': _anniversary?.toIso8601String(),
      'genderId': _genderId,
      'ageGroupId': _ageGroupId,
      'maritalStatusId': _maritalStatusId,
      'cellId': _cellId,
      'familyId': _familyId,
      'relationshipId': _relationshipId,
      'createNewFamily': _createNewFamily,
      'isFamilyHead': _isFamilyHead,
      'memberTargetFamily': _memberTargetFamily,
      'educationLevelId': _educationLevelId,
      'employmentStatusId': _employmentStatusId,
      'occupationId': _occupationId,
      'privacyByField': _privacyByField,
      'departmentIds': _departmentIds.toList(),
      'groupIds': _groupIds.toList(),
      'skillIds': _skillIds.toList(),
      'giftIds': _giftIds.toList(),
      'talentIds': _talentIds.toList(),
      'hobbyIds': _hobbyIds.toList(),
      'customSkills': _customSkills.toList(),
      'customGifts': _customGifts.toList(),
      'customTalents': _customTalents.toList(),
      'customHobbies': _customHobbies.toList(),
      'familyMembers': _familyMembers,
      'linkedFamilies': _linkedFamilies,
      'educationRecords': _educationRecords,
      'jobs': _jobs,
      'avatarUrl': _avatarUrl,
    };
  }

  void _restoreDraft(Map<String, dynamic> d, int savedStep) {
    String s(dynamic v) => v?.toString() ?? '';
    List<String> ls(dynamic v) =>
        v is List ? v.map((e) => e.toString()).toList() : const [];
    List<Map<String, dynamic>> lm(dynamic v) => v is List
        ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];

    setState(() {
      _restoring = true;
      _firstNameCtrl.text = s(d['firstName']);
      _middleNameCtrl.text = s(d['middleName']);
      _lastNameCtrl.text = s(d['lastName']);
      _preferredUsernameCtrl.text = s(d['preferredUsername']);
      _bioCtrl.text = s(d['bio']);
      _emailCtrl.text = s(d['email']);
      _phoneCtrl.text = s(d['phone']);
      _addressCtrl.text = s(d['address']);
      _occupationCtrl.text = s(d['occupation']);
      _institutionCtrl.text = s(d['institution']);
      _fieldOfStudyCtrl.text = s(d['fieldOfStudy']);
      _completionYearCtrl.text = s(d['completionYear']);
      _facebookCtrl.text = s(d['facebook']);
      _instagramCtrl.text = s(d['instagram']);
      _twitterCtrl.text = s(d['twitter']);
      _youtubeCtrl.text = s(d['youtube']);
      _tiktokCtrl.text = s(d['tiktok']);
      _whatsappCtrl.text = s(d['whatsapp']);
      _newFamilyNameCtrl.text = s(d['newFamilyName']);
      _newFamilyDescriptionCtrl.text = s(d['newFamilyDescription']);
      _dob = DateTime.tryParse(s(d['dob']));
      _anniversary = DateTime.tryParse(s(d['anniversary']));
      _genderId = d['genderId'] as String?;
      _ageGroupId = d['ageGroupId'] as String?;
      _maritalStatusId = d['maritalStatusId'] as String?;
      _cellId = d['cellId'] as String?;
      _familyId = d['familyId'] as String?;
      _relationshipId = d['relationshipId'] as String?;
      _createNewFamily = d['createNewFamily'] == true;
      _isFamilyHead = d['isFamilyHead'] == true;
      _memberTargetFamily = d['memberTargetFamily'] as String?;
      _educationLevelId = d['educationLevelId'] as String?;
      _employmentStatusId = d['employmentStatusId'] as String?;
      _occupationId = d['occupationId'] as String?;
      if (d['privacyByField'] is Map) {
        (d['privacyByField'] as Map).forEach((k, v) {
          _privacyByField[k.toString()] = v.toString();
        });
      }
      _departmentIds
        ..clear()
        ..addAll(ls(d['departmentIds']));
      _groupIds
        ..clear()
        ..addAll(ls(d['groupIds']));
      _skillIds
        ..clear()
        ..addAll(ls(d['skillIds']));
      _giftIds
        ..clear()
        ..addAll(ls(d['giftIds']));
      _talentIds
        ..clear()
        ..addAll(ls(d['talentIds']));
      _hobbyIds
        ..clear()
        ..addAll(ls(d['hobbyIds']));
      _customSkills
        ..clear()
        ..addAll(ls(d['customSkills']));
      _customGifts
        ..clear()
        ..addAll(ls(d['customGifts']));
      _customTalents
        ..clear()
        ..addAll(ls(d['customTalents']));
      _customHobbies
        ..clear()
        ..addAll(ls(d['customHobbies']));
      _familyMembers
        ..clear()
        ..addAll(lm(d['familyMembers']));
      _linkedFamilies
        ..clear()
        ..addAll(lm(d['linkedFamilies']));
      _educationRecords
        ..clear()
        ..addAll(lm(d['educationRecords']));
      _jobs
        ..clear()
        ..addAll(lm(d['jobs']));
      _avatarUrl = d['avatarUrl'] as String?;
      _page = savedStep.clamp(0, _pages.length - 1);
      _restoring = false;
      _hasUnsavedChanges = false;
    });
    _progressCtrl.animateTo(_completionScore);
    _toast(_l.t('saved'));
  }

  // ── Save ────────────────────────────────────────────────────────────────────
  Future<void> _finish() async {
    if (!_requiredComplete || _saving) return;

    setState(() => _saving = true);
    try {
      final edRec = _educationPayload();
      final topEd = _highestEducationFrom(edRec);
      final payload = {
        'id': widget.userId,
        'church_id': widget.churchId,
        'first_name': _firstNameCtrl.text.trim(),
        'middle_name': _middleNameCtrl.text.trim(),
        'last_name': _lastNameCtrl.text.trim(),
        'preferred_username': _preferredUsernameCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone_number': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'date_of_birth': _dob?.toIso8601String(),
        'age_group': _ageGroupId,
        'marriage_anniversary': _anniversary?.toIso8601String(),
        'gender': _genderId,
        'marital_status': _maritalStatusId,
        'profile_image_url': _avatarUrl,
        'cell_id': _cellId,
        'groups': _groupIds.toList(),
        'departments': _departmentIds.toList(),
        'family_id': _primaryFamily?['family_id'],
        'family_name': _primaryFamily?['family_name'],
        'family_description': _primaryFamily?['family_description'],
        'family_relationship': _primaryFamily?['relationship'],
        'is_family_head': _primaryFamily?['is_head'] == true,
        'linked_families': _familiesPayload(),
        'family_members': _allFamilyMembersPayload(),
        'education_level': _highestEducationLevelId,
        'education_records': edRec,
        'institution': topEd?['institution'],
        'field_of_study': topEd?['field_of_study'],
        'completion_year': topEd?['completion_year'],
        'employment_status': _employmentStatusId,
        'occupation': _primaryJobTitle,
        'jobs': List<Map<String, dynamic>>.from(_jobs),
        'skills': [..._skillIds, ..._customSkills].toList(),
        'spiritual_gifts': [..._giftIds, ..._customGifts].toList(),
        'talents': [..._talentIds, ..._customTalents].toList(),
        'hobbies': [..._hobbyIds, ..._customHobbies].toList(),
        'social_accounts': {
          'facebook': _facebookCtrl.text.trim(),
          'instagram': _instagramCtrl.text.trim(),
          'twitter': _twitterCtrl.text.trim(),
          'youtube': _youtubeCtrl.text.trim(),
          'tiktok': _tiktokCtrl.text.trim(),
          'whatsapp': _whatsappCtrl.text.trim(),
        },
        'visibility_by_field': Map<String, String>.from(_privacyByField),
        'profile_complete': true,
        'profile_completed_at': DateTime.now().toIso8601String(),
      };

      // The server spreads the profile over its tables (save_my_profile in
      // supabase/migrations/20261119090000_onboarding_backend.sql).
      if (widget.userId?.isNotEmpty == true) {
        await Supabase.instance.client
            .rpc('save_my_profile', params: {'p': payload});
      }
      // Profile saved to backend — clear the local draft.
      _hasUnsavedChanges = false;
      if (widget.userId?.isNotEmpty == true) {
        await _ProfileSession.clear(widget.userId!);
      }
      if (mounted) {
        await _showCelebrationDialog();
      }
      await widget.onCompleted?.call();
    } on PostgrestException catch (e) {
      if (e.message == 'username_taken') {
        _goToPage(0);
        _toast(_s('That username is taken. Try another.',
            'Jina hilo la mtumiaji limeshachukuliwa. Jaribu lingine.'));
      } else {
        _toast(_l.t('save_failed'));
      }
    } catch (_) {
      _toast(_l.t('save_failed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ── Celebration dialog ──────────────────────────────────────────────────────
  Future<void> _showCelebrationDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: _cfSurface(context),
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated celebratory badge
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_cfPrimary(context), _accentBright],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _cfPrimary(context).withOpacity(0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.celebration_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _l.t('complete_celebrate'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _cfText(context),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _l.t('complete_celebrate_sub'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _cfMuted(context),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: _cfPrimary(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _l.t('continue_to_app'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Resume sheet ────────────────────────────────────────────────────────────
  Future<bool?> _showResumeSheet(DateTime? last) {
    String ago() {
      if (last == null) return '';
      final d = DateTime.now().difference(last);
      if (d.inMinutes < 1) return _l.isSwahili ? 'sasa hivi' : 'just now';
      if (d.inHours < 1)
        return _l.isSwahili
            ? 'dakika ${d.inMinutes} zilizopita'
            : '${d.inMinutes}m ago';
      if (d.inDays < 1)
        return _l.isSwahili
            ? 'saa ${d.inHours} zilizopita'
            : '${d.inHours}h ago';
      return _l.isSwahili ? 'siku ${d.inDays} zilizopita' : '${d.inDays}d ago';
    }

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: _softPrimary(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.history_rounded,
                  color: _cfPrimary(context),
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _l.t('resume_title'),
                style: TextStyle(
                  color: _cfText(context),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _l.t('resume_body'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _cfMuted(context),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              if (last != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _cfBg(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${_l.isSwahili ? 'Imehifadhiwa' : 'Saved'} ${ago()}',
                    style: TextStyle(
                      color: _cfMuted(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        foregroundColor: _cfMuted(context),
                        side: BorderSide(color: _cfLine(context)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(_l.t('resume_startover')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(_l.t('resume_continue')),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        backgroundColor: _cfPrimary(context),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Review ──────────────────────────────────────────────────────────────────
  Widget _reviewPage() {
    final fullName = [
      _firstNameCtrl.text.trim(),
      _middleNameCtrl.text.trim(),
      _lastNameCtrl.text.trim(),
    ].where((p) => p.isNotEmpty).join(' ');
    final socials = <String>[
      if (_whatsappCtrl.text.trim().isNotEmpty) 'WhatsApp',
      if (_facebookCtrl.text.trim().isNotEmpty) 'Facebook',
      if (_instagramCtrl.text.trim().isNotEmpty) 'Instagram',
      if (_twitterCtrl.text.trim().isNotEmpty) 'X',
      if (_youtubeCtrl.text.trim().isNotEmpty) 'YouTube',
      if (_tiktokCtrl.text.trim().isNotEmpty) 'TikTok',
    ];
    List<String> picked(List<_Option> options, Set<String> ids,
            [Set<String> custom = const {}]) =>
        [...ids.map((id) => _l.tr(_labelFor(options, id) ?? id)), ...custom];
    String label(List<_Option> options, String? id) =>
        id == null ? '' : _l.tr(_labelFor(options, id) ?? id);

    final missing = <String>[
      if (!_identityValid) _s('name and username', 'jina na jina la mtumiaji'),
      if (_genderId == null || _ageGroupId == null)
        _s('gender and age group', 'jinsia na kundi la umri'),
      if (_cellId == null) _s('your cell', 'seli yako'),
      if (!_familiesValid)
        _s('your role in each family', 'nafasi yako katika kila familia'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              '${_s('Still needed', 'Bado inahitajika')}: '
              '${missing.join(', ')}',
              style: const TextStyle(
                color: _red,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        _reviewSection(_s('Personal', 'Binafsi'), 0, [
          _reviewKV(_s('Name', 'Jina'), fullName),
          _reviewKV(
            _s('Username', 'Jina la mtumiaji'),
            _preferredUsernameCtrl.text.trim().isEmpty
                ? ''
                : '@${_preferredUsernameCtrl.text.trim()}',
          ),
          _reviewKV(_s('Gender', 'Jinsia'), label(_genderOptions, _genderId)),
          _reviewKV(
            _s('Date of birth', 'Tarehe ya kuzaliwa'),
            _dob == null ? '' : _formatDate(_dob!),
          ),
          _reviewKV(
            _s('Age group', 'Kundi la umri'),
            label(_ageGroupOptions, _ageGroupId),
          ),
          _reviewKV(
            _s('Marital status', 'Hali ya ndoa'),
            label(_maritalStatusOptions, _maritalStatusId),
          ),
          _reviewKV(_s('Phone', 'Simu'), _phoneCtrl.text.trim()),
          _reviewKV(_s('Email', 'Barua pepe'), _emailCtrl.text.trim()),
          _reviewKV(_s('Address', 'Anwani'), _addressCtrl.text.trim()),
          _reviewKV(_s('Social', 'Mitandao'), socials.join(', ')),
        ]),
        _reviewSection(_s('Church', 'Kanisa'), 1, [
          _reviewKV(_s('Cell', 'Seli'), label(_cellOptions, _cellId)),
          _reviewKV(
            _s('Groups', 'Vikundi'),
            picked(_groupOptions, _groupIds).join(', '),
          ),
          _reviewKV(
            _s('Departments', 'Idara'),
            picked(_departmentOptions, _departmentIds).join(', '),
          ),
        ]),
        _reviewSection(_s('Family', 'Familia'), 2, [
          for (final f in _linkedFamilies)
            _reviewKV(
              (f['family_name'] ?? 'Family').toString(),
              [
                label(_relationshipOptions, f['relationship']?.toString()),
                if (f['is_head'] == true) _s('Head', 'Kiongozi'),
                if (((f['members'] as List?)?.length ?? 0) > 0)
                  '${(f['members'] as List).length} '
                      '${_s('members', 'wanakaya')}',
              ].where((p) => p.isNotEmpty).join(' · '),
            ),
        ]),
        _reviewSection(_s('Gifts', 'Karama'), 3, [
          _reviewKV(
            _s('Skills', 'Ujuzi'),
            picked(_skillOptions, _skillIds, _customSkills).join(', '),
          ),
          _reviewKV(
            _s('Spiritual gifts', 'Karama'),
            picked(_giftOptions, _giftIds, _customGifts).join(', '),
          ),
          _reviewKV(
            _s('Talents', 'Talanta'),
            picked(_talentOptions, _talentIds, _customTalents).join(', '),
          ),
          _reviewKV(
            _s('Hobbies', 'Mapendeleo'),
            picked(_hobbyOptions, _hobbyIds, _customHobbies).join(', '),
          ),
        ]),
        _reviewSection(_s('Work', 'Kazi'), 4, [
          _reviewKV(
            _s('Employment', 'Ajira'),
            label(_employmentOptions, _employmentStatusId),
          ),
          for (final j in _jobs)
            _reviewKV(
              j['is_primary'] == true
                  ? _s('Main job', 'Kazi kuu')
                  : _s('Job', 'Kazi'),
              [
                (j['title'] ?? '').toString(),
                (j['employer'] ?? '').toString(),
              ].where((p) => p.isNotEmpty).join(' · '),
            ),
          for (final e in _educationRecords.asMap().entries)
            _reviewKV(
              e.key == _highestEducationIndex
                  ? _s('Education (highest)', 'Elimu (ya juu)')
                  : _s('Education', 'Elimu'),
              [
                _l.tr((e.value['level_label'] ?? '').toString()),
                (e.value['field_of_study'] ?? '').toString(),
                (e.value['institution'] ?? '').toString(),
              ].where((p) => p.isNotEmpty).join(' · '),
            ),
        ]),
      ],
    );
  }

  // One section of Review, with Edit to jump back to it.
  Widget _reviewSection(String title, int section, List<Widget?> rows) {
    final visible = rows.whereType<Widget>().toList();
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _cfLine(context))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: _cfMuted(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _goToSection(section),
                style: TextButton.styleFrom(
                  foregroundColor: _cfPrimary(context),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(_s('Edit', 'Hariri')),
              ),
            ],
          ),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                _s('Nothing added', 'Hakuna kilichoongezwa'),
                style: TextStyle(color: _cfMuted(context), fontSize: 14.5),
              ),
            )
          else
            ...visible,
        ],
      ),
    );
  }

  // A label/value line; null when there is no value, so it isn't shown.
  Widget? _reviewKV(String label, String value) {
    if (value.trim().isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: _cfMuted(context), fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: _cfText(context),
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    _l = _L10n(context);
    final size = MediaQuery.sizeOf(context);

    final brand = _Brand.derive(
      primary: widget.primaryBrandColor ?? _p,
      secondary: widget.secondaryBrandColor ?? _accent,
      semantic: widget.semanticColor,
      tertiary: widget.semanticColor,
      darkBgOverride: widget.primaryBackgroundColor,
      lightBgOverride: widget.secondaryBackgroundColor,
    );

    // Follow the system brightness so the screen feels native in both themes,
    // matching the Home design system.
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final brightness = platformDark ? Brightness.dark : Brightness.light;
    final bg = platformDark ? brand.darkBg : brand.lightBg;
    final surface = platformDark ? brand.darkSurface : Colors.white;
    final textColor = platformDark ? const Color(0xFFF0F8FA) : _g900;

    return _BrandScope(
      brand: brand,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          brightness: brightness,
          scaffoldBackgroundColor: bg,
          canvasColor: surface,
          colorScheme: ColorScheme.fromSeed(
            seedColor: brand.primary,
            brightness: brightness,
            surface: surface,
          ),
          textTheme: const TextTheme().apply(
            bodyColor: textColor,
            displayColor: textColor,
          ),
          iconTheme: IconThemeData(color: textColor),
        ),
        child: Builder(
          builder: (ctx) => DefaultTextStyle.merge(
            style: TextStyle(color: _cfText(context)),
            child: _buildScreen(size),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(Size size) {
    final pages = _pages;
    final index = _page.clamp(0, pages.length - 1);
    final page = pages[index];
    return SizedBox(
      width: widget.width ?? size.width,
      height: widget.height ?? size.height,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: Scaffold(
          backgroundColor: _cfBg(context),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    _buildTopBar(page, index == pages.length - 1),
                    _buildProgress(pages, index),
                    Expanded(
                      child: AnimatedSwitcher(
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
                        child: _PageShell(
                          key: ValueKey(index),
                          title: page.title,
                          subtitle: page.subtitle,
                          child: page.build(),
                        ),
                      ),
                    ),
                    _buildNavigation(
                      index == pages.length - 1,
                      skippable: page.optional,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(_Page page, bool isLast) {
    final status = _isAutoSaving
        ? _l.t('autosaving')
        : (!_hasUnsavedChanges && _lastSavedAt != null)
            ? _l.t('saved')
            : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: _page == 0 ? _l.t('save_exit') : _l.t('back'),
            onPressed: _saving ? null : _back,
            icon: Icon(
              _page == 0 ? Icons.close_rounded : Icons.arrow_back_rounded,
              color: _cfText(context),
            ),
          ),
          const Spacer(),
          if (status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                status,
                style: TextStyle(color: _cfMuted(context), fontSize: 12.5),
              ),
            ),
        ],
      ),
    );
  }

  // Five sections; the current one fills as you move through its screens.
  Widget _buildProgress(List<_Page> pages, int index) {
    final section = pages[index].section;
    final inSection = [
      for (var i = 0; i < pages.length; i++)
        if (pages[i].section == section) i,
    ];
    final within = inSection.indexOf(index);
    final isReview = section >= _sectionNames.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 2, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < _sectionNames.length; i++) ...[
                Expanded(
                  child: _SectionBar(
                    fill: i < section
                        ? 1
                        : i == section
                            ? (within + 1) / inSection.length
                            : 0,
                    onTap: i < section ? () => _goToSection(i) : null,
                  ),
                ),
                if (i < _sectionNames.length - 1) const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                (isReview
                        ? _s('Review', 'Kagua')
                        : _s(_sectionNames[section].$1,
                            _sectionNames[section].$2))
                    .toUpperCase(),
                style: TextStyle(
                  color: _cfPrimary(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              if (!isReview)
                Text(
                  '${within + 1} / ${inSection.length}',
                  style: TextStyle(
                    color: _cfMuted(context),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PAGES: one subsection per screen
  // ──────────────────────────────────────────────────────────────────────────
  static const _gap = SizedBox(height: 16);

  Widget _profilePage() {
    final fullName = [
      _firstNameCtrl.text.trim(),
      _middleNameCtrl.text.trim(),
      _lastNameCtrl.text.trim(),
    ].where((p) => p.isNotEmpty).join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: _AvatarPicker(
            bytes: _avatarBytes,
            initials: _initials(fullName),
            busy: _uploadingImage,
            onTap: _pickPhoto,
          ),
        ),
        if (_namesKnown) ...[
          const SizedBox(height: 14),
          Center(
            child: Text(
              fullName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _cfText(context),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
        if (!_namesKnown) ...[
          _field(_firstNameCtrl, _s('First name', 'Jina la kwanza'),
              required: true),
          _gap,
          _field(_middleNameCtrl, _s('Middle name', 'Jina la kati')),
          _gap,
          _field(_lastNameCtrl, _s('Surname', 'Jina la ukoo'), required: true),
          _gap,
        ],
        _field(
          _preferredUsernameCtrl,
          _s('Username', 'Jina la mtumiaji'),
          required: true,
        ),
        _gap,
        _field(
          _bioCtrl,
          _s('Short bio', 'Wasifu mfupi'),
          maxLines: 3,
          helperText: _s('A line or two about you',
              'Mstari mmoja au miwili kukuhusu'),
        ),
      ],
    );
  }

  Widget _basicsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SegmentedOptions(
          label: _s('Gender', 'Jinsia'),
          required: true,
          options: _genderOptions,
          value: _genderId,
          onChanged: (v) => setState(() {
            _genderId = v;
            _markDirty();
          }),
        ),
        const SizedBox(height: 32),
        _Label(label: _s('Date of birth', 'Tarehe ya kuzaliwa')),
        const SizedBox(height: 10),
        _DateTile(
          label: _s('Choose date', 'Chagua tarehe'),
          date: _dob,
          onTap: () async {
            final picked = await _pickDate(
              _dob,
              earliest: DateTime(1900),
              latest: DateTime.now(),
            );
            if (picked == null) return;
            setState(() {
              _dob = picked;
              _ageGroupId = _ageGroupFor(picked) ?? _ageGroupId;
              _markDirty();
            });
          },
        ),
        if (_dob != null) _BirthdayCountdown(dob: _dob!),
        _visibility('date_of_birth'),
        const SizedBox(height: 32),
        _SegmentedOptions(
          label: _s('Age group', 'Kundi la umri'),
          required: true,
          options: _ageGroupOptions,
          value: _ageGroupId,
          onChanged: (v) => setState(() {
            _ageGroupId = v;
            _markDirty();
          }),
        ),
      ],
    );
  }

  Widget _maritalPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SegmentedOptions(
          label: '',
          options: _maritalStatusOptions
              .map((o) => _Option(o.id, _l.tr(o.label)))
              .toList(),
          value: _maritalStatusId,
          onChanged: (v) => setState(() {
            _maritalStatusId = v;
            _markDirty();
          }),
        ),
        if (_maritalStatusId == 'married') ...[
          const SizedBox(height: 32),
          _Label(label: _s('Wedding anniversary', 'Kumbukumbu ya ndoa')),
          const SizedBox(height: 10),
          _DateTile(
            label: _s('Choose date', 'Chagua tarehe'),
            date: _anniversary,
            onTap: () async {
              final picked = await _pickDate(
                _anniversary,
                earliest: DateTime(1900),
                latest: DateTime.now(),
              );
              if (picked != null) {
                setState(() {
                  _anniversary = picked;
                  _markDirty();
                });
              }
            },
          ),
        ],
        const SizedBox(height: 8),
        _visibility('marital_status', also: const ['anniversary']),
      ],
    );
  }

  Widget _contactPage() {
    final fromLogin =
        _s('From your login account', 'Kutoka akaunti yako ya kuingia');
    final hasPhone = widget.authPhoneNumber?.trim().isNotEmpty ?? false;
    final hasEmail = widget.authEmail?.trim().isNotEmpty ?? false;
    return Column(
      children: [
        _field(
          _phoneCtrl,
          _s('Phone number', 'Namba ya simu'),
          keyboardType: TextInputType.phone,
          readOnly: widget.lockAuthPhone && hasPhone,
          helperText: hasPhone ? fromLogin : null,
        ),
        _gap,
        _field(
          _emailCtrl,
          _s('Email address', 'Barua pepe'),
          keyboardType: TextInputType.emailAddress,
          readOnly: widget.lockAuthEmail && hasEmail,
          helperText: hasEmail ? fromLogin : null,
        ),
        _gap,
        _field(
          _addressCtrl,
          _s('Where you live', 'Unapoishi'),
          hint: _s('Street, area, town', 'Mtaa, eneo, mji'),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _socialPage() {
    return Column(
      children: [
        _SocialField(
          ctrl: _whatsappCtrl,
          platform: 'WhatsApp',
          icon: FontAwesomeIcons.whatsapp,
          hint: '+255 7XX XXX XXX',
          keyboardType: TextInputType.phone,
        ),
        _gap,
        _SocialField(
          ctrl: _facebookCtrl,
          platform: 'Facebook',
          icon: FontAwesomeIcons.facebookF,
          hint: _s('Your Facebook username', 'Jina lako la Facebook'),
        ),
        _gap,
        _SocialField(
          ctrl: _instagramCtrl,
          platform: 'Instagram',
          icon: FontAwesomeIcons.instagram,
          hint: '@yourhandle',
        ),
        _gap,
        _SocialField(
          ctrl: _twitterCtrl,
          platform: 'X',
          icon: FontAwesomeIcons.xTwitter,
          hint: '@yourhandle',
        ),
        _gap,
        _SocialField(
          ctrl: _youtubeCtrl,
          platform: 'YouTube',
          icon: FontAwesomeIcons.youtube,
          hint: 'youtube.com/@channel',
        ),
        _gap,
        _SocialField(
          ctrl: _tiktokCtrl,
          platform: 'TikTok',
          icon: FontAwesomeIcons.tiktok,
          hint: '@yourhandle',
        ),
      ],
    );
  }

  Widget _cellPage() {
    return _SingleChoiceList(
      label: '',
      options: _cellOptions,
      value: _cellId,
      icon: Icons.groups_3_rounded,
      required: true,
      onChanged: (v) => setState(() {
        _cellId = v;
        _markDirty();
      }),
    );
  }

  Widget _groupsPage() {
    return _ChipSelector(
      label: '',
      options: _groupOptions,
      values: _groupIds,
      onToggle: (id) => setState(() {
        _toggle(_groupIds, id);
        _markDirty();
      }),
    );
  }

  Widget _departmentsPage() {
    return _ChipSelector(
      label: '',
      options: _departmentOptions,
      values: _departmentIds,
      onToggle: (id) => setState(() {
        _toggle(_departmentIds, id);
        _markDirty();
      }),
    );
  }

  Widget _familyPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _BigChoiceButton(
                icon: Icons.search_rounded,
                label: _s('Find family', 'Tafuta familia'),
                onTap: _openSelectFamilySheet,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BigChoiceButton(
                icon: Icons.add_rounded,
                label: _s('New family', 'Familia mpya'),
                onTap: _openCreateFamilySheet,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_linkedFamilies.isEmpty)
          Text(
            _s(
              'No family added yet. This is optional, but it helps pastoral '
                  'care.',
              'Bado hujaongeza familia. Si lazima, lakini inasaidia huduma ya '
                  'kichungaji.',
            ),
            style: TextStyle(
              color: _cfMuted(context),
              fontSize: 14,
              height: 1.4,
            ),
          )
        else
          for (var i = 0; i < _linkedFamilies.length; i++)
            _familyRow(i, _linkedFamilies[i]),
      ],
    );
  }

  Widget _familyRow(int i, Map<String, dynamic> fam) {
    final rel = _l.tr(
      _labelFor(_relationshipOptions, fam['relationship']?.toString()) ??
          (fam['relationship']?.toString() ?? ''),
    );
    final isHead = fam['is_head'] == true;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _cfLine(context))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _softPrimary(context),
            child: Icon(
              Icons.home_outlined,
              color: _cfPrimary(context),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: InkWell(
              onTap: () => _openRelationshipForm(i),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (fam['family_name'] ?? 'Family').toString(),
                    style: TextStyle(
                      color: _cfText(context),
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    rel.isEmpty
                        ? _s('Set your role in this family',
                            'Weka nafasi yako katika familia hii')
                        : '${_s('You', 'Wewe')}: $rel'
                            '${isHead ? ' · ${_s('Head', 'Kiongozi')}' : ''}',
                    style: TextStyle(
                      color: rel.isEmpty
                          ? _cfPrimary(context)
                          : _cfMuted(context),
                      fontSize: 13.5,
                      fontWeight:
                          rel.isEmpty ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: _s('Edit role', 'Hariri nafasi'),
            onPressed: () => _openRelationshipForm(i),
            icon: Icon(Icons.edit_outlined, size: 20, color: _cfMuted(context)),
          ),
          IconButton(
            tooltip: _s('Remove', 'Ondoa'),
            onPressed: () => setState(() {
              _linkedFamilies.removeAt(i);
              _markDirty();
            }),
            icon: Icon(Icons.close_rounded, size: 20, color: _cfMuted(context)),
          ),
        ],
      ),
    );
  }

  Widget _membersPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _linkedFamilies.length; i++) ...[
          if (i > 0) const SizedBox(height: 28),
          _Label(label: (_linkedFamilies[i]['family_name'] ?? '').toString()),
          const SizedBox(height: 4),
          for (final entry
              in ((_linkedFamilies[i]['members'] as List?) ?? const [])
                  .asMap()
                  .entries)
            _MemberTile(
              name: ((entry.value as Map)['full_name'] ?? '').toString(),
              subtitle: [
                ((entry.value as Map)['relationship'] ?? '').toString(),
                ((entry.value as Map)['contact'] ?? '').toString(),
              ].where((p) => p.isNotEmpty).join(' · '),
              isChurchMember: (entry.value as Map)['is_church_member'] == true,
              onRemove: () => setState(() {
                final members = _linkedFamilies[i]['members'] as List;
                members.removeAt(entry.key);
                _markDirty();
              }),
            ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => _openAddMemberSheet(i),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(_s('Add a member', 'Ongeza mwanakaya')),
            style: TextButton.styleFrom(
              foregroundColor: _cfPrimary(context),
              padding: EdgeInsets.zero,
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _chipsPage(
    List<_Option> options,
    Set<String> values,
    TextEditingController ctrl,
    String addLabel,
    Set<String> custom,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ChipSelector(
          label: '',
          options:
              options.map((o) => _Option(o.id, _l.tr(o.label))).toList(),
          values: values,
          onToggle: (id) => setState(() {
            _toggle(values, id);
            _markDirty();
          }),
        ),
        const SizedBox(height: 28),
        _customEntry(ctrl, addLabel, custom),
      ],
    );
  }

  Widget _educationPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_educationEditor(), _visibility('education')],
    );
  }

  Widget _workPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SingleChoiceList(
          label: _s('Employment status', 'Hali ya ajira'),
          options: _employmentOptions
              .map((o) => _Option(o.id, _l.tr(o.label)))
              .toList(),
          value: _employmentStatusId,
          icon: Icons.work_outline_rounded,
          onChanged: (v) => setState(() {
            _employmentStatusId = v;
            _markDirty();
          }),
        ),
        const SizedBox(height: 24),
        _jobsEditor(),
        _visibility('employment_status', also: const ['occupation']),
      ],
    );
  }

  // "Who can see this" with the privacy picker, under a field.
  Widget _visibility(String key, {List<String> also = const []}) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Icon(Icons.visibility_outlined, size: 17, color: _cfMuted(context)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _s('Who can see this', 'Nani anaweza kuona'),
              style: TextStyle(color: _cfMuted(context), fontSize: 14),
            ),
          ),
          _CompactPrivacyPicker(
            value: _privacyByField[key] ?? 'members',
            onChanged: (v) => setState(() {
              _privacyByField[key] = v;
              for (final k in also) {
                _privacyByField[k] = v;
              }
              _markDirty();
            }),
          ),
        ],
      ),
    );
  }

  // Open the searchable sheet to pick an existing family.
  void _openSelectFamilySheet() {
    final available = _familyOptions
        .where((o) => o.id != 'none')
        .where(
          (o) =>
              !_linkedFamilies.any((f) => f['family_id']?.toString() == o.id),
        )
        .toList();
    if (available.isEmpty) {
      _toast('No more families available to select.');
      return;
    }
    var query = '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final filtered = available
              .where((o) => o.label.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 16,
                bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetHandle(title: 'Select family'),
                  const SizedBox(height: 12),
                  _SearchBox(
                    hint: 'Search families',
                    onChanged: (t) => setModal(() => query = t),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final o = filtered[idx];
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            _addExistingFamily(o.id, o.label);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: _cfSurface(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _cfLine(context)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.family_restroom_rounded,
                                  color: _cfPrimary(ctx),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    o.label,
                                    style: TextStyle(
                                      color: _cfText(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Icon(Icons.add_rounded,
                                    color: _cfMuted(context)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Open the create-new-family sheet.
  void _openCreateFamilySheet() {
    _newFamilyNameCtrl.clear();
    _newFamilyDescriptionCtrl.clear();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: _cfLine(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Create new family',
                  style: TextStyle(
                    color: _cfText(context),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: _cfMuted(context)),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            Text(
              "Create a new family if it doesn't exist yet",
              style: TextStyle(color: _cfMuted(context), fontSize: 13),
            ),
            const SizedBox(height: 16),
            _field(
              _newFamilyNameCtrl,
              'Family name',
              required: true,
              hint: 'e.g. The Mushi Family',
            ),
            const SizedBox(height: 12),
            _field(
              _newFamilyDescriptionCtrl,
              'Description (optional)',
              maxLines: 2,
              hint: 'A short note about this household',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      foregroundColor: _cfPrimary(context),
                      side: BorderSide(color: _cfLine(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (_newFamilyNameCtrl.text.trim().isEmpty) {
                        _toast('Enter a family name.');
                        return;
                      }
                      Navigator.of(ctx).pop();
                      _addNewFamily();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      backgroundColor: _cfPrimary(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Save family'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Add an existing family then prompt for the user's relationship.
  void _addExistingFamily(String familyId, String familyName) {
    setState(() {
      _linkedFamilies.add({
        'family_id': familyId,
        'family_name': familyName,
        'family_description': null,
        'relationship': null,
        'is_head': false,
        'is_new': false,
        'members': <Map<String, dynamic>>[],
      });
      _markDirty();
    });
    _toast('Family added');
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openRelationshipForm(_linkedFamilies.length - 1),
    );
  }

  // Add a newly created family then prompt for the user's relationship.
  void _addNewFamily() {
    final name = _newFamilyNameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _linkedFamilies.add({
        'family_id': null,
        'family_name': name,
        'family_description': _newFamilyDescriptionCtrl.text.trim(),
        'relationship': null,
        'is_head': false,
        'is_new': true,
        'members': <Map<String, dynamic>>[],
      });
      _newFamilyNameCtrl.clear();
      _newFamilyDescriptionCtrl.clear();
      _markDirty();
    });
    _toast('New family added');
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openRelationshipForm(_linkedFamilies.length - 1),
    );
  }

  // Sheet to set the current user's relationship to a specific family.
  Future<void> _openRelationshipForm(int familyIndex) async {
    if (familyIndex < 0 || familyIndex >= _linkedFamilies.length) return;
    final fam = _linkedFamilies[familyIndex];
    final familyName = (fam['family_name'] ?? 'this family').toString();
    String? relationship = fam['relationship']?.toString();
    bool isHead = fam['is_head'] == true;
    final customCtrl = TextEditingController(
      text: (relationship != null &&
              _relationshipOptions.every((o) => o.id != relationship))
          ? relationship
          : '',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final isOther = relationship == 'other';
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: _cfLine(ctx),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Text(
                  'Your relationship to family',
                  style: TextStyle(
                    color: _cfText(ctx),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Set your role in the "$familyName" family so others understand your place in the household.',
                  style: TextStyle(color: _cfMuted(ctx), fontSize: 13),
                ),
                const SizedBox(height: 16),
                _SegmentedOptions(
                  label: 'Relationship',
                  required: true,
                  options: _relationshipOptions,
                  value: relationship,
                  onChanged: (v) => setModal(() => relationship = v),
                ),
                if (isOther) ...[
                  const SizedBox(height: 10),
                  _field(customCtrl, 'Describe relationship'),
                ],
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isHead,
                  activeColor: _cfPrimary(ctx),
                  dense: true,
                  title: Text(
                    'I am the head of this family',
                    style: TextStyle(
                      color: _cfText(ctx),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  onChanged: (v) => setModal(() => isHead = v ?? false),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (relationship == null) {
                        _toast('Choose your relationship.');
                        return;
                      }
                      setState(() {
                        _linkedFamilies[familyIndex]['relationship'] =
                            relationship == 'other'
                                ? customCtrl.text.trim()
                                : relationship;
                        _linkedFamilies[familyIndex]['is_head'] = isHead;
                        _markDirty();
                      });
                      Navigator.of(ctx).pop();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: _cfPrimary(ctx),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Save relationship'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    customCtrl.dispose();
  }

  // Open a bottom sheet to add a household member to a specific family.
  Future<void> _openAddMemberSheet(int familyIndex) async {
    final fam = _linkedFamilies[familyIndex];
    final familyName =
        (fam['family_name'] ?? fam['name'] ?? 'this family').toString();
    final nameCtrl = TextEditingController();
    final relCtrl = TextEditingController();
    String? relationId;
    final contactCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: _cfLine(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _softPrimary(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.person_add_alt_1_rounded,
                      color: _cfPrimary(context),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add family member',
                          style: TextStyle(
                            color: _cfText(context),
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'to $familyName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _cfPrimary(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: _cfMuted(context)),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _InfoNote(
                icon: Icons.lightbulb_outline_rounded,
                text:
                    'Only add people who will NOT register themselves — e.g. children or relatives without a smartphone. Registered church members link automatically during their own registration.',
                color: _softWarn(context),
                borderColor: _warning,
                iconColor: _warning,
              ),
              const SizedBox(height: 14),
              _field(nameCtrl, 'Full name', hint: "Member's full name"),
              const SizedBox(height: 10),
              // Same option list as "Your relationship to family", so the
              // two relationship pickers in this flow behave the same way.
              _SingleSelectField(
                label: 'Relationship',
                options: _relationshipOptions,
                value: relationId,
                icon: Icons.people_alt_rounded,
                onChanged: (v) => setModal(() => relationId = v),
              ),
              if (relationId == 'other') ...[
                const SizedBox(height: 10),
                _field(
                  relCtrl,
                  'Describe relationship',
                  hint: 'e.g. Grandparent, Cousin, Guardian',
                ),
              ],
              const SizedBox(height: 10),
              _field(
                contactCtrl,
                'Contact (optional)',
                hint: 'Phone number, if any',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) {
                      _toast('Enter the member name first.');
                      return;
                    }
                    setState(() {
                      final members =
                          (_linkedFamilies[familyIndex]['members'] as List?) ??
                              [];
                      members.add({
                        'full_name': name,
                        'relationship': relationId == 'other'
                            ? relCtrl.text.trim()
                            : (_labelFor(_relationshipOptions, relationId) ??
                                ''),
                        'contact': contactCtrl.text.trim(),
                        'is_church_member': false,
                      });
                      _linkedFamilies[familyIndex]['members'] = members;
                      _markDirty();
                    });
                    Navigator.of(ctx).pop();
                    _toast('Member added to $familyName');
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Add member'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: _cfPrimary(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    relCtrl.dispose();
    contactCtrl.dispose();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // STEP 3 — Gifts
  // ──────────────────────────────────────────────────────────────────────────
  // ── Jobs editor — a member can hold multiple jobs ─────────────────────────
  Widget _jobsEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Divider(color: _cfLine(context)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                'Jobs / occupations',
                style: TextStyle(
                  color: _cfText(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_jobs.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _softPrimary(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_jobs.length}',
                  style: TextStyle(
                    color: _cfPrimary(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Choose from the list first. If you cannot find it, choose Other / custom.',
          style: TextStyle(color: _cfMuted(context), fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 10),

        // Added jobs appear above the input.
        ..._jobs.asMap().entries.map((e) {
          final j = e.value;
          final isPrimary = j['is_primary'] == true;
          final title = (j['title'] ?? '').toString();
          final org = (j['employer'] ?? '').toString();
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    isPrimary ? _softPrimary(context) : _softPrimary(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isPrimary
                      ? _cfPrimary(context).withOpacity(0.5)
                      : _cfPrimary(context).withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        isPrimary ? _cfPrimary(context) : _cfPrimary(context),
                    child: const Icon(
                      Icons.work_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title.isEmpty ? 'Job' : title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _cfText(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (isPrimary) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _cfPrimary(context),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Primary',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (org.isNotEmpty)
                          Text(
                            org,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: _cfMuted(context), fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  if (!isPrimary)
                    IconButton(
                      tooltip: 'Make primary',
                      icon: Icon(
                        Icons.star_outline_rounded,
                        color: _cfPrimary(context),
                        size: 20,
                      ),
                      onPressed: () => setState(() {
                        for (final job in _jobs) {
                          job['is_primary'] = false;
                        }
                        j['is_primary'] = true;
                        _markDirty();
                      }),
                    ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: _cfMuted(context),
                      size: 20,
                    ),
                    onPressed: () => setState(() {
                      final wasPrimary = _jobs[e.key]['is_primary'] == true;
                      _jobs.removeAt(e.key);
                      // Keep a primary if any jobs remain.
                      if (wasPrimary && _jobs.isNotEmpty) {
                        _jobs.first['is_primary'] = true;
                      }
                      _markDirty();
                    }),
                  ),
                ],
              ),
            ),
          );
        }),

        // Input row for a new job.
        _SingleChoiceList(
          label: 'Job / occupation',
          options: _occupationOptions,
          value: _occupationId,
          icon: Icons.work_rounded,
          onChanged: (v) => setState(() {
            _occupationId = v;
            if (v != 'other') {
              _occupationCtrl.text = _labelFor(_occupationOptions, v) ?? '';
            } else {
              _occupationCtrl.clear();
            }
            _markDirty();
          }),
        ),
        if (_occupationId == 'other') ...[
          const SizedBox(height: 10),
          _field(
            _occupationCtrl,
            'Custom job / occupation',
            hint: 'e.g. Tailor, Barber, Event planner',
          ),
        ],
        const SizedBox(height: 10),
        _field(
          _employerCtrl,
          'Employer / business (optional)',
          hint: 'Where you work, if any',
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _addJob,
            icon: const Icon(Icons.add_business_rounded),
            label: Text(_jobs.isEmpty ? 'Add job' : 'Add another job'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: _cfPrimary(context),
              side: BorderSide(color: _cfPrimary(context), width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Education editor — records only; highest level derived automatically ────
  Widget _educationEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_educationRecords.isNotEmpty) ...[
          _educationHighestSummary(),
          const SizedBox(height: 10),
        ],

        // Existing records appear above the input.
        ..._educationRecords.asMap().entries.map((e) {
          final r = e.value;
          final isHighest = e.key == _highestEducationIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    isHighest ? _softPrimary(context) : _softPrimary(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isHighest
                      ? _cfPrimary(context).withOpacity(0.5)
                      : _cfPrimary(context).withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        isHighest ? _cfPrimary(context) : _cfPrimary(context),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${r['level_label'] ?? 'Education'}'
                                '${r['field_of_study']?.toString().isNotEmpty == true ? ' — ${r['field_of_study']}' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _cfText(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (isHighest) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _cfPrimary(context),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Highest',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          [
                            r['institution'],
                            r['in_progress'] == true
                                ? 'In progress'
                                : r['completion_year'],
                          ]
                              .where(
                                (s) => s != null && s.toString().isNotEmpty,
                              )
                              .join(' · '),
                          style:
                              TextStyle(color: _cfMuted(context), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: _cfMuted(context),
                      size: 20,
                    ),
                    onPressed: () => setState(() {
                      _educationRecords.removeAt(e.key);
                      _markDirty();
                    }),
                  ),
                ],
              ),
            ),
          );
        }),

        // New record input.
        _SegmentedOptions(
          label: 'Qualification level',
          required: true,
          options: _educationOptions,
          value: _educationRecordLevelId,
          onChanged: (v) => setState(() => _educationRecordLevelId = v),
        ),
        const SizedBox(height: 10),
        _field(
          _institutionCtrl,
          'Institution (optional)',
          hint: 'School, college or university',
        ),
        const SizedBox(height: 10),
        _field(
          _fieldOfStudyCtrl,
          'Field of study (optional)',
          hint: 'e.g. Theology, Business',
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _field(
                _completionYearCtrl,
                'Completion year',
                hint: 'e.g. 2021',
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'In progress',
                  style: TextStyle(color: _cfMuted(context), fontSize: 11),
                ),
                Switch(
                  value: _educationInProgress,
                  activeColor: _cfPrimary(context),
                  onChanged: (v) => setState(() => _educationInProgress = v),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _addEducationRecord,
            icon: const Icon(Icons.add_rounded),
            label: Text(
              _educationRecords.isEmpty ? 'Add record' : 'Add another',
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: _cfPrimary(context),
              side: BorderSide(color: _cfPrimary(context), width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _educationHighestSummary() {
    final idx = _highestEducationIndex;
    if (idx < 0) return const SizedBox.shrink();
    final r = _educationRecords[idx];
    final level = (r['level_label'] ?? 'Highest education').toString();
    final field = (r['field_of_study'] ?? '').toString();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _softSemantic(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _gold.withOpacity(0.55)),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium_rounded, color: _gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Highest education',
                  style: TextStyle(
                    color: _cfMuted(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  field.isEmpty ? level : '$level - $field',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _cfText(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic>? _highestEducationFrom(
    List<Map<String, dynamic>> records,
  ) {
    if (records.isEmpty) return null;
    int rankOf(Map<String, dynamic> r) {
      final id = r['level']?.toString();
      final idx = _educationOptions.indexWhere((o) => o.id == id);
      return idx < 0 ? -1 : idx;
    }

    var best = 0;
    for (var i = 1; i < records.length; i++) {
      if (rankOf(records[i]) > rankOf(records[best])) best = i;
    }
    return records[best];
  }

  // Index of the most advanced education record (drives the "Highest" badge).
  int get _highestEducationIndex {
    if (_educationRecords.isEmpty) return -1;
    // Rank by position in the options list (later = higher).
    int rankOf(Map<String, dynamic> r) {
      final id = r['level']?.toString();
      final idx = _educationOptions.indexWhere((o) => o.id == id);
      return idx < 0 ? -1 : idx;
    }

    var best = 0;
    for (var i = 1; i < _educationRecords.length; i++) {
      if (rankOf(_educationRecords[i]) > rankOf(_educationRecords[best])) {
        best = i;
      }
    }
    return best;
  }

  // The level id of the highest education record (for the users.education_level
  // column). Falls back to a manually selected level if no records exist.
  String? get _highestEducationLevelId {
    final idx = _highestEducationIndex;
    if (idx < 0) return _educationLevelId;
    return _educationRecords[idx]['level']?.toString() ?? _educationLevelId;
  }

  // Title of the primary job (or the first job if none flagged).
  String get _primaryJobTitle {
    if (_jobs.isEmpty) return _occupationCtrl.text.trim();
    final primary = _jobs.firstWhere(
      (j) => j['is_primary'] == true,
      orElse: () => _jobs.first,
    );
    return (primary['title'] ?? '').toString();
  }

  // ── Navigation bar ──────────────────────────────────────────────────────────
  // Exit the flow: save a draft, then call onSaveExit or pop the route.
  Future<void> _exitFlow() async {
    if (_hasUnsavedChanges) {
      await _autoSave();
    }
    if (!mounted) return;
    // 1) Prefer the host page's callback (FlutterFlow action).
    if (widget.onSaveExit != null) {
      await widget.onSaveExit!.call();
      return;
    }
    // 2) Otherwise try to pop this route.
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    // 3) Last resort: ask the OS to close the view so the user isn't trapped.
    await SystemNavigator.pop();
  }

  // On optional screens: a quiet "Skip for now" on the left and Continue,
  // filled and wider, on the right where the thumb rests.
  Widget _buildNavigation(bool isLast, {required bool skippable}) {
    final canGo = _canContinue && !_saving;
    final showSkip = skippable && !isLast;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Row(
        children: [
          if (showSkip) ...[
            Expanded(
              child: SizedBox(
                height: 54,
                child: TextButton(
                  onPressed: _saving ? null : () => _goToPage(_page + 1),
                  style: TextButton.styleFrom(
                    foregroundColor: _cfMuted(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(_s('Skip for now', 'Ruka kwa sasa')),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(flex: 2, child: _continueButton(isLast, canGo)),
        ],
      ),
    );
  }

  Widget _continueButton(bool isLast, bool canGo) {
    return SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton(
          onPressed: canGo
              ? () {
                  // A quick double tap runs this twice before the next
                  // screen is built; recheck so a required one isn't skipped.
                  if (!_canContinue || _saving) return;
                  isLast ? _finish() : _goToPage(_page + 1);
                }
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: _cfPrimary(context),
            foregroundColor: Colors.white,
            disabledBackgroundColor: _cfLine(context),
            disabledForegroundColor: _cfMuted(context),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : Text(
                  isLast ? _l.t('complete_profile_btn') : _l.t('continue'),
                ),
        ),
    );
  }

  // ── Shared field builder ────────────────────────────────────────────────────
  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool readOnly = false,
    String? helperText,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      keyboardType: keyboardType,
      onChanged: readOnly ? null : (_) => setState(_markDirty),
      style: TextStyle(color: _cfText(context), fontSize: 16),
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        hintStyle: TextStyle(color: _cfMuted(context), fontSize: 14),
        helperText: helperText,
        helperStyle: TextStyle(color: _cfMuted(context), fontSize: 12.5),
        suffixIcon: readOnly
            ? Icon(Icons.lock_outline_rounded,
                color: _cfMuted(context), size: 18)
            : null,
        labelStyle: TextStyle(color: _cfMuted(context)),
        floatingLabelStyle: TextStyle(
          color: _cfPrimary(context),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: _cfSurface(context),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(_cfLine(context)),
        enabledBorder: border(_cfLine(context)),
        focusedBorder: border(_cfPrimary(context), 1.6),
      ),
    );
  }

  Widget _customEntry(
    TextEditingController ctrl,
    String label,
    Set<String> values, {
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Added custom items appear ABOVE the input field.
        if (values.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: values
                .map(
                  (v) => InputChip(
                    label: Text(v),
                    onDeleted: () => setState(() {
                      values.remove(v);
                      _markDirty();
                    }),
                    deleteIconColor: _cfPrimary(context),
                    backgroundColor: _softPrimary(context),
                    side: BorderSide(
                        color: _cfPrimary(context).withOpacity(0.3)),
                    labelStyle: TextStyle(
                      color: _cfPrimary(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(child: _field(ctrl, label, hint: hint)),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: _cfPrimary(context),
                minimumSize: const Size(48, 48),
              ),
              onPressed: () {
                final v = ctrl.text.trim();
                if (v.isEmpty) return;
                setState(() {
                  values.add(v);
                  ctrl.clear();
                  _markDirty();
                });
              },
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ],
    );
  }

  // ── Family helpers ──────────────────────────────────────────────────────────
  Map<String, dynamic>? get _primaryFamily =>
      _linkedFamilies.isEmpty ? null : _linkedFamilies.first;

  List<Map<String, dynamic>> _familiesPayload() =>
      List<Map<String, dynamic>>.from(_linkedFamilies);

  // Flatten household members from every linked family, tagging each with its
  // family name/id so the backend can associate them.
  List<Map<String, dynamic>> _allFamilyMembersPayload() {
    final out = <Map<String, dynamic>>[];
    for (final fam in _linkedFamilies) {
      final members = (fam['members'] as List?) ?? const [];
      for (final m in members) {
        if (m is Map) {
          out.add({
            ...Map<String, dynamic>.from(m),
            'family_name': fam['family_name'],
            'family_id': fam['family_id'],
          });
        }
      }
    }
    return out;
  }

  // ── Education helpers ───────────────────────────────────────────────────────
  void _addEducationRecord() {
    final inst = _institutionCtrl.text.trim();
    final field = _fieldOfStudyCtrl.text.trim();
    final year = _completionYearCtrl.text.trim();
    if (_educationRecordLevelId == null) {
      _toast('Choose a qualification level.');
      return;
    }
    setState(() {
      _educationRecords.add({
        'level': _educationRecordLevelId,
        'level_label': _labelFor(_educationOptions, _educationRecordLevelId),
        'institution': inst,
        'field_of_study': field,
        'completion_year': _educationInProgress ? null : year,
        'in_progress': _educationInProgress,
        'visibility': _privacyByField['education'] ?? 'members',
      });
      _institutionCtrl.clear();
      _fieldOfStudyCtrl.clear();
      _completionYearCtrl.clear();
      _educationRecordLevelId = null;
      _educationInProgress = false;
      _markDirty();
    });
  }

  // Add a job; first job added becomes primary by default.
  void _addJob() {
    final title = _occupationCtrl.text.trim();
    if (title.isEmpty) {
      _toast('Enter a job title first.');
      return;
    }
    setState(() {
      _jobs.add({
        'title': title,
        'employer': _employerCtrl.text.trim(),
        'is_primary': _jobs.isEmpty, // first job is primary by default
      });
      // Reset the picker too, so it doesn't still show the job just added.
      _occupationId = null;
      _occupationCtrl.clear();
      _employerCtrl.clear();
      _markDirty();
    });
  }

  List<Map<String, dynamic>> _educationPayload() {
    if (_educationRecords.isNotEmpty) return List.from(_educationRecords);
    final inst = _institutionCtrl.text.trim();
    final field = _fieldOfStudyCtrl.text.trim();
    if (_educationRecordLevelId == null) return [];
    return [
      {
        'level': _educationRecordLevelId,
        'level_label': _labelFor(_educationOptions, _educationRecordLevelId),
        'institution': inst,
        'field_of_study': field,
        'completion_year':
            _educationInProgress ? null : _completionYearCtrl.text.trim(),
        'in_progress': _educationInProgress,
        'visibility': _privacyByField['education'] ?? 'members',
      },
    ];
  }

  // ── Date picker ─────────────────────────────────────────────────────────────
  Future<DateTime?> _pickDate(
    DateTime? current, {
    required DateTime earliest,
    required DateTime latest,
  }) {
    return showDatePicker(
      context: context,
      initialDate:
          current ?? DateTime(latest.year - 20, latest.month, latest.day),
      firstDate: earliest,
      lastDate: latest,
    );
  }

  void _toggle(Set<String> values, String value) {
    values.contains(value) ? values.remove(value) : values.add(value);
  }
}

// ─── Initials helper ──────────────────────────────────────────────────────────
String _initials(String fullName) {
  final parts = fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts[0][0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

// ══════════════════════════════════════════════════════════════════════════
// SUBWIDGETS
// ══════════════════════════════════════════════════════════════════════════

class _Page {
  const _Page(
    this.section,
    this.title,
    this.subtitle,
    this.build, {
    this.optional = false,
    this.canNext,
  });

  /// 0–4 for Personal…Work; 5 is Review.
  final int section;
  final String title, subtitle;
  final Widget Function() build;

  /// Shows Skip in the top bar.
  final bool optional;

  /// When null, Continue is always enabled.
  final bool Function()? canNext;
}

// ── One section of the progress bar ──────────────────────────────────────────
class _SectionBar extends StatelessWidget {
  const _SectionBar({required this.fill, this.onTap});
  final double fill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: _cfLine(context))),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.centerLeft,
                  widthFactor: fill.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: ColoredBox(color: _cfPrimary(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Page: heading and content, no cards ─────────────────────────────────────
class _PageShell extends StatelessWidget {
  const _PageShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title, subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          title,
          style: TextStyle(
            color: _cfText(context),
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: _cfMuted(context),
            fontSize: 15,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 28),
        child,
      ],
    );
  }
}

// ── Profile photo ────────────────────────────────────────────────────────────
class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({
    required this.bytes,
    required this.initials,
    required this.busy,
    required this.onTap,
  });
  final Uint8List? bytes;
  final String initials;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Change photo',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 96,
          height: 96,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: _softPrimary(context),
                backgroundImage: bytes == null ? null : MemoryImage(bytes!),
                child: bytes != null
                    ? null
                    : initials == '?'
                        ? Icon(
                            Icons.person_outline_rounded,
                            size: 42,
                            color: _cfPrimary(context),
                          )
                        : Text(
                            initials,
                            style: TextStyle(
                              color: _cfPrimary(context),
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _cfText(context),
                    shape: BoxShape.circle,
                    border: Border.all(color: _cfBg(context), width: 3),
                  ),
                  child: busy
                      ? Padding(
                          padding: const EdgeInsets.all(7),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _cfBg(context),
                          ),
                        )
                      : Icon(
                          Icons.photo_camera_rounded,
                          size: 15,
                          color: _cfBg(context),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Next birthday, one quiet line ───────────────────────────────────────────
class _BirthdayCountdown extends StatelessWidget {
  const _BirthdayCountdown({required this.dob});
  final DateTime dob;

  @override
  Widget build(BuildContext context) {
    final sw = Localizations.localeOf(context).languageCode == 'sw';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var next = DateTime(now.year, dob.month, dob.day);
    if (next.isBefore(today)) next = DateTime(now.year + 1, dob.month, dob.day);
    final days = next.difference(today).inDays;
    final turning = next.year - dob.year;
    final text = days == 0
        ? (sw ? 'Heri ya siku ya kuzaliwa!' : 'Happy birthday!')
        : sw
            ? 'Utatimiza miaka $turning baada ya siku $days'
            : 'Turning $turning in $days day${days == 1 ? '' : 's'}';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        text,
        style: TextStyle(color: _cfMuted(context), fontSize: 13.5),
      ),
    );
  }
}

// ── Privacy level picker ─────────────────────────────────────────────────────
class _CompactPrivacyPicker extends StatelessWidget {
  const _CompactPrivacyPicker({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final level = _levelFor(value);
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      tooltip: 'Change visibility',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              level.label,
              style: TextStyle(
                color: _cfPrimary(context),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: _cfPrimary(context),
            ),
          ],
        ),
      ),
      itemBuilder: (_) => _kPrivacyLevels
          .map(
            (l) => PopupMenuItem<String>(
              value: l.id,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.label,
                    style: TextStyle(
                      color: _cfText(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    l.description,
                    style: TextStyle(color: _cfMuted(context), fontSize: 12),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ── Social account field ─────────────────────────────────────────────────────
class _SocialField extends StatelessWidget {
  const _SocialField({
    required this.ctrl,
    required this.platform,
    required this.icon,
    required this.hint,
    this.keyboardType,
  });
  final TextEditingController ctrl;
  final String platform, hint;
  final FaIconData icon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(color: _cfText(context), fontSize: 16),
      decoration: InputDecoration(
        labelText: platform,
        hintText: hint,
        hintStyle: TextStyle(color: _cfMuted(context), fontSize: 14),
        labelStyle: TextStyle(color: _cfMuted(context)),
        floatingLabelStyle: TextStyle(
          color: _cfPrimary(context),
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 10),
          child: FaIcon(icon, color: _cfMuted(context), size: 18),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        filled: true,
        fillColor: _cfSurface(context),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(_cfLine(context)),
        enabledBorder: border(_cfLine(context)),
        focusedBorder: border(_cfPrimary(context), 1.6),
      ),
    );
  }
}

// ── Find / New family buttons ────────────────────────────────────────────────
class _BigChoiceButton extends StatelessWidget {
  const _BigChoiceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: _cfText(context),
        backgroundColor: _cfSurface(context),
        side: BorderSide(color: _cfLine(context)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Household member row ─────────────────────────────────────────────────────
class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.name,
    required this.subtitle,
    required this.isChurchMember,
    required this.onRemove,
  });
  final String name, subtitle;
  final bool isChurchMember;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final sw = Localizations.localeOf(context).languageCode == 'sw';
    final detail = [
      subtitle,
      if (isChurchMember) sw ? 'Mshirika' : 'Member',
    ].where((p) => p.isNotEmpty).join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _cfLine(context))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: _softPrimary(context),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: _cfPrimary(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: _cfText(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: TextStyle(color: _cfMuted(context), fontSize: 13),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, color: _cfMuted(context), size: 20),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

// ── Info note: an icon and quiet text, no box ────────────────────────────────
class _InfoNote extends StatelessWidget {
  const _InfoNote({
    required this.icon,
    required this.text,
    required this.color,
    required this.borderColor,
    required this.iconColor,
  });
  final IconData icon;
  final String text;
  final Color color, borderColor, iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _cfMuted(context), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: _cfMuted(context),
              height: 1.4,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// REUSABLE OPTION WIDGETS (unchanged logic, minor style polish)
// ══════════════════════════════════════════════════════════════════════════

class _Option {
  const _Option(this.id, this.label);
  final String id, label;
}

class _PrivacyLevel {
  const _PrivacyLevel(this.id, this.label, this.description, this.icon);
  final String id, label, description;
  final IconData icon;
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.date,
    required this.onTap,
    this.required = false,
  });
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _cfSurface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: _cfLine(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 19,
                color: _cfMuted(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  date == null
                      ? (required ? '$label *' : label)
                      : DateFormat.yMMMMd().format(date!),
                  style: TextStyle(
                    color: date == null ? _cfMuted(context) : _cfText(context),
                    fontSize: 16,
                    fontWeight: date == null ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.expand_more_rounded, color: _cfMuted(context)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Selectable pill (one accent: filled when selected) ──────────────────────
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.check = false,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool check;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: BorderSide(
        color: selected ? _cfPrimary(context) : _cfLine(context),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? _cfPrimary(context) : _cfSurface(context),
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (check && selected) ...[
                  const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : _cfText(context),
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedOptions extends StatelessWidget {
  const _SegmentedOptions({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.required = false,
  });
  final String label;
  final List<_Option> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    if (options.length > 8) {
      return _SingleSelectField(
        label: label,
        options: options,
        value: value,
        required: required,
        onChanged: onChanged,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          _Label(label: label, required: required),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final option in options)
              _Pill(
                label: option.label,
                selected: value == option.id,
                onTap: () => onChanged(option.id),
              ),
          ],
        ),
      ],
    );
  }
}

// A list of rows with a radio on the right; no boxes.
class _SingleChoiceList extends StatelessWidget {
  const _SingleChoiceList({
    required this.label,
    required this.options,
    required this.value,
    required this.icon,
    required this.onChanged,
    this.required = false,
  });
  final String label;
  final List<_Option> options;
  final String? value;
  final IconData icon;
  final ValueChanged<String> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    if (options.length > 8) {
      return _SingleSelectField(
        label: label,
        options: options,
        value: value,
        icon: icon,
        required: required,
        onChanged: onChanged,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          _Label(label: label, required: required),
          const SizedBox(height: 4),
        ],
        for (final option in options)
          InkWell(
            onTap: () => onChanged(option.id),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: _cfLine(context))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      option.label,
                      style: TextStyle(
                        color: _cfText(context),
                        fontSize: 16,
                        fontWeight: value == option.id
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Icon(
                    value == option.id
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: value == option.id
                        ? _cfPrimary(context)
                        : _cfMuted(context).withOpacity(0.6),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ChipSelector extends StatelessWidget {
  const _ChipSelector({
    required this.label,
    required this.options,
    required this.values,
    required this.onToggle,
  });
  final String label;
  final List<_Option> options;
  final Set<String> values;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (options.length > 12) {
      return _MultiSelectField(
        label: label,
        options: options,
        values: values,
        onToggle: onToggle,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          _Label(label: label),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final option in options)
              _Pill(
                label: option.label,
                selected: values.contains(option.id),
                check: true,
                onTap: () => onToggle(option.id),
              ),
          ],
        ),
      ],
    );
  }
}

class _SingleSelectField extends StatelessWidget {
  const _SingleSelectField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.icon = Icons.tune_rounded,
    this.required = false,
  });
  final String label;
  final List<_Option> options;
  final String? value;
  final IconData icon;
  final ValueChanged<String> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _labelFor(options, value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label: label, required: required),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showPicker(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: _cfSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color:
                      value == null ? _cfLine(context) : _cfPrimary(context)),
            ),
            child: Row(
              children: [
                Icon(icon,
                    color:
                        value == null ? _cfMuted(context) : _cfPrimary(context),
                    size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedLabel ?? 'Select $label',
                    style: TextStyle(
                      color: selectedLabel == null
                          ? _cfMuted(context)
                          : _cfText(context),
                      fontWeight: selectedLabel == null
                          ? FontWeight.w500
                          : FontWeight.w700,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down_rounded,
                    color: _cfMuted(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showPicker(BuildContext context) async {
    var query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final filtered = options
              .where((o) => o.label.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 16,
                bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetHandle(title: label),
                  const SizedBox(height: 12),
                  _SearchBox(
                    hint: 'Search $label',
                    onChanged: (t) => setModal(() => query = t),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(ctx).height * 0.55,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: _cfLine(ctx)),
                      itemBuilder: (_, i) {
                        final o = filtered[i];
                        final sel = o.id == value;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            sel
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: sel ? _cfPrimary(ctx) : _cfMuted(context),
                          ),
                          title: Text(
                            o.label,
                            style: TextStyle(
                              color: sel ? _cfPrimary(ctx) : _cfText(context),
                              fontWeight:
                                  sel ? FontWeight.w800 : FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            onChanged(o.id);
                            Navigator.of(ctx).pop();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MultiSelectField extends StatelessWidget {
  const _MultiSelectField({
    required this.label,
    required this.options,
    required this.values,
    required this.onToggle,
  });
  final String label;
  final List<_Option> options;
  final Set<String> values;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final selected = options
        .where((o) => values.contains(o.id))
        .map((o) => o.label)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label: label),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showPicker(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: _cfSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: values.isEmpty
                      ? _cfLine(context)
                      : _cfPrimary(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.checklist_rounded,
                  color: values.isEmpty
                      ? _cfMuted(context)
                      : _cfPrimary(context),
                  size: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selected.isEmpty
                        ? 'Select $label'
                        : selected.take(3).join(', ') +
                            (selected.length > 3
                                ? ' +${selected.length - 3}'
                                : ''),
                    style: TextStyle(
                      color: selected.isEmpty
                          ? _cfMuted(context)
                          : _cfText(context),
                      fontWeight:
                          selected.isEmpty ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: values.isEmpty
                        ? _cfBg(context)
                        : _softPrimary(context),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: values.isEmpty
                          ? _cfLine(context)
                          : _cfPrimary(context),
                    ),
                  ),
                  child: Text(
                    '${values.length}',
                    style: TextStyle(
                      color: values.isEmpty
                          ? _cfMuted(context)
                          : _cfPrimary(context),
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.keyboard_arrow_down_rounded,
                    color: _cfMuted(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showPicker(BuildContext context) async {
    var query = '';
    final draft = Set<String>.from(values);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final filtered = options
              .where((o) => o.label.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 16,
                bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetHandle(title: label),
                  const SizedBox(height: 12),
                  _SearchBox(
                    hint: 'Search $label',
                    onChanged: (t) => setModal(() => query = t),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => setModal(() {
                          draft
                            ..clear()
                            ..addAll(options.map((o) => o.id));
                        }),
                        icon: const Icon(Icons.done_all_rounded, size: 16),
                        label: const Text('Select all'),
                      ),
                      TextButton.icon(
                        onPressed: () => setModal(() => draft.clear()),
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        label: const Text('Clear'),
                      ),
                    ],
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(ctx).height * 0.48,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: _cfLine(ctx)),
                      itemBuilder: (_, i) {
                        final o = filtered[i];
                        final sel = draft.contains(o.id);
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: sel,
                          activeColor: _cfPrimary(ctx),
                          title: Text(
                            o.label,
                            style: TextStyle(
                              color: _cfText(context),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          onChanged: (c) => setModal(() {
                            c == true ? draft.add(o.id) : draft.remove(o.id);
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        for (final o in options) {
                          if (values.contains(o.id) != draft.contains(o.id))
                            onToggle(o.id);
                        }
                        Navigator.of(ctx).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: _cfPrimary(ctx),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text('Apply ${draft.length} selected'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Sheet handle ──────────────────────────────────────────────────────────────
class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: _cfLine(context),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          style: TextStyle(
            color: _cfText(context),
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}

// ── Search box ─────────────────────────────────────────────────────────────────
class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      autofocus: true,
      style: TextStyle(color: _cfText(context), fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _cfMuted(context)),
        prefixIcon: Icon(Icons.search_rounded, color: _cfMuted(context)),
        filled: true,
        fillColor: _cfBg(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cfLine(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cfLine(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cfPrimary(context), width: 1.5),
        ),
      ),
    );
  }
}

// ── Label ─────────────────────────────────────────────────────────────────────
class _Label extends StatelessWidget {
  const _Label({required this.label, this.required = false});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Text(
      required ? '$label *' : label,
      style: TextStyle(
        color: _cfText(context),
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// PURE FUNCTIONS
// ══════════════════════════════════════════════════════════════════════════

List<_Option> _optionsFromJson(String? raw, List<_Option> fallback) {
  if (raw == null || raw.trim().isEmpty) return fallback;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return fallback;
    return decoded
        .whereType<Map>()
        .map((item) {
          final id = '${item['id'] ?? item['value'] ?? item['name'] ?? ''}';
          final label =
              '${item['label'] ?? item['name'] ?? item['title'] ?? id}';
          return id.trim().isEmpty ? null : _Option(id, label);
        })
        .whereType<_Option>()
        .toList();
  } catch (_) {
    return fallback;
  }
}

List<_Option> _ageGroupOptionsFromJson(String? raw, List<_Option> fallback) {
  if (raw == null || raw.trim().isEmpty) return fallback;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return fallback;
    final opts = decoded
        .whereType<Map>()
        .map((item) {
          final id =
              '${item['id'] ?? item['value'] ?? item['groupName'] ?? item['group_name'] ?? item['name'] ?? ''}';
          final groupName =
              '${item['label'] ?? item['groupName'] ?? item['group_name'] ?? item['name'] ?? item['title'] ?? ''}'
                  .trim();
          final ageRange =
              '${item['ageRange'] ?? item['age_range'] ?? item['range'] ?? ''}'
                  .trim();
          final minAge = item['minAge'] ?? item['min_age'] ?? item['fromAge'];
          final maxAge = item['maxAge'] ?? item['max_age'] ?? item['toAge'];
          final computedRange = ageRange.isNotEmpty
              ? ageRange
              : _formatAgeRange(minAge: minAge, maxAge: maxAge);
          final label = groupName.isNotEmpty && computedRange.isNotEmpty
              ? '$groupName ($computedRange)'
              : groupName.isNotEmpty
                  ? groupName
                  : computedRange;
          return id.trim().isEmpty || label.trim().isEmpty
              ? null
              : _Option(id, label);
        })
        .whereType<_Option>()
        .toList();
    return opts.isEmpty ? fallback : opts;
  } catch (_) {
    return fallback;
  }
}

String _formatAgeRange({dynamic minAge, dynamic maxAge}) {
  final min = minAge?.toString().trim() ?? '';
  final max = maxAge?.toString().trim() ?? '';
  if (min.isNotEmpty && max.isNotEmpty) return '$min–$max';
  if (min.isNotEmpty) return '$min+';
  if (max.isNotEmpty) return '0–$max';
  return '';
}

String? _labelFor(List<_Option> options, String? id) {
  if (id == null) return null;
  for (final o in options) {
    if (o.id == id) return o.label;
  }
  return null;
}

String? _suggestUsername(
  String? firstName,
  String? lastName,
  String? email,
  String? phone,
) {
  final parts = [
    firstName?.trim().toLowerCase(),
    lastName?.trim().toLowerCase(),
  ].where((p) => p != null && p.isNotEmpty).cast<String>().toList();
  if (parts.isNotEmpty) return parts.join('.');
  final emailPrefix = email?.trim().split('@').first.toLowerCase();
  if (emailPrefix != null && emailPrefix.isNotEmpty) return emailPrefix;
  final digits = phone?.replaceAll(RegExp(r'\D'), '');
  if (digits != null && digits.length >= 4)
    return 'member${digits.substring(digits.length - 4)}';
  return null;
}
