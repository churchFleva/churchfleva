import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import 'dart:convert';
import 'dart:math' as math;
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

// Per-step accent hues — give each step its own identity in the header glow.
const _kStepAccents = [
  Color(0xFF0E7C97), // Personal — teal
  Color(0xFF7C3AED), // Church — violet
  Color(0xFFEA580C), // Family — orange
  Color(0xFF12A150), // Gifts — emerald
  Color(0xFF2563EB), // Work — blue
];

// Social media brand colors (match real-world brand palettes).
const _brandWhatsapp = Color(0xFF25D366);
const _brandFacebook = Color(0xFF1877F2);
const _brandInstagram = Color(0xFFE4405F);
const _brandX = Color(0xFF0F1419);
const _brandYoutube = Color(0xFFFF0000);
const _brandTiktok = Color(0xFF010101);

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

// ─── Step definitions ─────────────────────────────────────────────────────────
const _kStepLabels = ['Personal', 'Church', 'Family', 'Gifts', 'Work'];
const _kStepIcons = [
  Icons.person_rounded,
  Icons.account_balance_rounded,
  Icons.family_restroom_rounded,
  Icons.auto_awesome_rounded,
  Icons.work_rounded,
];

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

  // Step state
  int _step = 0;
  bool _forward = true;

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
  bool get _canContinue {
    switch (_step) {
      case 0:
        return _firstNameCtrl.text.trim().isNotEmpty &&
            _lastNameCtrl.text.trim().isNotEmpty &&
            _preferredUsernameCtrl.text.trim().isNotEmpty &&
            _ageGroupId != null &&
            _genderId != null;
      case 1:
        return _cellId != null;
      case 2:
        // Family is optional. If a family is added, it should have a
        // relationship set; otherwise the user may continue freely.
        if (_linkedFamilies.isEmpty) return true;
        return _linkedFamilies.every(
          (f) => (f['relationship']?.toString().trim().isNotEmpty ?? false),
        );
      default:
        return true;
    }
  }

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
        _ProfileSession.save(userId: uid, step: _step, data: _collectDraft());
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
  void _goToStep(int value, {bool forward = true}) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = forward;
      _step = value.clamp(0, _kStepLabels.length - 1);
    });
    _slideCtrl.forward(from: 0);
    _progressCtrl.animateTo(_completionScore);
    // Persist a snapshot whenever the user advances between steps.
    _markDirty();
    _autoSave();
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
        step: _step,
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
      _step = savedStep.clamp(0, _kStepLabels.length - 1);
      _restoring = false;
      _hasUnsavedChanges = false;
    });
    _progressCtrl.animateTo(_completionScore);
    _toast(_l.t('saved'));
  }

  // ── Save ────────────────────────────────────────────────────────────────────
  Future<void> _finish() async {
    if (!_canContinue || _saving) return;
    final confirmed = await _showConfirmationSheet();
    if (confirmed != true) return;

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

      if (widget.userId?.isNotEmpty == true) {
        await Supabase.instance.client
            .from('users')
            .upsert(payload, onConflict: 'id');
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
                      colors: [_cfSecondary(context), _accentBright],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _cfSecondary(context).withOpacity(0.4),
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
                    backgroundColor: _cfSecondary(context),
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

  // ── Confirmation summary sheet ──────────────────────────────────────────────
  Future<bool?> _showConfirmationSheet() {
    final fullName =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();

    // Gather details.
    final socials = <String>[
      if (_whatsappCtrl.text.trim().isNotEmpty) 'WhatsApp',
      if (_facebookCtrl.text.trim().isNotEmpty) 'Facebook',
      if (_instagramCtrl.text.trim().isNotEmpty) 'Instagram',
      if (_twitterCtrl.text.trim().isNotEmpty) 'X',
      if (_youtubeCtrl.text.trim().isNotEmpty) 'YouTube',
      if (_tiktokCtrl.text.trim().isNotEmpty) 'TikTok',
    ];
    final skills = [
      ..._skillIds.map((id) => _labelFor(_skillOptions, id) ?? id),
      ..._customSkills,
    ];
    final gifts = [
      ..._giftIds.map((id) => _labelFor(_giftOptions, id) ?? id),
      ..._customGifts,
    ];
    final talents = [
      ..._talentIds.map((id) => _labelFor(_talentOptions, id) ?? id),
      ..._customTalents,
    ];
    final hobbies = [
      ..._hobbyIds.map((id) => _labelFor(_hobbyOptions, id) ?? id),
      ..._customHobbies,
    ];
    final groups =
        _groupIds.map((id) => _labelFor(_groupOptions, id) ?? id).toList();
    final depts = _departmentIds
        .map((id) => _labelFor(_departmentOptions, id) ?? id)
        .toList();
    final totalMembers = _linkedFamilies.fold<int>(
      0,
      (s, f) => s + ((f['members'] as List?)?.length ?? 0),
    );

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cfSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _cfLine(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _softSecondary(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.task_alt_rounded,
                        color: _cfSecondary(context),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _l.t('ready_complete'),
                            style: TextStyle(
                              color: _cfText(context),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            _l.t('review_summary'),
                            style: TextStyle(
                                color: _cfMuted(context), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Scrollable detail list
              Flexible(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  children: [
                    _reviewSection('Personal', Icons.person_rounded, [
                      _reviewKV('Name', fullName),
                      _reviewKV(
                        'Username',
                        '@${_preferredUsernameCtrl.text.trim()}',
                      ),
                      if (_genderId != null)
                        _reviewKV(
                          'Gender',
                          _labelFor(_genderOptions, _genderId) ?? _genderId!,
                        ),
                      if (_dob != null)
                        _reviewKV('Date of birth', _formatDate(_dob!)),
                      if (_maritalStatusId != null)
                        _reviewKV(
                          'Marital status',
                          _labelFor(_maritalStatusOptions, _maritalStatusId) ??
                              _maritalStatusId!,
                        ),
                      if (_emailCtrl.text.trim().isNotEmpty)
                        _reviewKV('Email', _emailCtrl.text.trim()),
                      if (_phoneCtrl.text.trim().isNotEmpty)
                        _reviewKV('Phone', _phoneCtrl.text.trim()),
                      if (_addressCtrl.text.trim().isNotEmpty)
                        _reviewKV('Address', _addressCtrl.text.trim()),
                      if (socials.isNotEmpty)
                        _reviewKV('Social', socials.join(', ')),
                    ]),
                    _reviewSection('Church', Icons.account_balance_rounded, [
                      if (_cellId != null)
                        _reviewKV(
                          'Cell group',
                          _labelFor(_cellOptions, _cellId) ?? _cellId!,
                        ),
                      if (groups.isNotEmpty)
                        _reviewKV('Groups', groups.join(', ')),
                      if (depts.isNotEmpty)
                        _reviewKV('Departments', depts.join(', ')),
                    ]),
                    _reviewSection('Family', Icons.family_restroom_rounded, [
                      _reviewKV('Families linked', '${_linkedFamilies.length}'),
                      ..._linkedFamilies.map((f) {
                        final rel = _labelFor(
                              _relationshipOptions,
                              f['relationship']?.toString(),
                            ) ??
                            (f['relationship']?.toString() ?? '');
                        final mc = (f['members'] as List?)?.length ?? 0;
                        return _reviewKV(
                          (f['family_name'] ?? 'Family').toString(),
                          [
                            if (rel.isNotEmpty) rel,
                            if (f['is_head'] == true) 'Head',
                            if (mc > 0) '$mc member${mc == 1 ? '' : 's'}',
                          ].join(' · '),
                        );
                      }),
                      if (totalMembers > 0)
                        _reviewKV('Total members', '$totalMembers'),
                    ]),
                    _reviewSection(
                      'Gifts & service',
                      Icons.auto_awesome_rounded,
                      [
                        if (skills.isNotEmpty)
                          _reviewKV('Skills', skills.join(', ')),
                        if (gifts.isNotEmpty)
                          _reviewKV('Spiritual gifts', gifts.join(', ')),
                        if (talents.isNotEmpty)
                          _reviewKV('Talents', talents.join(', ')),
                        if (hobbies.isNotEmpty)
                          _reviewKV('Hobbies', hobbies.join(', ')),
                      ],
                    ),
                    _reviewSection('Work & education', Icons.work_rounded, [
                      if (_employmentStatusId != null)
                        _reviewKV(
                          'Employment',
                          _labelFor(_employmentOptions, _employmentStatusId) ??
                              _employmentStatusId!,
                        ),
                      ..._jobs.map(
                        (j) => _reviewKV(
                          (j['is_primary'] == true) ? 'Primary job' : 'Job',
                          [
                            (j['title'] ?? '').toString(),
                            if ((j['employer'] ?? '').toString().isNotEmpty)
                              (j['employer']).toString(),
                          ].where((s) => s.isNotEmpty).join(' — '),
                        ),
                      ),
                      ..._educationRecords.asMap().entries.map((e) {
                        final r = e.value;
                        final highest = e.key == _highestEducationIndex;
                        return _reviewKV(
                          highest ? 'Education (highest)' : 'Education',
                          [
                            (r['level_label'] ?? '').toString(),
                            if ((r['field_of_study'] ?? '')
                                .toString()
                                .isNotEmpty)
                              (r['field_of_study']).toString(),
                            if ((r['institution'] ?? '').toString().isNotEmpty)
                              (r['institution']).toString(),
                          ].where((s) => s.isNotEmpty).join(' · '),
                        );
                      }),
                    ]),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _softPrimary(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.pie_chart_rounded,
                            color: _cfPrimary(context),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${(_completionScore * 100).round()}% complete',
                            style: TextStyle(
                              color: _cfPrimary(context),
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Action buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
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
                        child: Text(_l.t('review')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(_l.t('complete_profile_btn')),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          backgroundColor: _cfSecondary(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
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
    );
  }

  // A grouped section in the review sheet (hidden if it has no rows).
  Widget _reviewSection(String title, IconData icon, List<Widget?> rows) {
    final visible = rows.whereType<Widget>().toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _cfSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cfLine(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                Icon(icon, size: 16, color: _cfPrimary(context)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: _cfText(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: _cfLine(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(children: visible),
          ),
        ],
      ),
    );
  }

  // A single label/value line; returns null when value is empty (so the
  // section can hide itself when nothing meaningful is present).
  Widget? _reviewKV(String label, String value) {
    if (value.trim().isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(color: _cfMuted(context), fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: _cfText(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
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
      secondary: widget.secondaryBrandColor ?? _s,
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
    return SizedBox(
      width: widget.width ?? size.width,
      height: widget.height ?? size.height,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_step > 0) {
            _goToStep(_step - 1, forward: false);
          } else {
            _exitFlow();
          }
        },
        child: Scaffold(
          backgroundColor: _cfBg(context),
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildStepBar(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    transitionBuilder: (child, anim) {
                      final offset = _forward
                          ? Tween(
                              begin: const Offset(0.06, 0),
                              end: Offset.zero,
                            )
                          : Tween(
                              begin: const Offset(-0.06, 0),
                              end: Offset.zero,
                            );
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: offset.animate(
                            CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: _buildStep(),
                    ),
                  ),
                ),
                _buildNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header with completion ring ─────────────────────────────────────────────
  Widget _buildHeader() {
    final fullName =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();
    final initials = _initials(fullName);
    final score = _completionScore;
    final stepAccent = _kStepAccents[_step.clamp(0, _kStepAccents.length - 1)];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _primaryDark,
            Color.lerp(_cfPrimary(context), stepAccent, 0.35) ??
                _cfPrimary(context),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: stepAccent.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top bar: exit/back (always present) + step counter.
          Row(
            children: [
              _HeaderIconButton(
                icon:
                    _step == 0 ? Icons.close_rounded : Icons.arrow_back_rounded,
                onTap: _saving
                    ? null
                    : () {
                        if (_step == 0) {
                          _exitFlow();
                        } else {
                          _goToStep(_step - 1, forward: false);
                        }
                      },
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withOpacity(0.22)),
                ),
                child: Text(
                  '${_step + 1} / ${_kStepLabels.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Identity row.
          Row(
            children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: const Size(64, 64),
                        painter: _RingPainter(
                          progress: score,
                          color: stepAccent,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        left: 4,
                        right: 4,
                        bottom: 4,
                        child: CircleAvatar(
                          backgroundColor: _cfPrimary(context),
                          backgroundImage: _avatarBytes != null
                              ? MemoryImage(_avatarBytes!)
                              : null,
                          child: _avatarBytes == null
                              ? Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: stepAccent,
                            shape: BoxShape.circle,
                            border: Border.all(color: _primaryDark, width: 2),
                          ),
                          child: _uploadingImage
                              ? const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.photo_camera_rounded,
                                  color: Colors.white,
                                  size: 12,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? _l.t('complete_profile') : fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.churchName?.isNotEmpty == true
                          ? widget.churchName!
                          : _l.t('help_church'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFCDE9EF),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: score,
                        backgroundColor: Colors.white.withOpacity(0.15),
                        color: stepAccent,
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          '${(score * 100).round()}${_l.t('%_complete')}',
                          style: const TextStyle(
                            color: Color(0xFFCDE9EF),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_isAutoSaving) ...[
                          const SizedBox(width: 8),
                          const SizedBox(
                            width: 9,
                            height: 9,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.6,
                              color: Color(0xFFCDE9EF),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _l.t('autosaving'),
                            style: const TextStyle(
                              color: Color(0xFFCDE9EF),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else if (!_hasUnsavedChanges &&
                            _lastSavedAt != null) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.cloud_done_rounded,
                            size: 11,
                            color: Color(0xFFCDE9EF),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            _l.t('saved'),
                            style: const TextStyle(
                              color: Color(0xFFCDE9EF),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step bar ────────────────────────────────────────────────────────────────
  Widget _buildStepBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      color: _cfBg(context),
      child: Column(
        children: [
          Row(
            children: List.generate(_kStepLabels.length, (i) {
              final done = i < _step;
              final active = i == _step;
              final accent = _kStepAccents[i];
              return Expanded(
                child: GestureDetector(
                  onTap: done ? () => _goToStep(i, forward: false) : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                          height: 6,
                          decoration: BoxDecoration(
                            color: done || active ? accent : _cfLine(context),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: accent.withOpacity(0.5),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                      if (i < _kStepLabels.length - 1) const SizedBox(width: 5),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_kStepLabels.length, (i) {
              final done = i < _step;
              final active = i == _step;
              final accent = _kStepAccents[i];
              return Expanded(
                child: GestureDetector(
                  onTap: done ? () => _goToStep(i, forward: false) : null,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    children: [
                      AnimatedScale(
                        scale: active ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            gradient: done || active
                                ? LinearGradient(
                                    colors: [
                                      accent,
                                      Color.lerp(accent, Colors.white, 0.25) ??
                                          accent,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: done || active ? null : _cfSurface(context),
                            border: Border.all(
                              color: done || active ? accent : _cfLine(context),
                              width: 1.5,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: accent.withOpacity(0.45),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  )
                                : Icon(
                                    _kStepIcons[i],
                                    size: 16,
                                    color: active
                                        ? Colors.white
                                        : _cfMuted(context),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _kStepLabels[i],
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: active || done ? accent : _cfMuted(context),
                          fontSize: 10.5,
                          fontWeight: active || done
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _identityStep();
      case 1:
        return _churchStep();
      case 2:
        return _familyStep();
      case 3:
        return _giftsStep();
      default:
        return _workPrivacyStep();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // STEP 0 — Personal
  // ──────────────────────────────────────────────────────────────────────────
  Widget _identityStep() {
    return _StepShell(
      title: _l.t('personal_details'),
      subtitle: _l.t('personal_sub'),
      step: 0,
      children: [
        // Name
        _FieldCard(
          icon: Icons.badge_rounded,
          title: 'Your name',
          children: [
            Row(
              children: [
                Expanded(
                  child: _field(_firstNameCtrl, 'First name', required: true),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field(_lastNameCtrl, 'Last name', required: true),
                ),
              ],
            ),
            _field(_middleNameCtrl, 'Middle name'),
            _field(
              _preferredUsernameCtrl,
              'Username',
              required: true,
              helperText: 'Shown in chats, groups, and member lists',
            ),
            _field(
              _bioCtrl,
              'Short bio',
              maxLines: 3,
              helperText: 'A line or two about you',
            ),
          ],
        ),

        // Date of birth — with visibility control
        _FieldCard(
          icon: Icons.cake_rounded,
          title: 'Date of birth',
          children: [
            _InlinePrivacyField(
              icon: Icons.cake_outlined,
              label: 'Who can see your date of birth',
              privacyKey: 'date_of_birth',
              privacyByField: _privacyByField,
              onPrivacyChanged: (v) =>
                  setState(() => _privacyByField['date_of_birth'] = v),
              child: _DateTile(
                label: 'Date of birth',
                date: _dob,
                onTap: () async {
                  final picked = await _pickDate(
                    _dob,
                    earliest: DateTime(1900),
                    latest: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
              ),
            ),
            if (_dob != null) _BirthdayCountdown(dob: _dob!),
          ],
        ),

        // Gender & age group
        _FieldCard(
          icon: Icons.wc_rounded,
          title: 'Gender & age group',
          children: [
            _SegmentedOptions(
              label: 'Gender',
              required: true,
              options: _genderOptions,
              value: _genderId,
              onChanged: (v) => setState(() => _genderId = v),
            ),
            _SegmentedOptions(
              label: 'Age group',
              required: true,
              options: _ageGroupOptions,
              value: _ageGroupId,
              onChanged: (v) => setState(() => _ageGroupId = v),
            ),
          ],
        ),

        // Marital status — with visibility control
        _FieldCard(
          icon: Icons.favorite_rounded,
          title: 'Marital status',
          children: [
            _InlinePrivacyField(
              icon: Icons.favorite_rounded,
              label: 'Marital status visibility',
              privacyKey: 'marital_status',
              privacyByField: _privacyByField,
              onPrivacyChanged: (v) =>
                  setState(() => _privacyByField['marital_status'] = v),
              child: _SegmentedOptions(
                label: 'Marital status',
                options: _maritalStatusOptions,
                value: _maritalStatusId,
                onChanged: (v) => setState(() => _maritalStatusId = v),
              ),
            ),
            if (_maritalStatusId == 'married') ...[
              const SizedBox(height: 4),
              _DateTile(
                label: 'Marriage anniversary',
                date: _anniversary,
                onTap: () async {
                  final picked = await _pickDate(
                    _anniversary,
                    earliest: DateTime(1900),
                    latest: DateTime.now(),
                  );
                  if (picked != null) setState(() => _anniversary = picked);
                },
              ),
            ],
          ],
        ),

        // Contact — no visibility controls
        _FieldCard(
          icon: Icons.contact_mail_outlined,
          title: 'Contact',
          children: [
            _field(
              _emailCtrl,
              'Email address',
              readOnly: widget.lockAuthEmail &&
                  (widget.authEmail?.trim().isNotEmpty ?? false),
              helperText: widget.authEmail?.trim().isNotEmpty == true
                  ? 'From your login account'
                  : null,
            ),
            _field(
              _phoneCtrl,
              'Phone number',
              readOnly: widget.lockAuthPhone &&
                  (widget.authPhoneNumber?.trim().isNotEmpty ?? false),
              helperText: widget.authPhoneNumber?.trim().isNotEmpty == true
                  ? 'From your login account'
                  : null,
            ),
            _field(_addressCtrl, 'Physical address', maxLines: 2),
          ],
        ),

        // Social accounts — moved here from the Work step, no privacy control
        _socialCard(),
      ],
    );
  }

  // Social accounts card with realistic brand icons/colors.
  Widget _socialCard() {
    return _FieldCard(
      icon: Icons.share_rounded,
      title: 'Social accounts',
      subtitle: 'Optional — help others connect with you',
      children: [
        _SocialField(
          ctrl: _whatsappCtrl,
          platform: 'WhatsApp',
          icon: FontAwesomeIcons.whatsapp,
          brand: _brandWhatsapp,
          hint: '+255 7XX XXX XXX',
          keyboardType: TextInputType.phone,
        ),
        _SocialField(
          ctrl: _facebookCtrl,
          platform: 'Facebook',
          icon: FontAwesomeIcons.facebookF,
          brand: _brandFacebook,
          hint: 'your Facebook username',
        ),
        _SocialField(
          ctrl: _instagramCtrl,
          platform: 'Instagram',
          icon: FontAwesomeIcons.instagram,
          brand: _brandInstagram,
          hint: '@yourhandle',
        ),
        _SocialField(
          ctrl: _twitterCtrl,
          platform: 'X (Twitter)',
          icon: FontAwesomeIcons.xTwitter,
          brand: _brandX,
          hint: '@yourhandle',
        ),
        _SocialField(
          ctrl: _youtubeCtrl,
          platform: 'YouTube',
          icon: FontAwesomeIcons.youtube,
          brand: _brandYoutube,
          hint: 'youtube.com/@channel',
        ),
        _SocialField(
          ctrl: _tiktokCtrl,
          platform: 'TikTok',
          icon: FontAwesomeIcons.tiktok,
          brand: _brandTiktok,
          hint: '@yourhandle',
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // STEP 1 — Church
  // ──────────────────────────────────────────────────────────────────────────
  Widget _churchStep() {
    return _StepShell(
      title: _l.t('church_connection'),
      subtitle: _l.t('church_sub'),
      step: 1,
      children: [
        _InfoNote(
          icon: Icons.info_outline_rounded,
          text:
              'Cell selection is required — ChurchFleva scopes community, attendance, and care through cells.',
          color: _softPrimary(context),
          borderColor: _cfPrimary(context),
          iconColor: _cfPrimary(context),
        ),
        _FieldCard(
          icon: Icons.groups_rounded,
          title: 'Cell group',
          required: true,
          children: [
            _SingleChoiceList(
              label: 'Select your cell',
              options: _cellOptions,
              value: _cellId,
              icon: Icons.groups_3_rounded,
              required: true,
              onChanged: (v) => setState(() => _cellId = v),
            ),
          ],
        ),
        _FieldCard(
          icon: Icons.people_rounded,
          title: 'Groups',
          subtitle: 'Optional — join any fellowship groups',
          children: [
            _ChipSelector(
              label: 'Fellowship groups',
              options: _groupOptions,
              values: _groupIds,
              onToggle: (id) => setState(() => _toggle(_groupIds, id)),
            ),
          ],
        ),
        _FieldCard(
          icon: Icons.business_center_rounded,
          title: 'Departments',
          subtitle: 'Optional — serve in departments',
          children: [
            _ChipSelector(
              label: 'Ministry departments',
              options: _departmentOptions,
              values: _departmentIds,
              onToggle: (id) => setState(() => _toggle(_departmentIds, id)),
            ),
          ],
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // STEP 2 — Family
  // ──────────────────────────────────────────────────────────────────────────
  Widget _familyStep() {
    return _StepShell(
      title: _l.t('family_care'),
      subtitle: _l.t('family_sub'),
      step: 2,
      children: [
        _InfoNote(
          icon: Icons.family_restroom_rounded,
          text:
              'Add an existing family or create a new one. After adding, set your relationship and add household members who are children or have no smartphone.',
          color: _softPrimary(context),
          borderColor: _cfPrimary(context),
          iconColor: _cfPrimary(context),
        ),

        // ── Two big action buttons: Select / Create ────────────────────────
        _FieldCard(
          icon: Icons.diversity_3_rounded,
          title: 'Family',
          subtitle: 'Link the families you belong to',
          children: [
            Row(
              children: [
                Expanded(
                  child: _BigChoiceButton(
                    icon: Icons.groups_rounded,
                    label: 'Select family',
                    onTap: _openSelectFamilySheet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BigChoiceButton(
                    icon: Icons.add_circle_outline_rounded,
                    label: 'Create new family',
                    onTap: _openCreateFamilySheet,
                  ),
                ),
              ],
            ),
            if (_linkedFamilies.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: _cfMuted(context),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'No family added yet. Family is optional, but it helps pastoral care.',
                        style: TextStyle(
                          color: _cfMuted(context),
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),

        // ── One card per added family ──────────────────────────────────────
        if (_linkedFamilies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Text(
              'Added families',
              style: TextStyle(
                color: _cfText(context),
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ..._linkedFamilies.asMap().entries.map((entry) {
          final i = entry.key;
          final fam = entry.value;
          return _LinkedFamilyCard(
            family: fam,
            relationshipLabel: _labelFor(
                  _relationshipOptions,
                  fam['relationship']?.toString(),
                ) ??
                (fam['relationship']?.toString() ?? ''),
            onEditRelationship: () => _openRelationshipForm(i),
            onAddMember: () => _openAddMemberSheet(i),
            onRemoveFamily: () => setState(() {
              _linkedFamilies.removeAt(i);
              _markDirty();
            }),
            onRemoveMember: (mi) => setState(() {
              final members = (fam['members'] as List?) ?? [];
              if (mi >= 0 && mi < members.length) members.removeAt(mi);
              _markDirty();
            }),
          );
        }),
      ],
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
  Widget _giftsStep() {
    return _StepShell(
      title: _l.t('gifts_service'),
      subtitle: _l.t('gifts_sub'),
      step: 3,
      children: [
        _FieldCard(
          icon: Icons.handyman_outlined,
          title: 'Skills',
          subtitle: 'What you\'re good at',
          children: [
            _ChipSelector(
              label: 'Skills',
              options: _skillOptions,
              values: _skillIds,
              onToggle: (id) => setState(() => _toggle(_skillIds, id)),
            ),
            _customEntry(
              _customSkillCtrl,
              'Add a skill',
              _customSkills,
              hint: 'Type a skill if it\'s not listed above',
            ),
          ],
        ),
        _FieldCard(
          icon: Icons.volunteer_activism_rounded,
          title: 'Spiritual gifts',
          subtitle: 'Your gifts for ministry',
          children: [
            _ChipSelector(
              label: 'Spiritual gifts',
              options: _giftOptions,
              values: _giftIds,
              onToggle: (id) => setState(() => _toggle(_giftIds, id)),
            ),
            _customEntry(
              _customGiftCtrl,
              'Add a gift',
              _customGifts,
              hint: 'Type a gift if it\'s not listed above',
            ),
          ],
        ),
        _FieldCard(
          icon: Icons.auto_awesome_rounded,
          title: 'Talents',
          subtitle: 'Natural abilities you bring',
          children: [
            _ChipSelector(
              label: 'Talents',
              options: _talentOptions,
              values: _talentIds,
              onToggle: (id) => setState(() => _toggle(_talentIds, id)),
            ),
            _customEntry(
              _customTalentCtrl,
              'Add a talent',
              _customTalents,
              hint: 'Type a talent if it\'s not listed above',
            ),
          ],
        ),
        _FieldCard(
          icon: Icons.favorite_border_rounded,
          title: 'Hobbies & interests',
          subtitle: 'What lights you up outside church',
          children: [
            _ChipSelector(
              label: 'Hobbies',
              options: _hobbyOptions,
              values: _hobbyIds,
              onToggle: (id) => setState(() => _toggle(_hobbyIds, id)),
            ),
            _customEntry(
              _customHobbyCtrl,
              'Add a hobby',
              _customHobbies,
              hint: 'Type a hobby or interest if not listed above',
            ),
          ],
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // STEP 4 — Work & Education
  // ──────────────────────────────────────────────────────────────────────────
  Widget _workPrivacyStep() {
    return _StepShell(
      title: _l.t('work_privacy'),
      subtitle: _l.t('work_sub'),
      step: 4,
      children: [
        // ── Education — one visibility control for the whole section ───────
        _FieldCard(
          icon: Icons.school_rounded,
          title: 'Education',
          subtitle: 'Add each qualification — we mark your highest for you',
          children: [
            _InlinePrivacyField(
              icon: Icons.school_outlined,
              label: 'Who can see your education',
              privacyKey: 'education',
              privacyByField: _privacyByField,
              onPrivacyChanged: (v) =>
                  setState(() => _privacyByField['education'] = v),
              child: _educationEditor(),
            ),
          ],
        ),

        // ── Work / jobs — supports multiple jobs ───────────────────────────
        _FieldCard(
          icon: Icons.work_rounded,
          title: 'Work',
          subtitle: 'Optional work information for church connection and care',
          children: [
            _InlinePrivacyField(
              icon: Icons.work_outline_rounded,
              label: 'Who can see your work',
              privacyKey: 'employment_status',
              privacyByField: _privacyByField,
              onPrivacyChanged: (v) => setState(() {
                // Single visibility shared across employment + occupation.
                _privacyByField['employment_status'] = v;
                _privacyByField['occupation'] = v;
              }),
              child: _SingleChoiceList(
                label: 'Employment status',
                options: _employmentOptions,
                value: _employmentStatusId,
                icon: Icons.work_outline_rounded,
                onChanged: (v) => setState(() => _employmentStatusId = v),
              ),
            ),
            _jobsEditor(),
          ],
        ),
      ],
    );
  }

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
                  color: _softSecondary(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_jobs.length}',
                  style: TextStyle(
                    color: _cfSecondary(context),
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
                    isPrimary ? _softSecondary(context) : _softPrimary(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isPrimary
                      ? _cfSecondary(context).withOpacity(0.5)
                      : _cfPrimary(context).withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        isPrimary ? _cfSecondary(context) : _cfPrimary(context),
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
                                  color: _cfSecondary(context),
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
                        color: _cfSecondary(context),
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
                    isHighest ? _softSecondary(context) : _softPrimary(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isHighest
                      ? _cfSecondary(context).withOpacity(0.5)
                      : _cfPrimary(context).withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        isHighest ? _cfSecondary(context) : _cfPrimary(context),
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
                                  color: _cfSecondary(context),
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

  Widget _buildNavigation() {
    final isLast = _step == _kStepLabels.length - 1;
    final canGo = _canContinue && !_saving;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: _cfSurface(context),
        border: Border(top: BorderSide(color: _cfLine(context))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_step > 0) ...[
            IconButton.outlined(
              onPressed:
                  _saving ? null : () => _goToStep(_step - 1, forward: false),
              icon: const Icon(Icons.arrow_back_rounded),
              style: IconButton.styleFrom(
                minimumSize: const Size(50, 50),
                foregroundColor: _cfText(context),
                side: BorderSide(color: _cfLine(context)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: FilledButton.icon(
                onPressed: canGo
                    ? () => isLast ? _finish() : _goToStep(_step + 1)
                    : null,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isLast
                            ? Icons.check_circle_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                label: Text(
                  isLast ? _l.t('complete_profile_btn') : _l.t('continue'),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  // The step accent stays readable on dark surfaces, where
                  // the deep brand teal blended in and looked disabled.
                  backgroundColor: isLast
                      ? _cfSecondary(context)
                      : _kStepAccents[_step.clamp(0, _kStepAccents.length - 1)],
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _cfLine(context),
                  disabledForegroundColor: _cfMuted(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ],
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
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      onChanged: readOnly
          ? null
          : (_) => setState(() {
                _markDirty();
              }),
      style: TextStyle(color: _cfText(context), fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        hintStyle: TextStyle(color: _cfMuted(context), fontSize: 12.5),
        helperText: helperText,
        helperStyle: TextStyle(color: _cfMuted(context), fontSize: 11),
        suffixIcon: readOnly
            ? Icon(Icons.lock_outline_rounded,
                color: _cfMuted(context), size: 18)
            : null,
        labelStyle: TextStyle(color: _cfMuted(context)),
        floatingLabelStyle: TextStyle(
          color: _cfPrimary(context),
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: _cfSurface(context),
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
                    deleteIconColor: _cfSecondary(context),
                    backgroundColor: _softSecondary(context),
                    side: BorderSide(
                        color: _cfSecondary(context).withOpacity(0.3)),
                    labelStyle: TextStyle(
                      color: _cfSecondary(context),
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
                backgroundColor: _cfSecondary(context),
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

// ── Header circular icon button (close / back) ───────────────────────────────
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.24)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ── Completion ring painter ───────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 3.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final bg = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bg);
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ── Step shell ────────────────────────────────────────────────────────────────
class _StepShell extends StatelessWidget {
  const _StepShell({
    required this.title,
    required this.subtitle,
    required this.children,
    required this.step,
  });
  final String title, subtitle;
  final int step;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      physics: const BouncingScrollPhysics(),
      itemCount: children.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _kStepAccents[step].withOpacity(0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _kStepAccents[step].withOpacity(0.35),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _kStepAccents[step].withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _kStepIcons[step],
                    size: 26,
                    color: _kStepAccents[step],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: _cfText(context),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: _cfMuted(context),
                          height: 1.3,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return children[i - 1];
      },
    );
  }
}

// ── Field card — primary layout unit ─────────────────────────────────────────
class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle,
    this.required = false,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool required;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _cfSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cfLine(context)),
        boxShadow: [
          BoxShadow(
            color: _cfPrimary(context).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isDark(context)
                    ? [
                        _cfPrimary(context).withOpacity(0.16),
                        _cfPrimary(context).withOpacity(0.06),
                      ]
                    : [_pPale, const Color(0xFFF2FAFB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(bottom: BorderSide(color: _cfLine(context))),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_cfPrimary(context), _primaryBright],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _cfPrimary(context).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 19),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: TextStyle(
                                color: _cfText(context),
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          if (required)
                            const Text(
                              ' *',
                              style: TextStyle(
                                color: _danger,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                        ],
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style:
                              TextStyle(color: _cfMuted(context), fontSize: 11),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Card body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Inline privacy field — wraps a field with a compact privacy control ───────
class _InlinePrivacyField extends StatelessWidget {
  const _InlinePrivacyField({
    required this.icon,
    required this.label,
    required this.privacyKey,
    required this.privacyByField,
    required this.onPrivacyChanged,
    required this.child,
  });
  final IconData icon;
  final String label, privacyKey;
  final Map<String, String> privacyByField;
  final ValueChanged<String> onPrivacyChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final currentId = privacyByField[privacyKey] ?? 'members';
    final level = _levelFor(currentId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _cfBg(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _cfLine(context)),
          ),
          child: Row(
            children: [
              Icon(level.icon, color: _cfPrimary(context), size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Visible to: ${level.label}',
                  style: TextStyle(
                    color: _cfMuted(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _CompactPrivacyPicker(
                value: currentId,
                onChanged: onPrivacyChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── FieldCard with built-in privacy (passes privacyKey down to body) ─────────
// We handle this via a separate widget that wraps _FieldCard and appends
// an inline privacy row at the bottom of the card body.
// Actually, since _FieldCard is final and we can't subclass, let's just build
// a dedicated wrapper used when we want card-level privacy.
// We already handle this by passing privacyKey — let's extend _FieldCard
// to render a privacy row in the body when privacyKey is given.
// To keep things clean, we'll make _FieldCard stateful when privacyKey is set.
// For now, the simpler approach: _InlinePrivacyField wraps individual fields,
// and for card-level privacy we add it as the last child in `children`.
// This is already done above in _workPrivacyStep.

// ── Birthday countdown ─────────────────────────────────────────────────────────
class _BirthdayCountdown extends StatelessWidget {
  const _BirthdayCountdown({required this.dob});
  final DateTime dob;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final nextBirthday = DateTime(now.year, dob.month, dob.day);
    final adjusted = nextBirthday.isBefore(now)
        ? DateTime(now.year + 1, dob.month, dob.day)
        : nextBirthday;
    final days = adjusted.difference(now).inDays;
    final age = now.year - dob.year - (nextBirthday.isAfter(now) ? 1 : 0);
    final isToday = days == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isToday ? _softSecondary(context) : _softPrimary(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isToday
              ? _cfSecondary(context)
              : _cfPrimary(context).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Text(
            isToday ? '🎂' : '🗓️',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday
                      ? 'Happy Birthday! 🎉'
                      : 'Next birthday in $days day${days == 1 ? '' : 's'}',
                  style: TextStyle(
                    color:
                        isToday ? _cfSecondary(context) : _cfPrimary(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Age: $age years old',
                  style: TextStyle(color: _cfMuted(context), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Compact privacy picker ─────────────────────────────────────────────────────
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _softPrimary(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _cfPrimary(context).withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(level.icon, size: 12, color: _cfPrimary(context)),
            const SizedBox(width: 4),
            Text(
              level.label,
              style: TextStyle(
                color: _cfPrimary(context),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 13,
              color: _cfPrimary(context),
            ),
          ],
        ),
      ),
      itemBuilder: (_) => _kPrivacyLevels
          .map(
            (l) => PopupMenuItem<String>(
              value: l.id,
              child: Row(
                children: [
                  Icon(l.icon, size: 16, color: _cfPrimary(context)),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        l.description,
                        style:
                            TextStyle(color: _cfMuted(context), fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ── Full privacy picker (for default visibility) ──────────────────────────────
class _PrivacyPicker extends StatelessWidget {
  const _PrivacyPicker({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _kPrivacyLevels.map((level) {
        final selected = value == level.id;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () => onChanged(level.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: selected ? _softPrimary(context) : _cfSurface(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? _cfPrimary(context) : _cfLine(context),
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor:
                        selected ? _cfPrimary(context) : _cfBg(context),
                    child: Icon(
                      level.icon,
                      color: selected ? Colors.white : _cfMuted(context),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          level.label,
                          style: TextStyle(
                            color: selected
                                ? _cfPrimary(context)
                                : _cfText(context),
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          level.description,
                          style:
                              TextStyle(color: _cfMuted(context), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      color: _cfPrimary(context),
                      size: 18,
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Social field with platform branding ───────────────────────────────────────
class _SocialField extends StatelessWidget {
  const _SocialField({
    required this.ctrl,
    required this.platform,
    required this.icon,
    required this.hint,
    required this.brand,
    this.keyboardType,
  });
  final TextEditingController ctrl;
  final String platform, hint;
  final FaIconData icon;
  final Color brand;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(color: _cfText(context), fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: platform,
        hintText: hint,
        hintStyle: TextStyle(color: _cfMuted(context), fontSize: 12),
        labelStyle: TextStyle(color: _cfMuted(context)),
        floatingLabelStyle: TextStyle(
          color: brand,
          fontWeight: FontWeight.w800,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: brand.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: FaIcon(icon, color: brand, size: 16),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 46,
          minHeight: 46,
        ),
        filled: true,
        fillColor: _cfSurface(context),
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
          borderSide: BorderSide(color: brand, width: 1.8),
        ),
      ),
    );
  }
}

// ── Linked family card (old-style): family info + nested members + add btn ────
// ── Big choice button (Select / Create family) ───────────────────────────────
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
    return Material(
      color: _cfSurface(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cfPrimary(context), width: 1.5),
            gradient: LinearGradient(
              colors: [_softPrimary(context), _cfSurface(context)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 26, color: _cfPrimary(context)),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _cfPrimary(context),
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkedFamilyCard extends StatelessWidget {
  const _LinkedFamilyCard({
    required this.family,
    required this.relationshipLabel,
    required this.onEditRelationship,
    required this.onAddMember,
    required this.onRemoveFamily,
    required this.onRemoveMember,
  });
  final Map<String, dynamic> family;
  final String relationshipLabel;
  final VoidCallback onEditRelationship;
  final VoidCallback onAddMember;
  final VoidCallback onRemoveFamily;
  final ValueChanged<int> onRemoveMember;

  @override
  Widget build(BuildContext context) {
    final name = (family['family_name'] ?? 'Family').toString();
    final desc = (family['family_description'] ?? '').toString();
    final isHead = family['is_head'] == true;
    final isNew = family['is_new'] == true;
    final members = (family['members'] as List?) ?? const [];

    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: _cfSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cfLine(context)),
        boxShadow: [
          BoxShadow(
            color: _cfPrimary(context).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 13, 8, 13),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isDark(context)
                    ? [
                        _cfPrimary(context).withOpacity(0.16),
                        _cfPrimary(context).withOpacity(0.06),
                      ]
                    : [_pPale, const Color(0xFFF2FAFB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(bottom: BorderSide(color: _cfLine(context))),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_cfPrimary(context), _primaryBright],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _cfText(context),
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (isNew) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _cfSecondary(context),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'New',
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
                      if (desc.isNotEmpty)
                        Text(
                          desc,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(color: _cfMuted(context), fontSize: 11),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: _danger,
                    size: 20,
                  ),
                  onPressed: onRemoveFamily,
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Your relationship row
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                  decoration: BoxDecoration(
                    color: relationshipLabel.isEmpty
                        ? _softWarn(context)
                        : _cfBg(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_rounded,
                        size: 16,
                        color: relationshipLabel.isEmpty
                            ? _warning
                            : _cfPrimary(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          relationshipLabel.isEmpty
                              ? 'Set your role in this family'
                              : 'Your role: $relationshipLabel'
                                  '${isHead ? ' · Head' : ''}',
                          style: TextStyle(
                            color: relationshipLabel.isEmpty
                                ? _warning
                                : _cfText(context),
                            fontSize: 12,
                            fontWeight: relationshipLabel.isEmpty
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit relationship',
                        icon: Icon(
                          relationshipLabel.isEmpty
                              ? Icons.arrow_forward_rounded
                              : Icons.edit_rounded,
                          size: 16,
                          color: _cfPrimary(context),
                        ),
                        onPressed: onEditRelationship,
                      ),
                    ],
                  ),
                ),

                if (members.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Family members',
                    style: TextStyle(
                      color: _cfText(context),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  ...members.asMap().entries.map((me) {
                    final m = me.value as Map;
                    final rel = (m['relationship'] ?? '').toString();
                    final contact = (m['contact'] ?? '').toString();
                    final sub = [
                      if (rel.isNotEmpty) rel,
                      if (contact.isNotEmpty) contact,
                    ].join(' · ');
                    return _MemberTile(
                      name: (m['full_name'] ?? '').toString(),
                      subtitle: sub,
                      isChurchMember: m['is_church_member'] == true,
                      onRemove: () => onRemoveMember(me.key),
                    );
                  }),
                ],

                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 13,
                      color: _cfMuted(context),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Add members who are children or have no smartphone.',
                        style: TextStyle(
                          color: _cfMuted(context),
                          fontSize: 10.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onAddMember,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Add member to this family'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: _cfPrimary(context),
                      side: BorderSide(color: _cfPrimary(context), width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
}

// ── Member tile ────────────────────────────────────────────────────────────────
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
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _cfSurface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cfLine(context)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: _softPrimary(context),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: _cfPrimary(context),
                fontWeight: FontWeight.w900,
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
                    Text(
                      name,
                      style: TextStyle(
                        color: _cfText(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    if (isChurchMember) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _softSecondary(context),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Member',
                          style: TextStyle(
                            color: _cfSecondary(context),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: _cfMuted(context), fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: _cfMuted(context),
              size: 18,
            ),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

// ── Summary row (for confirmation sheet) ──────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _softPrimary(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: _cfPrimary(context), size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: _cfMuted(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: _cfText(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info note ────────────────────────────────────────────────────────────────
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: _cfText(context),
                height: 1.35,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: _cfSurface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: date == null ? _cfLine(context) : _cfPrimary(context),
            width: date == null ? 1 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month_rounded,
              color: date == null ? _cfMuted(context) : _cfPrimary(context),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                date == null
                    ? (required ? '$label *' : label)
                    : DateFormat.yMMMd().format(date!),
                style: TextStyle(
                  color: date == null ? _cfMuted(context) : _cfText(context),
                  fontWeight: date == null ? FontWeight.w500 : FontWeight.w700,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: date == null ? _cfMuted(context) : _cfPrimary(context),
            ),
          ],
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
        _Label(label: label, required: required),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options
              .map(
                (option) => ChoiceChip(
                  label: Text(option.label),
                  selected: value == option.id,
                  onSelected: (_) => onChanged(option.id),
                  selectedColor: _cfPrimary(context),
                  backgroundColor: _cfSurface(context),
                  side: BorderSide(
                    color: value == option.id
                        ? _cfPrimary(context)
                        : _cfLine(context),
                  ),
                  labelStyle: TextStyle(
                    color: value == option.id ? Colors.white : _cfText(context),
                    fontWeight:
                        value == option.id ? FontWeight.w700 : FontWeight.w500,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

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
        _Label(label: label, required: required),
        const SizedBox(height: 8),
        ...options.map((option) {
          final selected = value == option.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => onChanged(option.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: selected ? _softPrimary(context) : _cfSurface(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? _cfPrimary(context) : _cfLine(context),
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(icon,
                        color:
                            selected ? _cfPrimary(context) : _cfMuted(context),
                        size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        option.label,
                        style: TextStyle(
                          color:
                              selected ? _cfPrimary(context) : _cfText(context),
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.check_circle_rounded,
                        color: _cfPrimary(context),
                        size: 18,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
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
    if (options.length > 8) {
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
        _Label(label: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final selected = values.contains(option.id);
            return FilterChip(
              label: Text(option.label),
              selected: selected,
              onSelected: (_) => onToggle(option.id),
              selectedColor: _softSecondary(context),
              checkmarkColor: _cfSecondary(context),
              backgroundColor: _cfSurface(context),
              side: BorderSide(
                  color: selected ? _cfSecondary(context) : _cfLine(context)),
              labelStyle: TextStyle(
                color: selected ? _cfSecondary(context) : _cfText(context),
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }).toList(),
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
                      : _cfSecondary(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.checklist_rounded,
                  color: values.isEmpty
                      ? _cfMuted(context)
                      : _cfSecondary(context),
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
                        : _softSecondary(context),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: values.isEmpty
                          ? _cfLine(context)
                          : _cfSecondary(context),
                    ),
                  ),
                  child: Text(
                    '${values.length}',
                    style: TextStyle(
                      color: values.isEmpty
                          ? _cfMuted(context)
                          : _cfSecondary(context),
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
                          activeColor: _cfSecondary(ctx),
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
    return Text(
      required ? '$label *' : label,
      style: TextStyle(
        color: _cfText(context),
        fontSize: 13,
        fontWeight: FontWeight.w800,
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
