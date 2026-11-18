// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/custom_code/widgets/index.dart';
import '/custom_code/actions/index.dart';
import '/flutter_flow/custom_functions.dart';

// Custom imports
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:readmore/readmore.dart';

// Design Constants â Modern Refined
const double _kSectionGap = 20.0;
const double _kFieldGap = 10.0;
const double _kAvatarRadius = 48.0;
const double _kCardRadius = 20.0;
const double _kButtonRadius = 12.0;
const double _kChipRadius = 100.0; // Pill-shaped chips
const double _kCollapsedAppBarHeight = 56.0;
const double _kExpandedHeaderHeight = 240.0;
const double _kTabBarHeight = 52.0;
const double _kBioToTabSpacing = 16.0;

// Modern Premium Color Scheme
class _AppColors {
  final Color primary;
  final Color secondary;
  final Color primaryBackground;
  final Color secondaryBackground;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color surface;
  final Color whatsappGreen;
  final Color whatsappGreenLight;
  final Color whatsappGreenDark;
  final Color whatsappBackground;

  const _AppColors({
    required this.primary,
    required this.secondary,
    required this.primaryBackground,
    required this.secondaryBackground,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.surface,
    required this.whatsappGreen,
    required this.whatsappGreenLight,
    required this.whatsappGreenDark,
    required this.whatsappBackground,
  });

  factory _AppColors.fromContext(
    BuildContext context, {
    required Color primaryColor,
    Color? secondaryColor,
    Color? primaryBackgroundColor,
    Color? secondaryBackgroundColor,
    Color? borderColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Modern vivid blue accent palette
    const accentBase = Color(0xFF0A7CFF);
    const accentLight = Color(0xFF3D9EFF);
    const accentDark = Color(0xFF0056CC);

    final resolvedPrimary =
        primaryColor == const Color(0xFF075E54) ? accentBase : primaryColor;

    return _AppColors(
      primary: resolvedPrimary,
      secondary: secondaryColor ?? accentLight,
      primaryBackground: primaryBackgroundColor ??
          (isDark ? const Color(0xFF0F1117) : const Color(0xFFF5F6FA)),
      secondaryBackground: secondaryBackgroundColor ??
          (isDark ? const Color(0xFF1A1D27) : const Color(0xFFFFFFFF)),
      borderColor: borderColor ??
          (isDark ? const Color(0xFF252836) : const Color(0xFFEAECF2)),
      textPrimary: isDark ? const Color(0xFFF0F2FF) : const Color(0xFF141928),
      textSecondary: isDark ? const Color(0xFF8B91A8) : const Color(0xFF6B7490),
      success: const Color(0xFF00C07F),
      warning: const Color(0xFFFFAB2E),
      error: const Color(0xFFFF4D6D),
      info: const Color(0xFF3D9EFF),
      surface: secondaryBackgroundColor ??
          (isDark ? const Color(0xFF1A1D27) : const Color(0xFFFFFFFF)),
      whatsappGreen:
          resolvedPrimary == accentBase ? accentDark : resolvedPrimary,
      whatsappGreenLight: resolvedPrimary == accentBase
          ? accentBase
          : resolvedPrimary.withOpacity(0.85),
      whatsappGreenDark: resolvedPrimary == accentBase
          ? accentDark
          : resolvedPrimary.withOpacity(0.7),
      whatsappBackground:
          isDark ? const Color(0xFF0A0D14) : const Color(0xFFF0F3FF),
    );
  }
}

// Localization
class _ProfileLocalizations {
  final BuildContext context;

  _ProfileLocalizations(this.context);

  bool get isSwahili {
    try {
      final locale = Localizations.localeOf(context);
      return locale.languageCode == 'sw';
    } catch (_) {
      return false;
    }
  }

  Map<String, String> get strings {
    return isSwahili ? _swahiliStrings : _englishStrings;
  }

  static final Map<String, String> _englishStrings = {
    'profile': 'Profile',
    'basicInfo': 'Basic Information',
    'contact': 'Contact',
    'social': 'Social Accounts',
    'leadership': 'Leadership',
    'involvement': 'Church Involvement',
    'education': 'Education',
    'employment': 'Employment',
    'skills': 'Skills',
    'gifts': 'Gifts',
    'talents': 'Talents',
    'hobbies': 'Hobbies',
    'edit': 'Edit',
    'save': 'Save',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'update': 'Update',
    'chat': 'Chat',
    'message': 'Message',
    'call': 'Call',
    'email': 'Email',
    'phone': 'Phone',
    'address': 'Address',
    'gender': 'Gender',
    'dateOfBirth': 'Date of Birth',
    'maritalStatus': 'Marital Status',
    'marriageAnniversary': 'Marriage Anniversary',
    'fullName': 'Full Name',
    'displayName': 'Name',
    'church': 'Church',
    'online': 'Online',
    'offline': 'Offline',
    'verified': 'Verified',
    'active': 'Active',
    'past': 'Past',
    'loading': 'Loading...',
    'noData': 'No data available',
    'viewMore': 'More',
    'viewLess': 'Close',
    'memberSince': 'Member since',
    'takePhoto': 'Take Photo',
    'chooseFromGallery': 'Choose from Gallery',
    'removePhoto': 'Remove Photo',
    'saveChanges': 'Save Changes',
    'changesSaved': 'Changes saved successfully',
    'errorSaving': 'Error saving changes',
    'bio': 'Bio',
    'registrationId': 'Registration ID',
    'leaveApp': 'Leave App?',
    'leaveAppMessage': 'You are about to open an external app. Continue?',
    'visitAccount': 'Visit @%s on %s',
    'yes': 'Yes',
    'no': 'No',
    'addCustom': 'Add Custom',
    'enterCustom': 'Enter custom item',
    'selectItems': 'Select Items',
    'educationLevel': 'Education Level',
    'institution': 'Institution',
    'fieldOfStudy': 'Field of Study',
    'completionYear': 'Completion Year',
    'employmentStatus': 'Employment Status',
    'occupations': 'Occupations',
    'addNew': 'Add New',
    'cannotEditPhone':
        'Phone number is used for authentication and cannot be changed',
    'cannotEditEmail': 'Email is used for authentication and cannot be changed',
    'tapToSelect': 'Tap to select',
    'selected': 'selected',
    'apply': 'Apply',
    'search': 'Search...',
    'noItemsFound': 'No items found',
    'noOptionsAvailable': 'No options available',
    'customItems': 'Custom Items',
    'availableItems': 'Available Items',
    'addYourOwn': 'Add your own if not listed above',
    'typeAndPressEnter': 'Type and press comma to add',
    'multiSelectHint': 'You can select multiple items',
    'ageGroup': 'Age Group',
    'add': 'Add',
    'occupation': 'Occupation',
    'employer': 'Employer',
  };

  static final Map<String, String> _swahiliStrings = {
    'profile': 'Wasifu',
    'basicInfo': 'Taarifa za Msingi',
    'contact': 'Mawasiliano',
    'social': 'Akaunti za Kijamii',
    'leadership': 'Uongozi',
    'involvement': 'Ushiriki Kanisani',
    'education': 'Elimu',
    'employment': 'Ajira',
    'skills': 'Ujuzi',
    'gifts': 'Karama',
    'talents': 'Talanta',
    'hobbies': 'Vichezo',
    'edit': 'Hariri',
    'save': 'Hifadhi',
    'cancel': 'Ghairi',
    'delete': 'Futa',
    'update': 'Sasisha',
    'chat': 'Sema',
    'message': 'Ujumbe',
    'call': 'Piga Simu',
    'email': 'Barua Pepe',
    'phone': 'Simu',
    'address': 'Anwani',
    'gender': 'Jinsia',
    'dateOfBirth': 'Tarehe ya Kuzaliwa',
    'maritalStatus': 'Hali ya Ndoa',
    'marriageAnniversary': 'Maadhimishyo ya Ndoa',
    'fullName': 'Jina Kamili',
    'displayName': 'Jina',
    'church': 'Kanisa',
    'online': 'Mtandaoni',
    'offline': 'Nje ya Mtandao',
    'verified': 'Imethibitishwa',
    'active': 'Inaendelea',
    'past': 'Imeisha',
    'loading': 'Inapakia...',
    'noData': 'Hakuna data',
    'viewMore': 'Zaidi',
    'viewLess': 'Funga',
    'memberSince': 'Mwanachama tangu',
    'takePhoto': 'Piga Picha',
    'chooseFromGallery': 'Chagua kutoka kwenye Hakikishi',
    'removePhoto': 'Ondoa Picha',
    'saveChanges': 'Hifadhi Mabadiliko',
    'changesSaved': 'Mabadiliko yamehifadhiwa',
    'errorSaving': 'Hitilafu wakati wa kuhifadhi',
    'bio': 'Wasifu',
    'registrationId': 'Nambari ya Usajili',
    'leaveApp': 'Toka kwenye Programu?',
    'leaveAppMessage': 'Unakaribia kufungua programu nyingine. Endelea?',
    'visitAccount': 'Tembelea @%s kwenye %s',
    'yes': 'Ndiyo',
    'no': 'Hapana',
    'addCustom': 'Ongeza Maalum',
    'enterCustom': 'Weka kitu maalum',
    'selectItems': 'Chagua Vitu',
    'educationLevel': 'Kiwango cha Elimu',
    'institution': 'Taasisi',
    'fieldOfStudy': 'Sehemu ya Kusoma',
    'completionYear': 'Mwaka wa Kumaliza',
    'employmentStatus': 'Hali ya Ajira',
    'occupations': 'Kazi',
    'addNew': 'Ongeza Mpya',
    'cannotEditPhone':
        'Nambari ya simu inatumika kwa uthibitishaji na haiwezi kubadilishwa',
    'cannotEditEmail':
        'Barua pepe inatumika kwa uthibitishaji na haiwezi kubadilishwa',
    'tapToSelect': 'Gusa ili kuchagua',
    'selected': 'imechaguliwa',
    'apply': 'Tumia',
    'search': 'Tafuta...',
    'noItemsFound': 'Hakuna vitu vilivyopatikana',
    'noOptionsAvailable': 'Hakuna chaguzi zilizopo',
    'customItems': 'Vitu Maalum',
    'availableItems': 'Vitu Vinavyopatikana',
    'addYourOwn': 'Add your own if not listed above',
    'typeAndPressEnter': 'Chapa na ubonyeze koma kuongeza',
    'multiSelectHint': 'You can select multiple items',
    'ageGroup': 'Kundi la Umri',
    'add': 'Ongeza',
    'occupation': 'Kazi',
    'employer': 'Mwajiri',
  };

  String get(String key) => strings[key] ?? key;

  String formatVisitAccount(String username, String platform) {
    final template = get('visitAccount');
    return template.replaceAll('%s', username).replaceAll('%s', platform);
  }
}

// Helper Functions
class _ProfileHelpers {
  static String getInitials(String? fullName) {
    if (fullName == null || fullName.isEmpty) return '?';
    final parts =
        fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    if (parts.length == 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return '${parts[0][0]}${parts[1][0]}${parts.last[0]}'.toUpperCase();
  }

  static String getDisplayName(Map<String, dynamic> userData) {
    final firstName = userData['first_name'] ?? '';
    final lastName = userData['last_name'] ?? '';
    return '$firstName $lastName'.trim();
  }

  static String getFullName(Map<String, dynamic> userData) {
    final firstName = userData['first_name'] ?? '';
    final middleName = userData['middle_name'] ?? '';
    final lastName = userData['last_name'] ?? '';
    if (middleName.isNotEmpty) {
      return '$firstName $middleName $lastName'.trim();
    }
    return '$firstName $lastName'.trim();
  }

  static String formatDate(dynamic dateValue) {
    if (dateValue == null) return '';
    try {
      final dateString = dateValue.toString();
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateValue.toString();
    }
  }

  static Color getColorFromName(String name) {
    final colors = [
      const Color(0xFF5B5BD6), // Indigo
      const Color(0xFF0A7CFF), // Vivid blue
      const Color(0xFF00A96E), // Emerald
      const Color(0xFFE54D2E), // Tomato
      const Color(0xFFAB5CFA), // Purple
      const Color(0xFF0090FF), // Sky
      const Color(0xFFE93D82), // Pink
      const Color(0xFFF76B15), // Orange
      const Color(0xFF12A594), // Teal
    ];
    if (name.isEmpty) return colors[0];
    final hash = name.codeUnits.fold(0, (int acc, int unit) => acc + unit);
    return colors[hash % colors.length];
  }

  static String cleanSocialUsername(String username) {
    if (username.isEmpty) return '';
    username = username
        .replaceAll(RegExp(r'https?://(www\.)?'), '')
        .replaceAll('facebook.com/', '')
        .replaceAll('instagram.com/', '')
        .replaceAll('twitter.com/', '')
        .replaceAll('x.com/', '')
        .replaceAll('tiktok.com/@', '')
        .replaceAll('youtube.com/', '')
        .replaceAll('youtu.be/', '')
        .replaceAll('linkedin.com/in/', '')
        .replaceAll('wa.me/', '')
        .replaceAll('+', '')
        .trim();
    return username;
  }

  static String getSocialDisplayName(String platform, String username) {
    String clean = cleanSocialUsername(username);
    if (platform == 'whatsapp' && clean.startsWith('+')) {
      return clean;
    }
    if (clean.startsWith('@')) {
      return clean;
    }
    return '@$clean';
  }

  static int? safeExtractId(dynamic item) {
    try {
      if (item == null) return null;
      if (item is GenderStruct) return item.id;
      if (item is MaritalStatusStruct) return item.id;
      if (item is AgeGroupsStruct) return item.id;
      if (item is FormalEducationLevelStruct) return item.id;
      if (item is EmploymentStatusStruct) return item.id;
      if (item is SkillsStruct) return item.id;
      if (item is GiftsStruct) return item.id;
      if (item is TalentsStruct) return item.id;
      if (item is HobbiesStruct) return item.id;
      if (item is OccupationsStruct) return item.id;
      if (item is Map<String, dynamic>) {
        return item['id'] ?? item['Id'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static String resolveDisplayText(dynamic item) {
    if (item == null) return '';
    if (item is Map<String, dynamic>) {
      return item['name'] ??
          item['occupation_name'] ??
          item['status_name'] ??
          item['education_level'] ??
          item['full_name'] ??
          item['group_name'] ??
          '';
    }
    if (item is GenderStruct) return item.name ?? '';
    if (item is MaritalStatusStruct) return item.statusName ?? '';
    if (item is AgeGroupsStruct) return item.groupName ?? '';
    if (item is FormalEducationLevelStruct) return item.educationLevel ?? '';
    if (item is EmploymentStatusStruct) return item.statusName ?? '';
    if (item is SkillsStruct) return item.name ?? '';
    if (item is GiftsStruct) return item.name ?? '';
    if (item is TalentsStruct) return item.name ?? '';
    if (item is HobbiesStruct) return item.name ?? '';
    if (item is OccupationsStruct) return item.occupationName ?? '';
    return '';
  }
}

// Modern Info Field Widget â supports both display mode and real editable TextField mode
class _TextFieldContainer extends StatelessWidget {
  final String label;
  final String value;
  final bool isEditable;
  final bool showEditIcon;
  final VoidCallback? onEdit;
  final VoidCallback? onTap;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final _AppColors colors;
  final bool isReadOnly;
  final TextAlign textAlign;
  final int? maxLines;
  final bool showPrefixIcon;
  // When controller is provided, renders a real TextField (for edit dialogs)
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  const _TextFieldContainer({
    required this.label,
    required this.value,
    required this.colors,
    this.isEditable = false,
    this.showEditIcon = false,
    this.onEdit,
    this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.isReadOnly = true,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.showPrefixIcon = true,
    this.controller,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    // If a controller is provided, render as a real input field
    if (controller != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: colors.primaryBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderColor, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (prefixIcon != null && showPrefixIcon) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: colors.whatsappGreenLight.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: prefixIcon),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    maxLines: maxLines ?? 1,
                    textAlign: textAlign,
                    readOnly:
                        onTap != null && isEditable == false ? true : false,
                    onTap: onTap,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 13),
                      hintText: 'â',
                      hintStyle: TextStyle(
                          color: colors.textSecondary, fontSize: 14.5),
                    ),
                  ),
                ),
                if (suffixIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: suffixIcon!,
                  ),
              ],
            ),
          ),
        ],
      );
    }

    // Display-only mode (no controller)
    final isTappable = isEditable && onTap != null;
    return GestureDetector(
      onTap: isEditable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: colors.primaryBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isTappable
                ? colors.whatsappGreenLight.withOpacity(0.35)
                : colors.borderColor,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (prefixIcon != null && showPrefixIcon) ...[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.whatsappGreenLight.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: prefixIcon),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value.isNotEmpty ? value : 'â',
                    style: TextStyle(
                      fontSize: 14.5,
                      color: isTappable
                          ? colors.whatsappGreenLight
                          : (value.isNotEmpty
                              ? colors.textPrimary
                              : colors.textSecondary),
                      fontWeight:
                          isTappable ? FontWeight.w600 : FontWeight.w400,
                      height: 1.3,
                    ),
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                    textAlign: textAlign,
                  ),
                ],
              ),
            ),
            if (showEditIcon && onEdit != null)
              GestureDetector(
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: colors.borderColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.edit_outlined,
                        size: 14, color: colors.textSecondary),
                  ),
                ),
              ),
            if (suffixIcon != null) suffixIcon!,
            if (isTappable && prefixIcon == null)
              Icon(Icons.chevron_right_rounded,
                  size: 18, color: colors.whatsappGreenLight),
          ],
        ),
      ),
    );
  }
}

// Enhanced Selection Bottom Sheet
class _SelectionBottomSheet {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required List<dynamic> items,
    required List<String> selectedNames,
    required String Function(dynamic) displayText,
    required Function(List<String>) onSelectionChanged,
    required _AppColors colors,
    required _ProfileLocalizations localizations,
    bool multiSelect = true,
    bool searchable = true,
    List<String>? customItems,
    Function(List<String>)? onCustomItemsChanged,
    String? customItemName,
  }) async {
    final TextEditingController searchController = TextEditingController();
    List<dynamic> filteredItems = List.from(items);
    List<String> currentSelectedNames = List.from(selectedNames);
    List<String> currentCustomItems = List.from(customItems ?? []);
    final TextEditingController customController = TextEditingController();

    void filterItems(String query) {
      if (query.isEmpty) {
        filteredItems = List.from(items);
      } else {
        filteredItems = items.where((item) {
          final text = displayText(item).toLowerCase();
          return text.contains(query.toLowerCase());
        }).toList();
      }
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void addCustomItem() {
              final text = customController.text.trim();
              if (text.isNotEmpty && !currentCustomItems.contains(text)) {
                setModalState(() {
                  currentCustomItems.add(text);
                  customController.clear();
                });
              }
            }

            void removeCustomItem(int index) {
              setModalState(() {
                currentCustomItems.removeAt(index);
              });
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: colors.secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                    decoration: BoxDecoration(
                      color: colors.secondaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      border: Border(
                        bottom: BorderSide(color: colors.borderColor, width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: colors.textSecondary, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  if (searchable)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setModalState(() {
                            filterItems(value);
                          });
                        },
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: localizations.get('search'),
                          hintStyle: TextStyle(
                              color: colors.textSecondary, fontSize: 14),
                          prefixIcon: Icon(Icons.search_rounded,
                              color: colors.textSecondary, size: 20),
                          suffixIcon: searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.close_rounded,
                                      size: 18, color: colors.textSecondary),
                                  onPressed: () {
                                    searchController.clear();
                                    setModalState(() {
                                      filterItems('');
                                    });
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: colors.primaryBackground,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: colors.primary, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                  if (customItemName != null && onCustomItemsChanged != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primaryBackground.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(_kCardRadius),
                          border: Border.all(color: colors.borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizations.isSwahili
                                  ? 'Ongeza $customItemName chako ambacho hakijaorodheshwa'
                                  : 'Add your $customItemName if not listed',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: customController,
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: colors.textPrimary),
                                    decoration: InputDecoration(
                                      hintText: localizations.isSwahili
                                          ? 'Andika hapa'
                                          : 'Type here',
                                      hintStyle: TextStyle(
                                          color: colors.textSecondary,
                                          fontSize: 14),
                                      filled: true,
                                      fillColor: colors.primaryBackground,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 11),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: colors.borderColor),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: colors.borderColor),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: colors.primary, width: 1.5),
                                      ),
                                    ),
                                    onSubmitted: (_) => addCustomItem(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: addCustomItem,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                  ),
                                  child: Text(localizations.get('add'),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (currentCustomItems.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizations.get('customItems'),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                currentCustomItems.asMap().entries.map((entry) {
                              return Chip(
                                label: Text(entry.value),
                                backgroundColor:
                                    colors.success.withOpacity(0.1),
                                side: BorderSide(color: colors.success),
                                deleteIcon: Icon(Icons.close,
                                    size: 16, color: colors.error),
                                onDeleted: () => removeCustomItem(entry.key),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  Expanded(
                    child: filteredItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.inbox_outlined,
                                    size: 40, color: colors.textSecondary),
                                const SizedBox(height: 12),
                                Text(
                                  localizations.get('noItemsFound'),
                                  style: TextStyle(
                                      color: colors.textSecondary,
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final itemName = displayText(item);
                              final isSelected =
                                  currentSelectedNames.contains(itemName);

                              return InkWell(
                                onTap: () {
                                  setModalState(() {
                                    if (multiSelect) {
                                      if (isSelected) {
                                        currentSelectedNames.remove(itemName);
                                      } else {
                                        currentSelectedNames.add(itemName);
                                      }
                                    } else {
                                      currentSelectedNames = [itemName];
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 13),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.whatsappGreenLight
                                            .withOpacity(0.06)
                                        : Colors.transparent,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          itemName,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            color: isSelected
                                                ? colors.whatsappGreenLight
                                                : colors.textPrimary,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      if (multiSelect)
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 150),
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? colors.whatsappGreenLight
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: isSelected
                                                  ? colors.whatsappGreenLight
                                                  : colors.borderColor,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: isSelected
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        )
                                      else
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 150),
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isSelected
                                                ? colors.whatsappGreenLight
                                                : Colors.transparent,
                                            border: Border.all(
                                              color: isSelected
                                                  ? colors.whatsappGreenLight
                                                  : colors.borderColor,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: isSelected
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  size: 13,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    decoration: BoxDecoration(
                      border: Border(
                          top: BorderSide(color: colors.borderColor, width: 1)),
                      color: colors.secondaryBackground,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (multiSelect)
                          Text(
                            localizations.get('multiSelectHint'),
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: colors.primaryBackground,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${currentSelectedNames.length + currentCustomItems.length} ${localizations.get('selected')}',
                                style: TextStyle(
                                  color: colors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                onSelectionChanged(currentSelectedNames);
                                if (onCustomItemsChanged != null) {
                                  onCustomItemsChanged(currentCustomItems);
                                }
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 28, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                localizations.get('apply'),
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600),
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
          },
        );
      },
    );
  }
}

// Simple Dropdown for single selection
class _SimpleDropdown extends StatelessWidget {
  final String label;
  final String hintText;
  final List<dynamic> items;
  final int? selectedId;
  final String Function(dynamic) displayText;
  final ValueChanged<int?> onChanged;
  final _AppColors colors;
  final _ProfileLocalizations localizations;

  const _SimpleDropdown({
    required this.label,
    required this.hintText,
    required this.items,
    required this.selectedId,
    required this.displayText,
    required this.onChanged,
    required this.colors,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    final selectedItem = selectedId != null
        ? items.firstWhere(
            (item) => _ProfileHelpers.safeExtractId(item) == selectedId,
            orElse: () => null,
          )
        : null;
    final displayValue =
        selectedItem != null ? displayText(selectedItem) : hintText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () {
            _showSelectionDialog(context);
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: colors.primaryBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderColor, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    displayValue,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: selectedItem != null
                          ? colors.textPrimary
                          : colors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: colors.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSelectionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: colors.secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                decoration: BoxDecoration(
                  color: colors.secondaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  border: Border(
                    bottom: BorderSide(color: colors.borderColor, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded,
                          color: colors.textSecondary, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.inbox_outlined,
                                size: 40, color: colors.textSecondary),
                            const SizedBox(height: 12),
                            Text(
                              localizations.get('noOptionsAvailable'),
                              style: TextStyle(
                                  color: colors.textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final itemId = _ProfileHelpers.safeExtractId(item);
                          final isSelected = selectedId == itemId;
                          final display = displayText(item);

                          return InkWell(
                            onTap: () {
                              onChanged(itemId);
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.whatsappGreenLight
                                        .withOpacity(0.06)
                                    : Colors.transparent,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      display,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        color: isSelected
                                            ? colors.whatsappGreenLight
                                            : colors.textPrimary,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(Icons.check_rounded,
                                        size: 18,
                                        color: colors.whatsappGreenLight),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Modern Editable Section Card
class _EditableSection extends StatelessWidget {
  final String title;
  final Widget child;
  final IconData icon;
  final VoidCallback onEdit;
  final _AppColors colors;
  final bool isEditable;

  const _EditableSection({
    required this.title,
    required this.child,
    required this.icon,
    required this.onEdit,
    required this.colors,
    this.isEditable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colors.secondaryBackground,
        borderRadius: BorderRadius.circular(_kCardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.whatsappGreenLight.withOpacity(0.18),
                        colors.whatsappGreenLight.withOpacity(0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: colors.whatsappGreenLight),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
                if (isEditable)
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colors.whatsappGreenLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colors.whatsappGreenLight.withOpacity(0.25),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined,
                              size: 12, color: colors.whatsappGreenLight),
                          const SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.whatsappGreenLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.borderColor,
                    colors.borderColor.withOpacity(0),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

// Modern Chip List
class _ChipList extends StatelessWidget {
  final List<String> items;
  final _AppColors colors;
  final Color? backgroundColor;

  const _ChipList({
    required this.items,
    required this.colors,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final _ProfileLocalizations localizations = _ProfileLocalizations(context);

    if (items.isEmpty) {
      return Row(
        children: [
          Icon(Icons.inbox_outlined, size: 16, color: colors.textSecondary),
          const SizedBox(width: 8),
          Text(
            localizations.get('noData'),
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final chipBg =
        backgroundColor ?? colors.whatsappGreenLight.withOpacity(0.1);
    final chipFg = backgroundColor != null
        ? colors.textPrimary
        : colors.whatsappGreenLight;

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: chipBg,
            borderRadius: BorderRadius.circular(_kChipRadius),
            border: Border.all(
              color: chipFg.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Text(
            item,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: chipFg,
              letterSpacing: 0.1,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Social Accounts Grid - Updated to show icons only with better visit message
class _SocialAccountsGrid extends StatelessWidget {
  final Map<String, String> accounts;
  final _AppColors colors;
  final Function(String, String) onTap;

  const _SocialAccountsGrid({
    required this.accounts,
    required this.colors,
    required this.onTap,
  });

  static const Map<String, Map<String, dynamic>> _platforms = {
    'facebook': {
      'icon': FontAwesomeIcons.facebook,
      'color': Color(0xFF1877F2),
      'displayName': 'Facebook',
      'prefix': 'https://facebook.com/',
    },
    'instagram': {
      'icon': FontAwesomeIcons.instagram,
      'color': Color(0xFFE4405F),
      'displayName': 'Instagram',
      'prefix': 'https://instagram.com/',
    },
    'x_twitter': {
      'icon': FontAwesomeIcons.xTwitter,
      'color': Colors.black,
      'displayName': 'X (Twitter)',
      'prefix': 'https://twitter.com/',
    },
    'linkedin': {
      'icon': FontAwesomeIcons.linkedin,
      'color': Color(0xFF0A66C2),
      'displayName': 'LinkedIn',
      'prefix': 'https://linkedin.com/in/',
    },
    'whatsapp': {
      'icon': FontAwesomeIcons.whatsapp,
      'color': Color(0xFF25D366),
      'displayName': 'WhatsApp',
      'prefix': 'https://wa.me/',
    },
    'youtube': {
      'icon': FontAwesomeIcons.youtube,
      'color': Color(0xFFFF0000),
      'displayName': 'YouTube',
      'prefix': 'https://youtube.com/',
    },
    'tiktok': {
      'icon': FontAwesomeIcons.tiktok,
      'color': Colors.black,
      'displayName': 'TikTok',
      'prefix': 'https://tiktok.com/@',
    },
  };

  @override
  Widget build(BuildContext context) {
    final _ProfileLocalizations localizations = _ProfileLocalizations(context);

    // Filter to only platforms that have data
    final List<MapEntry<String, Map<String, dynamic>>> platformEntries =
        _platforms.entries.where((entry) {
      return accounts[entry.key] != null && accounts[entry.key]!.isNotEmpty;
    }).toList();

    if (platformEntries.isEmpty) {
      return Text(
        localizations.get('noData'),
        style: TextStyle(
          fontSize: 14,
          color: colors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: platformEntries.map((entry) {
        final platformKey = entry.key;
        final platformConfig = entry.value;
        final platformColor = platformConfig['color'] as Color;
        final platformIcon = platformConfig['icon'] as IconData;
        final platformDisplayName = platformConfig['displayName'] as String;
        final username = accounts[platformKey]!;
        final cleanUsername = _ProfileHelpers.cleanSocialUsername(username);

        return GestureDetector(
          onTap: () => _showLaunchConfirmation(context, platformKey,
              platformDisplayName, cleanUsername, localizations),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: platformColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: platformColor.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Center(
              child: FaIcon(
                platformIcon,
                size: 18,
                color: platformColor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showLaunchConfirmation(
      BuildContext context,
      String platform,
      String platformDisplayName,
      String username,
      _ProfileLocalizations localizations) async {
    final displayUsername = username.startsWith('@') ? username : '@$username';
    final actionText = platform == 'whatsapp'
        ? (localizations.isSwahili
            ? 'Piga simu $username kwenye WhatsApp'
            : 'Message $username on WhatsApp')
        : (localizations.isSwahili
            ? 'Tembelea $displayUsername kwenye $platformDisplayName'
            : 'Visit $displayUsername on $platformDisplayName');

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kCardRadius),
        ),
        title: Text(
          localizations.get('leaveApp'),
          style: TextStyle(color: colors.textPrimary),
        ),
        content: Text(
          actionText,
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              localizations.get('no'),
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.whatsappGreenLight,
            ),
            child: Text(
              localizations.get('yes'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      onTap(platform, username);
    }
  }
}

// Leadership Card
class _LeadershipCard extends StatelessWidget {
  final Map<String, dynamic> leadership;
  final _AppColors colors;

  const _LeadershipCard({
    required this.leadership,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final title = leadership['leadership_title'] ??
        leadership['leadership_role_name'] ??
        '';
    final level = leadership['leadership_level'] ?? '';
    final entityName = _getEntityName(leadership);
    final isActive = (leadership['status'] ?? '').toLowerCase() == 'active';
    final startDate = leadership['start_date'];
    final endDate = leadership['end_date'];

    String period = '';
    if (startDate != null) {
      final start = _ProfileHelpers.formatDate(startDate);
      final end =
          endDate != null ? _ProfileHelpers.formatDate(endDate) : 'Present';
      period = '$start - $end';
    }

    final organizationScope = _getOrganizationScope(leadership);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? colors.success.withOpacity(0.1)
                      : colors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? colors.success.withOpacity(0.3)
                        : colors.warning.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  isActive ? 'Active' : 'Past',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? colors.success : colors.warning,
                  ),
                ),
              ),
            ],
          ),
          if (organizationScope.isNotEmpty && entityName.isNotEmpty) ...[
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.business_outlined,
                    size: 13, color: colors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '$organizationScope: $entityName',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          if (period.isNotEmpty) ...[
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 12, color: colors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  period,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _getEntityName(Map<String, dynamic> leadership) {
    return leadership['cell_name'] ??
        leadership['group_name'] ??
        leadership['department_name'] ??
        leadership['church_name'] ??
        leadership['state_name'] ??
        leadership['nation_name'] ??
        '';
  }

  String _getOrganizationScope(Map<String, dynamic> leadership) {
    if (leadership['cell_name'] != null) return 'Cell';
    if (leadership['group_name'] != null) return 'Group';
    if (leadership['department_name'] != null) return 'Department';
    if (leadership['church_name'] != null) return 'Church';
    if (leadership['state_name'] != null) return 'Province';
    if (leadership['nation_name'] != null) return 'National';
    return '';
  }
}

// Employment Card â shows one row of user_employments (occupation + status + employer)
class _EmploymentCard extends StatelessWidget {
  final String occupationName;
  final String statusName;
  final String employer;
  final _AppColors colors;
  final _ProfileLocalizations localizations;

  const _EmploymentCard({
    required this.occupationName,
    required this.statusName,
    required this.employer,
    required this.colors,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(
            label: localizations.get('occupation'),
            value: occupationName.isNotEmpty ? occupationName : 'â',
            colors: colors,
          ),
          if (employer.isNotEmpty) ...[
            const SizedBox(height: 5),
            _InfoRow(
              label: localizations.get('employer'),
              value: employer,
              colors: colors,
            ),
          ],
          if (statusName.isNotEmpty) ...[
            const SizedBox(height: 5),
            _InfoRow(
              label: localizations.get('employmentStatus'),
              value: statusName,
              colors: colors,
            ),
          ],
        ],
      ),
    );
  }
}

// Generic label: value row used in both education and employment display
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final _AppColors colors;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: colors.textPrimary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

// Bio Container Widget
class _BioContainer extends StatelessWidget {
  final String? bio;
  final _AppColors colors;
  final bool isEditable;
  final VoidCallback? onEdit;

  const _BioContainer({
    required this.bio,
    required this.colors,
    this.isEditable = false,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final _ProfileLocalizations localizations = _ProfileLocalizations(context);
    final hasBio = bio != null && bio!.isNotEmpty;
    final displayBio = bio ?? '';

    if (!hasBio && !isEditable) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryBackground,
        borderRadius: BorderRadius.circular(_kCardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: hasBio
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ReadMoreText(
                        displayBio,
                        trimMode: TrimMode.Line,
                        trimLines: 2,
                        trimCollapsedText: 'More',
                        trimExpandedText: '  Close',
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.textPrimary,
                          height: 1.5,
                        ),
                        moreStyle: TextStyle(
                          fontSize: 14,
                          color: colors.whatsappGreenLight,
                          fontWeight: FontWeight.w600,
                        ),
                        lessStyle: TextStyle(
                          fontSize: 14,
                          color: colors.whatsappGreenLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isEditable && onEdit != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 2),
                        child: GestureDetector(
                          onTap: onEdit,
                          child: Icon(
                            Icons.edit,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            )
          : GestureDetector(
              onTap: onEdit,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 16, color: colors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Add a bio to tell others about yourself',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// Avatar Widget
class _AvatarWidget extends StatelessWidget {
  final String? imageUrl;
  final String fullName;
  final bool isEditable;
  final VoidCallback? onTap;
  final _AppColors colors;
  final double radius;

  const _AvatarWidget({
    required this.imageUrl,
    required this.fullName,
    required this.isEditable,
    required this.colors,
    this.onTap,
    this.radius = _kAvatarRadius,
  });

  @override
  Widget build(BuildContext context) {
    final initials = _ProfileHelpers.getInitials(fullName);
    final backgroundColor = _ProfileHelpers.getColorFromName(fullName);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: colors.secondaryBackground,
                width: 3.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: radius * 0.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      },
                    ),
                  )
                : Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: radius * 0.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
          ),
          if (isEditable)
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: radius * 0.52,
                height: radius * 0.52,
                decoration: BoxDecoration(
                  color: colors.whatsappGreenLight,
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: colors.secondaryBackground, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: colors.whatsappGreenLight.withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: radius * 0.26,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Small dot indicator â used for the church sub-tab bar (TikTok style)
class _DotTabIndicator extends Decoration {
  final Color color;
  const _DotTabIndicator({required this.color});

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _DotPainter(color: color);
  }
}

class _DotPainter extends BoxPainter {
  final Color color;
  _DotPainter({required this.color});

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    final center = Offset(
      offset.dx + configuration.size!.width / 2,
      offset.dy + configuration.size!.height - 4,
    );
    canvas.drawCircle(center, 3.5, paint);
  }
}

// Sticky tab bar delegate
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;
  final _AppColors colors;

  _StickyTabBarDelegate({
    required this.tabController,
    required this.colors,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      decoration: BoxDecoration(
        color: colors.primaryBackground,
        border: Border(
          bottom: BorderSide(color: colors.borderColor, width: 1),
        ),
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: TabBar(
        controller: tabController,
        labelColor: colors.whatsappGreenLight,
        unselectedLabelColor: colors.textSecondary,
        indicatorColor: colors.whatsappGreenLight,
        indicatorWeight: 2.5,
        indicatorPadding: const EdgeInsets.symmetric(horizontal: 8),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tabs: const [
          Tab(text: 'Info'),
          Tab(text: 'Church'),
          Tab(text: 'Education & Work'),
          Tab(text: 'Abilities'),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 56;

  @override
  double get minExtent => 56;

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return tabController != oldDelegate.tabController ||
        colors != oldDelegate.colors;
  }
}

// Church Tab Content
class _ChurchTabContent extends StatefulWidget {
  final List<dynamic> leadershipData;
  final List<dynamic> churchAssignments;
  final _AppColors colors;
  final _ProfileLocalizations localizations;
  final ScrollController? leadershipScrollController;
  final bool unlocked;

  const _ChurchTabContent({
    required this.leadershipData,
    required this.churchAssignments,
    required this.colors,
    required this.localizations,
    this.leadershipScrollController,
    this.unlocked = true,
  });

  @override
  State<_ChurchTabContent> createState() => _ChurchTabContentState();
}

class _ChurchTabContentState extends State<_ChurchTabContent>
    with SingleTickerProviderStateMixin {
  late TabController _churchTabController;

  @override
  void initState() {
    super.initState();
    _churchTabController = TabController(length: 2, vsync: this);
    _churchTabController.addListener(_resetOnSwitch);
  }

  void _resetOnSwitch() {
    if (!_churchTabController.indexIsChanging) return;
    // Reset leadership scroll to top when switching back to it
    if (_churchTabController.index == 0 &&
        widget.leadershipScrollController != null &&
        widget.leadershipScrollController!.hasClients &&
        widget.leadershipScrollController!.offset > 0) {
      widget.leadershipScrollController!.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _churchTabController.removeListener(_resetOnSwitch);
    _churchTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Church tab is NOT an outer scroll â it holds its own tab bar + TabBarView
    return Column(
      children: [
        // Church sub-tab bar â dot indicator distinguishes it from main tab bar line
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: widget.colors.secondaryBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: widget.colors.borderColor, width: 1),
          ),
          child: TabBar(
            controller: _churchTabController,
            labelColor: widget.colors.whatsappGreenLight,
            unselectedLabelColor: widget.colors.textSecondary,
            // Small dot indicator below tab label â distinct from main tab bar line
            indicator:
                _DotTabIndicator(color: widget.colors.whatsappGreenLight),
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: Colors.transparent,
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              Tab(text: widget.localizations.get('leadership')),
              Tab(text: widget.localizations.get('involvement')),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _churchTabController,
            children: [
              // Leadership Tab â scrollable with its own controller
              SingleChildScrollView(
                controller: widget.leadershipScrollController,
                physics: widget.unlocked
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                child: _buildLeadershipSubTab(),
              ),
              // Involvement Tab â scrollable
              SingleChildScrollView(
                physics: widget.unlocked
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                child: _buildInvolvementSubTab(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeadershipSubTab() {
    final Map<String, List<dynamic>> groupedLeadership = {};

    for (final leader in widget.leadershipData) {
      final scope = _getOrganizationScope(leader);
      if (!groupedLeadership.containsKey(scope)) {
        groupedLeadership[scope] = [];
      }
      groupedLeadership[scope]!.add(leader);
    }

    final scopes = groupedLeadership.keys.toList()
      ..sort((a, b) => _getScopeRank(a).compareTo(_getScopeRank(b)));

    if (widget.leadershipData.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'No leadership roles',
          style: TextStyle(
            fontSize: 14,
            color: widget.colors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        ...scopes.expand((scope) {
          return [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scope.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: widget.colors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...groupedLeadership[scope]!.map((leader) {
                    return _LeadershipCard(
                      leadership: leader as Map<String, dynamic>,
                      colors: widget.colors,
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ];
        }).toList(),
      ],
    );
  }

  Widget _buildInvolvementSubTab() {
    if (widget.churchAssignments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'No church involvement',
          style: TextStyle(
            fontSize: 14,
            color: widget.colors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    final Map<String, List<Map<String, dynamic>>> groupedAssignments = {};
    for (final assignment in widget.churchAssignments) {
      final type = assignment['type'] as String;
      if (!groupedAssignments.containsKey(type)) {
        groupedAssignments[type] = [];
      }
      groupedAssignments[type]!.add(assignment);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        ...groupedAssignments.entries.expand((entry) {
          final type = entry.key;
          final assignments = entry.value;

          return [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: widget.colors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: assignments.map((assignment) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 6),
                        decoration: BoxDecoration(
                          color:
                              widget.colors.whatsappGreenLight.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(_kChipRadius),
                          border: Border.all(
                            color: widget.colors.whatsappGreenLight
                                .withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          assignment['name'] as String,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: widget.colors.whatsappGreenLight,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ];
        }).toList(),
      ],
    );
  }

  String _getOrganizationScope(Map<String, dynamic> leader) {
    final level = leader['leadership_level']?.toString().toLowerCase() ?? '';
    if (level.contains('national')) return 'NATIONAL';
    if (level.contains('state') || level.contains('province'))
      return 'PROVINCE';
    return 'CHURCH';
  }

  int _getScopeRank(String scope) {
    switch (scope) {
      case 'NATIONAL':
        return 3;
      case 'PROVINCE':
        return 2;
      case 'CHURCH':
        return 1;
      default:
        return 0;
    }
  }
}

/// Main Profile Widget
class UserProfile extends StatefulWidget {
  const UserProfile({
    super.key,
    this.width,
    this.height,
    required this.userId,
    this.primaryColor,
    this.secondaryColor,
    this.primaryBackground,
    this.secondaryBackground,
    required this.supabaseUrl,
    required this.supabasePublicKey,
    required this.bucketName,
    this.filePath,
    this.onClickChat,
    this.skills,
    this.maritalStatus,
    this.gender,
    this.hobbies,
    this.talents,
    this.educationLevel,
    this.occupation,
    this.employmentStatus,
    required this.ageGroups,
    required this.churchId,
    required this.currentUserId,
    this.seniorPastorBadge,
    this.verifiedBadge,
    required this.marriedID,
    required this.gifts,
  });

  final double? width;
  final double? height;
  final String userId;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? primaryBackground;
  final Color? secondaryBackground;
  final String supabaseUrl;
  final String supabasePublicKey;
  final String bucketName;
  final String? filePath;
  final Future Function(String userId)? onClickChat;
  final List<SkillsStruct>? skills;
  final List<MaritalStatusStruct>? maritalStatus;
  final List<GenderStruct>? gender;
  final List<HobbiesStruct>? hobbies;
  final List<TalentsStruct>? talents;
  final List<FormalEducationLevelStruct>? educationLevel;
  final List<OccupationsStruct>? occupation;
  final List<EmploymentStatusStruct>? employmentStatus;
  final List<AgeGroupsStruct>? ageGroups;
  final List<GiftsStruct>? gifts;
  final int churchId;
  final String currentUserId;
  final Widget? seniorPastorBadge;
  final Widget? verifiedBadge;
  final int marriedID;

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late _AppColors _colors;
  late _ProfileLocalizations _localizations;
  late TabController _tabController;
  // Per-tab scroll controllers so each tab starts at top
  final List<ScrollController> _tabScrollControllers =
      List.generate(4, (_) => ScrollController());
  // Tracks whether inner tabs are scrollable (true once tab bar is pinned at top)
  final ValueNotifier<bool> _tabsUnlocked = ValueNotifier(false);

  Map<String, dynamic> _userData = {};
  List<dynamic> _leadershipData = [];
  List<dynamic> _churchAssignments = [];
  bool _isChurchVerified = false;
  List<String> _allSkills = [];
  List<String> _allGifts = [];
  List<String> _allTalents = [];
  List<String> _allHobbies = [];
  // Employment - one-to-many: each row has occupation_id, employment_status_id, employer
  List<Map<String, dynamic>> _allEmployments =
      []; // rows from user_employments joined
  List<Map<String, dynamic>> _customEmployments = [];
  Map<String, dynamic> _educationData = {};
  Map<String, String> _socialAccounts = {};
  bool _isLoading = true;
  bool _isEditing = false;
  String? _errorMessage;
  final Map<String, TextEditingController> _controllers = {};
  final ScrollController _scrollController = ScrollController();
  RealtimeChannel? _realtimeChannel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _initializeControllers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
      _subscribeRealtime();
    });
  }

  void _onTabChanged() {
    // When switching tabs, scroll the newly-active tab back to top
    if (!_tabController.indexIsChanging) return;
    final nextIndex = _tabController.index;
    final sc = _tabScrollControllers[nextIndex];
    if (sc.hasClients && sc.offset > 0) {
      sc.jumpTo(0);
    }
  }

  @override
  bool get wantKeepAlive => false;

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _scrollController.dispose();
    for (final sc in _tabScrollControllers) {
      sc.dispose();
    }
    _tabsUnlocked.dispose();
    _controllers.values.forEach((controller) => controller.dispose());
    _realtimeChannel?.unsubscribe();
    super.dispose();
  }

  bool get _isCurrentUser => widget.userId == widget.currentUserId;
  bool get _isSeniorPastor => _userData['is_senior_pastor'] == true;
  bool get _isMarried => _userData['marital_status_id'] == widget.marriedID;
  bool get _phoneAuth => _userData['phone_auth'] == true;
  bool get _emailAuth => _userData['email_auth'] == true;
  bool get _isUserVerified => _userData['is_verified'] == true;
  String? get _profileImageUrl {
    final profileImage = _userData['profile_image'];
    if (profileImage != null &&
        profileImage is String &&
        profileImage.isNotEmpty) {
      try {
        final data = jsonDecode(profileImage);
        return data['image_url'];
      } catch (_) {
        return profileImage;
      }
    }
    return null;
  }

  void _initializeControllers() {
    final fields = [
      'first_name',
      'middle_name',
      'last_name',
      'email',
      'phone_number',
      'address',
      'profile_bio',
      'date_of_birth',
      'marriage_anniversary',
      'facebook',
      'instagram',
      'x_twitter',
      'linkedin',
      'whatsapp',
      'youtube',
      'tiktok',
      'institution',
      'field_of_study',
      'completed_year',
    ];

    for (final field in fields) {
      _controllers[field] = TextEditingController();
    }
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isChurchVerified = false;
    });

    try {
      // Load user basic data
      final userResponse = await Supabase.instance.client
          .from('user_full_view')
          .select()
          .eq('id', widget.userId)
          .single();
      _userData = userResponse as Map<String, dynamic>;
      _updateControllersFromData();

      // Load church verification
      final currentChurchId = _userData['current_church_id'];
      if (currentChurchId != null) {
        try {
          final churchResponse = await Supabase.instance.client
              .from('church_view')
              .select('is_verified')
              .eq('id', currentChurchId)
              .maybeSingle();
          if (churchResponse != null && churchResponse['is_verified'] == true) {
            _isChurchVerified = true;
          }
        } catch (e) {
          print('Error loading church verification: $e');
        }
      }

      // Load social accounts
      _socialAccounts = {
        'facebook': _userData['facebook']?.toString() ?? '',
        'instagram': _userData['instagram']?.toString() ?? '',
        'x_twitter': _userData['x_twitter']?.toString() ?? '',
        'linkedin': _userData['linkedin']?.toString() ?? '',
        'whatsapp': _userData['whatsapp']?.toString() ?? '',
        'youtube': _userData['youtube']?.toString() ?? '',
        'tiktok': _userData['tiktok']?.toString() ?? '',
      };

      // Load leadership data
      final leadershipResponse = await Supabase.instance.client
          .from('leadership_full_view')
          .select()
          .eq('user_id', widget.userId)
          .order('rank', ascending: false);
      _leadershipData = leadershipResponse as List<dynamic>;

      // Load combined skills
      final skillsResponse = await Supabase.instance.client
          .from('user_skills')
          .select('skills(name)')
          .eq('user_id', widget.userId);
      final customSkillsResponse = await Supabase.instance.client
          .from('user_custom_skills')
          .select('name')
          .eq('user_id', widget.userId);
      _allSkills = [
        ...(skillsResponse as List<dynamic>)
            .where((s) => s['skills'] != null)
            .map((s) => s['skills']['name'] as String),
        ...(customSkillsResponse as List<dynamic>)
            .where((cs) => cs['name'] != null)
            .map((cs) => cs['name'] as String),
      ];

      // Load combined gifts
      final giftsResponse = await Supabase.instance.client
          .from('user_gifts')
          .select('gifts(name)')
          .eq('user_id', widget.userId);
      final customGiftsResponse = await Supabase.instance.client
          .from('user_custom_gifts')
          .select('name')
          .eq('user_id', widget.userId);
      _allGifts = [
        ...(giftsResponse as List<dynamic>)
            .where((g) => g['gifts'] != null)
            .map((g) => g['gifts']['name'] as String),
        ...(customGiftsResponse as List<dynamic>)
            .where((cg) => cg['name'] != null)
            .map((cg) => cg['name'] as String),
      ];

      // Load combined talents
      final talentsResponse = await Supabase.instance.client
          .from('user_talents')
          .select('talents(name)')
          .eq('user_id', widget.userId);
      final customTalentsResponse = await Supabase.instance.client
          .from('user_custom_talents')
          .select('name')
          .eq('user_id', widget.userId);
      _allTalents = [
        ...(talentsResponse as List<dynamic>)
            .where((t) => t['talents'] != null)
            .map((t) => t['talents']['name'] as String),
        ...(customTalentsResponse as List<dynamic>)
            .where((ct) => ct['name'] != null)
            .map((ct) => ct['name'] as String),
      ];

      // Load combined hobbies
      final hobbiesResponse = await Supabase.instance.client
          .from('user_hobbies')
          .select('hobbies(name)')
          .eq('user_id', widget.userId);
      final customHobbiesResponse = await Supabase.instance.client
          .from('user_custom_hobbies')
          .select('name')
          .eq('user_id', widget.userId);
      _allHobbies = [
        ...(hobbiesResponse as List<dynamic>)
            .where((h) => h['hobbies'] != null)
            .map((h) => h['hobbies']['name'] as String),
        ...(customHobbiesResponse as List<dynamic>)
            .where((ch) => ch['name'] != null)
            .map((ch) => ch['name'] as String),
      ];

      // Load education
      final educationResponse = await Supabase.instance.client
          .from('user_education')
          .select()
          .eq('user_id', widget.userId)
          .limit(1);
      if (educationResponse.isNotEmpty) {
        _educationData = educationResponse.first as Map<String, dynamic>;
      }

      // Load employment - one-to-many relationship
      // Each row: occupation_id (PK), employment_status_id, employer, + joined occupations & employment_status
      final employmentResponse = await Supabase.instance.client
          .from('user_employments')
          .select(
              'occupation_id, employment_status_id, employer, occupations(id, occupation_name), employment_status(id, status_name)')
          .eq('user_id', widget.userId);

      _allEmployments = [];
      _customEmployments = [];

      for (final e in employmentResponse as List<dynamic>) {
        _allEmployments.add(e as Map<String, dynamic>);
      }

      // Custom employments (free-text occupations)
      final customEmploymentResponse = await Supabase.instance.client
          .from('user_custom_employments')
          .select()
          .eq('user_id', widget.userId);

      for (final ce in customEmploymentResponse as List<dynamic>) {
        _customEmployments.add(ce as Map<String, dynamic>);
      }

      // Load church assignments
      await _loadChurchAssignments();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _loadChurchAssignments() async {
    try {
      final assignments = <Map<String, dynamic>>[];

      // Load cells
      final cells = await Supabase.instance.client
          .from('cell_members')
          .select('cells(name)')
          .eq('user_id', widget.userId);
      if (cells.isNotEmpty) {
        for (final cell in cells as List<dynamic>) {
          assignments.add({
            'type': 'cell',
            'name': cell['cells']?['name']?.toString() ?? '',
          });
        }
      }

      // Load departments
      final departments = await Supabase.instance.client
          .from('department_members')
          .select('departments(name)')
          .eq('user_id', widget.userId);
      if (departments.isNotEmpty) {
        for (final dept in departments as List<dynamic>) {
          assignments.add({
            'type': 'department',
            'name': dept['departments']?['name']?.toString() ?? '',
          });
        }
      }

      // Load groups
      final groups = await Supabase.instance.client
          .from('group_members')
          .select('groups(name)')
          .eq('user_id', widget.userId);
      if (groups.isNotEmpty) {
        for (final group in groups as List<dynamic>) {
          assignments.add({
            'type': 'group',
            'name': group['groups']?['name']?.toString() ?? '',
          });
        }
      }

      // Load families
      final families = await Supabase.instance.client
          .from('family_members')
          .select('families(name)')
          .eq('user_id', widget.userId);
      if (families.isNotEmpty) {
        for (final family in families as List<dynamic>) {
          assignments.add({
            'type': 'family',
            'name': family['families']?['name']?.toString() ?? '',
          });
        }
      }

      _churchAssignments = assignments;
    } catch (e) {
      print('Error loading church assignments: $e');
    }
  }

  /// Safely converts any dynamic value from Supabase to a String.
  /// Handles typed nulls that would crash on mobile (AOT) with ?? '' alone.
  String _s(dynamic val) => val?.toString() ?? '';

  void _updateControllersFromData() {
    _controllers['first_name']?.text = _s(_userData['first_name']);
    _controllers['middle_name']?.text = _s(_userData['middle_name']);
    _controllers['last_name']?.text = _s(_userData['last_name']);
    _controllers['email']?.text = _s(_userData['email']);
    _controllers['phone_number']?.text = _s(_userData['phone_number']);
    _controllers['address']?.text = _s(_userData['address']);
    _controllers['profile_bio']?.text = _s(_userData['profile_bio']);
    _controllers['date_of_birth']?.text = _s(_userData['date_of_birth']);
    _controllers['marriage_anniversary']?.text =
        _s(_userData['marriage_anniversary']);
    _controllers['facebook']?.text = _s(_userData['facebook']);
    _controllers['instagram']?.text = _s(_userData['instagram']);
    _controllers['x_twitter']?.text = _s(_userData['x_twitter']);
    _controllers['linkedin']?.text = _s(_userData['linkedin']);
    _controllers['whatsapp']?.text = _s(_userData['whatsapp']);
    _controllers['youtube']?.text = _s(_userData['youtube']);
    _controllers['tiktok']?.text = _s(_userData['tiktok']);
    _controllers['institution']?.text = _s(_educationData['institution']);
    _controllers['field_of_study']?.text = _s(_educationData['field_of_study']);
    _controllers['completed_year']?.text = _s(_educationData['completed_year']);
  }

  void _subscribeRealtime() {
    _realtimeChannel = Supabase.instance.client
        .channel('user_profile_${widget.userId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: widget.userId,
          ),
          callback: (payload) {
            if (!mounted) return;
            final newData = payload.newRecord;
            setState(() {
              _userData.addAll(newData);
              _updateControllersFromData();
              _socialAccounts = {
                'facebook': _userData['facebook']?.toString() ?? '',
                'instagram': _userData['instagram']?.toString() ?? '',
                'x_twitter': _userData['x_twitter']?.toString() ?? '',
                'linkedin': _userData['linkedin']?.toString() ?? '',
                'whatsapp': _userData['whatsapp']?.toString() ?? '',
                'youtube': _userData['youtube']?.toString() ?? '',
                'tiktok': _userData['tiktok']?.toString() ?? '',
              };
            });
          },
        )
        .subscribe();
  }

  Future<void> _updateUserData(Map<String, dynamic> data) async {
    setState(() => _isEditing = true);
    try {
      await Supabase.instance.client
          .from('users')
          .update(data)
          .eq('id', widget.userId);
      // Optimistically update local state; realtime will also confirm
      setState(() {
        _userData.addAll(data);
        _updateControllersFromData();
        _socialAccounts = {
          'facebook': _userData['facebook']?.toString() ?? '',
          'instagram': _userData['instagram']?.toString() ?? '',
          'x_twitter': _userData['x_twitter']?.toString() ?? '',
          'linkedin': _userData['linkedin']?.toString() ?? '',
          'whatsapp': _userData['whatsapp']?.toString() ?? '',
          'youtube': _userData['youtube']?.toString() ?? '',
          'tiktok': _userData['tiktok']?.toString() ?? '',
        };
      });
      _showSnackBar(_localizations.get('changesSaved'), _colors.success);
    } catch (e) {
      _showSnackBar('${_localizations.get('errorSaving')}: $e', _colors.error);
    } finally {
      setState(() => _isEditing = false);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // Edit Dialogs
  void _showEditBasicInfoDialog() {
    // Local temp state â only committed when Save is pressed
    int? tempGenderId = _userData['gender_id'];
    int? tempMaritalStatusId = _userData['marital_status_id'];
    int? tempAgeGroupId = _userData['age_group_id'];
    // Controllers already hold current values
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: _colors.secondaryBackground,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit Basic Information',
              style: TextStyle(color: _colors.textPrimary)),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TextFieldContainer(
                    label: 'First Name',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['first_name'],
                  ),
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: 'Middle Name',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['middle_name'],
                  ),
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: 'Last Name',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['last_name'],
                  ),
                  SizedBox(height: _kFieldGap),
                  _SimpleDropdown(
                    label: 'Gender',
                    hintText: _localizations.get('tapToSelect'),
                    items: widget.gender ?? [],
                    selectedId: tempGenderId,
                    displayText: (item) =>
                        _ProfileHelpers.resolveDisplayText(item),
                    onChanged: (value) {
                      setDialogState(() => tempGenderId = value);
                    },
                    colors: _colors,
                    localizations: _localizations,
                  ),
                  SizedBox(height: _kFieldGap),
                  _SimpleDropdown(
                    label: 'Marital Status',
                    hintText: _localizations.get('tapToSelect'),
                    items: widget.maritalStatus ?? [],
                    selectedId: tempMaritalStatusId,
                    displayText: (item) =>
                        _ProfileHelpers.resolveDisplayText(item),
                    onChanged: (value) {
                      setDialogState(() => tempMaritalStatusId = value);
                    },
                    colors: _colors,
                    localizations: _localizations,
                  ),
                  SizedBox(height: _kFieldGap),
                  _SimpleDropdown(
                    label: 'Age Group',
                    hintText: _localizations.get('tapToSelect'),
                    items: widget.ageGroups ?? [],
                    selectedId: tempAgeGroupId,
                    displayText: (item) {
                      if (item is AgeGroupsStruct) {
                        final groupName = item.groupName ?? '';
                        final ageRange = item.ageRange ?? '';
                        if (groupName.isNotEmpty && ageRange.isNotEmpty) {
                          return '$groupName ($ageRange)';
                        }
                        return groupName;
                      }
                      return _ProfileHelpers.resolveDisplayText(item);
                    },
                    onChanged: (value) {
                      setDialogState(() => tempAgeGroupId = value);
                    },
                    colors: _colors,
                    localizations: _localizations,
                  ),
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: 'Date of Birth (YYYY-MM-DD)',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['date_of_birth'],
                    onTap: () async {
                      final existing = _controllers['date_of_birth']!.text;
                      DateTime initial = DateTime.now();
                      try {
                        if (existing.isNotEmpty)
                          initial = DateTime.parse(existing);
                      } catch (_) {}
                      final date = await showDatePicker(
                        context: context,
                        initialDate: initial,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        _controllers['date_of_birth']!.text =
                            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                      }
                    },
                  ),
                  if (tempMaritalStatusId == widget.marriedID) ...[
                    SizedBox(height: _kFieldGap),
                    _TextFieldContainer(
                      label: 'Marriage Anniversary (YYYY-MM-DD)',
                      value: '',
                      colors: _colors,
                      isEditable: true,
                      showPrefixIcon: false,
                      controller: _controllers['marriage_anniversary'],
                      onTap: () async {
                        final existing =
                            _controllers['marriage_anniversary']!.text;
                        DateTime initial = DateTime.now();
                        try {
                          if (existing.isNotEmpty)
                            initial = DateTime.parse(existing);
                        } catch (_) {}
                        final date = await showDatePicker(
                          context: context,
                          initialDate: initial,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          _controllers['marriage_anniversary']!.text =
                              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_localizations.get('cancel'),
                  style: TextStyle(
                      color: _colors.textSecondary,
                      fontWeight: FontWeight.w500)),
            ),
            ElevatedButton(
              onPressed: () {
                final updateData = <String, dynamic>{
                  'first_name': _controllers['first_name']!.text,
                  'middle_name': _controllers['middle_name']!.text,
                  'last_name': _controllers['last_name']!.text,
                  'date_of_birth':
                      _controllers['date_of_birth']!.text.isNotEmpty
                          ? _controllers['date_of_birth']!.text
                          : null,
                  if (tempGenderId != null) 'gender_id': tempGenderId,
                  if (tempMaritalStatusId != null)
                    'marital_status_id': tempMaritalStatusId,
                  if (tempAgeGroupId != null) 'age_group_id': tempAgeGroupId,
                };
                if (tempMaritalStatusId == widget.marriedID) {
                  updateData['marriage_anniversary'] =
                      _controllers['marriage_anniversary']!.text.isNotEmpty
                          ? _controllers['marriage_anniversary']!.text
                          : null;
                }
                _updateUserData(updateData);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _colors.whatsappGreenLight,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(_localizations.get('save'),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Contact Information',
            style: TextStyle(color: _colors.textPrimary)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TextFieldContainer(
                  label: 'Phone Number',
                  value: _phoneAuth ? (_userData['phone_number'] ?? '') : '',
                  colors: _colors,
                  isEditable: !_phoneAuth,
                  isReadOnly: _phoneAuth,
                  controller: !_phoneAuth ? _controllers['phone_number'] : null,
                  prefixIcon:
                      Icon(Icons.phone, size: 20, color: _colors.textSecondary),
                ),
                if (_phoneAuth)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      _localizations.get('cannotEditPhone'),
                      style: TextStyle(
                          fontSize: 11,
                          color: _colors.textSecondary,
                          fontStyle: FontStyle.italic),
                    ),
                  ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'Email',
                  value: '',
                  colors: _colors,
                  isEditable: !_emailAuth,
                  controller: !_emailAuth ? _controllers['email'] : null,
                  prefixIcon:
                      Icon(Icons.email, size: 20, color: _colors.textSecondary),
                  keyboardType: TextInputType.emailAddress,
                ),
                if (_emailAuth)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      _localizations.get('cannotEditEmail'),
                      style: TextStyle(
                          fontSize: 11,
                          color: _colors.textSecondary,
                          fontStyle: FontStyle.italic),
                    ),
                  ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'Address',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['address'],
                  prefixIcon: Icon(Icons.location_on,
                      size: 20, color: _colors.textSecondary),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_localizations.get('cancel'),
                style: TextStyle(
                    color: _colors.textSecondary, fontWeight: FontWeight.w500)),
          ),
          ElevatedButton(
            onPressed: () {
              final updateData = <String, dynamic>{};
              if (!_phoneAuth)
                updateData['phone_number'] = _controllers['phone_number']!.text;
              if (!_emailAuth)
                updateData['email'] = _controllers['email']!.text;
              updateData['address'] = _controllers['address']!.text;
              _updateUserData(updateData);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.whatsappGreenLight,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_localizations.get('save'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showEditSocialDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Social Accounts',
            style: TextStyle(color: _colors.textPrimary)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TextFieldContainer(
                  label: 'Facebook',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['facebook'],
                  prefixIcon: FaIcon(FontAwesomeIcons.facebook,
                      size: 16, color: Color(0xFF1877F2)),
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'Instagram',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['instagram'],
                  prefixIcon: FaIcon(FontAwesomeIcons.instagram,
                      size: 16, color: Color(0xFFE4405F)),
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'X/Twitter',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['x_twitter'],
                  prefixIcon: FaIcon(FontAwesomeIcons.xTwitter,
                      size: 16, color: Colors.black),
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'LinkedIn',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['linkedin'],
                  prefixIcon: FaIcon(FontAwesomeIcons.linkedin,
                      size: 16, color: Color(0xFF0A66C2)),
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'WhatsApp',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['whatsapp'],
                  prefixIcon: FaIcon(FontAwesomeIcons.whatsapp,
                      size: 16, color: Color(0xFF25D366)),
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'YouTube',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['youtube'],
                  prefixIcon: FaIcon(FontAwesomeIcons.youtube,
                      size: 16, color: Color(0xFFFF0000)),
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: 'TikTok',
                  value: '',
                  colors: _colors,
                  isEditable: true,
                  controller: _controllers['tiktok'],
                  prefixIcon: FaIcon(FontAwesomeIcons.tiktok,
                      size: 16, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_localizations.get('cancel'),
                style: TextStyle(
                    color: _colors.textSecondary, fontWeight: FontWeight.w500)),
          ),
          ElevatedButton(
            onPressed: () {
              _updateUserData({
                'facebook': _controllers['facebook']!.text,
                'instagram': _controllers['instagram']!.text,
                'x_twitter': _controllers['x_twitter']!.text,
                'linkedin': _controllers['linkedin']!.text,
                'whatsapp': _controllers['whatsapp']!.text,
                'youtube': _controllers['youtube']!.text,
                'tiktok': _controllers['tiktok']!.text,
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.whatsappGreenLight,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_localizations.get('save'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showEditBioDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Bio', style: TextStyle(color: _colors.textPrimary)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: _colors.borderColor, width: 1),
                    borderRadius: BorderRadius.circular(_kButtonRadius),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _controllers['profile_bio'],
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: 'Tell us about yourself...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_localizations.get('cancel'),
                style: TextStyle(
                    color: _colors.textSecondary, fontWeight: FontWeight.w500)),
          ),
          ElevatedButton(
            onPressed: () {
              _updateUserData(
                  {'profile_bio': _controllers['profile_bio']!.text});
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.whatsappGreenLight,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_localizations.get('save'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditSkillsDialog() async {
    final standardItems = widget.skills ?? [];
    final standardNames = standardItems.map((s) => s.name ?? '').toList();
    final selectedStandardNames =
        _allSkills.where((skill) => standardNames.contains(skill)).toList();
    final selectedCustomNames =
        _allSkills.where((skill) => !standardNames.contains(skill)).toList();

    await _SelectionBottomSheet.show(
      context: context,
      title: 'Edit Skills',
      items: standardItems,
      selectedNames: selectedStandardNames,
      displayText: (item) => _ProfileHelpers.resolveDisplayText(item),
      onSelectionChanged: (selectedStandard) async {
        try {
          final skillIds = <int>[];
          for (final skillName in selectedStandard) {
            final skill = widget.skills?.firstWhere(
              (s) => s.name == skillName,
              orElse: () => SkillsStruct(),
            );
            if (skill?.id != null) skillIds.add(skill!.id!);
          }
          await Supabase.instance.client
              .from('user_skills')
              .delete()
              .eq('user_id', widget.userId);
          await Supabase.instance.client
              .from('user_custom_skills')
              .delete()
              .eq('user_id', widget.userId);
          for (final skillId in skillIds) {
            await Supabase.instance.client.from('user_skills').insert({
              'user_id': widget.userId,
              'skill_id': skillId,
            });
          }
          for (final customSkill in selectedCustomNames) {
            await Supabase.instance.client.from('user_custom_skills').insert({
              'user_id': widget.userId,
              'name': customSkill,
              'created_at': DateTime.now().toIso8601String(),
            });
          }
          _showSnackBar(_localizations.get('changesSaved'), _colors.success);
          _reloadSkills();
        } catch (e) {
          _showSnackBar('Error saving skills: $e', _colors.error);
        }
      },
      colors: _colors,
      localizations: _localizations,
      multiSelect: true,
      searchable: true,
      customItems: selectedCustomNames,
      onCustomItemsChanged: (updatedCustomNames) {
        selectedCustomNames.clear();
        selectedCustomNames.addAll(updatedCustomNames);
      },
      customItemName: 'skill',
    );
  }

  Future<void> _showEditGiftsDialog() async {
    final standardItems = widget.gifts ?? [];
    final standardNames = standardItems.map((g) => g.name ?? '').toList();
    final selectedStandardNames =
        _allGifts.where((gift) => standardNames.contains(gift)).toList();
    final selectedCustomNames =
        _allGifts.where((gift) => !standardNames.contains(gift)).toList();

    await _SelectionBottomSheet.show(
      context: context,
      title: 'Edit Gifts',
      items: standardItems,
      selectedNames: selectedStandardNames,
      displayText: (item) => _ProfileHelpers.resolveDisplayText(item),
      onSelectionChanged: (selectedStandard) async {
        try {
          final giftIds = <int>[];
          for (final giftName in selectedStandard) {
            final gift = widget.gifts?.firstWhere(
              (g) => g.name == giftName,
              orElse: () => GiftsStruct(),
            );
            if (gift?.id != null) giftIds.add(gift!.id!);
          }
          await Supabase.instance.client
              .from('user_gifts')
              .delete()
              .eq('user_id', widget.userId);
          await Supabase.instance.client
              .from('user_custom_gifts')
              .delete()
              .eq('user_id', widget.userId);
          for (final giftId in giftIds) {
            await Supabase.instance.client.from('user_gifts').insert({
              'user_id': widget.userId,
              'gift_id': giftId,
            });
          }
          for (final customGift in selectedCustomNames) {
            await Supabase.instance.client.from('user_custom_gifts').insert({
              'user_id': widget.userId,
              'name': customGift,
              'created_at': DateTime.now().toIso8601String(),
            });
          }
          _showSnackBar(_localizations.get('changesSaved'), _colors.success);
          _reloadGifts();
        } catch (e) {
          _showSnackBar('Error saving gifts: $e', _colors.error);
        }
      },
      colors: _colors,
      localizations: _localizations,
      multiSelect: true,
      searchable: true,
      customItems: selectedCustomNames,
      onCustomItemsChanged: (updatedCustomNames) {
        selectedCustomNames.clear();
        selectedCustomNames.addAll(updatedCustomNames);
      },
      customItemName: 'gift',
    );
  }

  Future<void> _showEditTalentsDialog() async {
    final standardItems = widget.talents ?? [];
    final standardNames = standardItems.map((t) => t.name ?? '').toList();
    final selectedStandardNames =
        _allTalents.where((talent) => standardNames.contains(talent)).toList();
    final selectedCustomNames =
        _allTalents.where((talent) => !standardNames.contains(talent)).toList();

    await _SelectionBottomSheet.show(
      context: context,
      title: 'Edit Talents',
      items: standardItems,
      selectedNames: selectedStandardNames,
      displayText: (item) => _ProfileHelpers.resolveDisplayText(item),
      onSelectionChanged: (selectedStandard) async {
        try {
          final talentIds = <int>[];
          for (final talentName in selectedStandard) {
            final talent = widget.talents?.firstWhere(
              (t) => t.name == talentName,
              orElse: () => TalentsStruct(),
            );
            if (talent?.id != null) talentIds.add(talent!.id!);
          }
          await Supabase.instance.client
              .from('user_talents')
              .delete()
              .eq('user_id', widget.userId);
          await Supabase.instance.client
              .from('user_custom_talents')
              .delete()
              .eq('user_id', widget.userId);
          for (final talentId in talentIds) {
            await Supabase.instance.client.from('user_talents').insert({
              'user_id': widget.userId,
              'talent_id': talentId,
            });
          }
          for (final customTalent in selectedCustomNames) {
            await Supabase.instance.client.from('user_custom_talents').insert({
              'user_id': widget.userId,
              'name': customTalent,
              'created_at': DateTime.now().toIso8601String(),
            });
          }
          _showSnackBar(_localizations.get('changesSaved'), _colors.success);
          _reloadTalents();
        } catch (e) {
          _showSnackBar('Error saving talents: $e', _colors.error);
        }
      },
      colors: _colors,
      localizations: _localizations,
      multiSelect: true,
      searchable: true,
      customItems: selectedCustomNames,
      onCustomItemsChanged: (updatedCustomNames) {
        selectedCustomNames.clear();
        selectedCustomNames.addAll(updatedCustomNames);
      },
      customItemName: 'talent',
    );
  }

  Future<void> _showEditHobbiesDialog() async {
    final standardItems = widget.hobbies ?? [];
    final standardNames = standardItems.map((h) => h.name ?? '').toList();
    final selectedStandardNames =
        _allHobbies.where((hobby) => standardNames.contains(hobby)).toList();
    final selectedCustomNames =
        _allHobbies.where((hobby) => !standardNames.contains(hobby)).toList();

    await _SelectionBottomSheet.show(
      context: context,
      title: 'Edit Hobbies',
      items: standardItems,
      selectedNames: selectedStandardNames,
      displayText: (item) => _ProfileHelpers.resolveDisplayText(item),
      onSelectionChanged: (selectedStandard) async {
        try {
          final hobbyIds = <int>[];
          for (final hobbyName in selectedStandard) {
            final hobby = widget.hobbies?.firstWhere(
              (h) => h.name == hobbyName,
              orElse: () => HobbiesStruct(),
            );
            if (hobby?.id != null) hobbyIds.add(hobby!.id!);
          }
          await Supabase.instance.client
              .from('user_hobbies')
              .delete()
              .eq('user_id', widget.userId);
          await Supabase.instance.client
              .from('user_custom_hobbies')
              .delete()
              .eq('user_id', widget.userId);
          for (final hobbyId in hobbyIds) {
            await Supabase.instance.client.from('user_hobbies').insert({
              'user_id': widget.userId,
              'hobby_id': hobbyId,
            });
          }
          for (final customHobby in selectedCustomNames) {
            await Supabase.instance.client.from('user_custom_hobbies').insert({
              'user_id': widget.userId,
              'name': customHobby,
              'created_at': DateTime.now().toIso8601String(),
            });
          }
          _showSnackBar(_localizations.get('changesSaved'), _colors.success);
          _reloadHobbies();
        } catch (e) {
          _showSnackBar('Error saving hobbies: $e', _colors.error);
        }
      },
      colors: _colors,
      localizations: _localizations,
      multiSelect: true,
      searchable: true,
      customItems: selectedCustomNames,
      onCustomItemsChanged: (updatedCustomNames) {
        selectedCustomNames.clear();
        selectedCustomNames.addAll(updatedCustomNames);
      },
      customItemName: 'hobby',
    );
  }

  void _showEditEducationDialog() {
    int? tempEducationLevelId = _educationData['education_level_id'];
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: _colors.secondaryBackground,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit Education',
              style: TextStyle(color: _colors.textPrimary)),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SimpleDropdown(
                    label: 'Education Level',
                    hintText: _localizations.get('tapToSelect'),
                    items: widget.educationLevel ?? [],
                    selectedId: tempEducationLevelId,
                    displayText: (item) =>
                        _ProfileHelpers.resolveDisplayText(item),
                    onChanged: (value) {
                      setDialogState(() => tempEducationLevelId = value);
                    },
                    colors: _colors,
                    localizations: _localizations,
                  ),
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: 'Institution',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['institution'],
                  ),
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: 'Field of Study',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['field_of_study'],
                  ),
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: 'Completion Year',
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: _controllers['completed_year'],
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_localizations.get('cancel'),
                  style: TextStyle(
                      color: _colors.textSecondary,
                      fontWeight: FontWeight.w500)),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final educationLevelId = tempEducationLevelId;
                  final educationData = {
                    'user_id': widget.userId,
                    'education_level_id': educationLevelId,
                    'institution': _controllers['institution']!.text.isNotEmpty
                        ? _controllers['institution']!.text
                        : null,
                    'field_of_study':
                        _controllers['field_of_study']!.text.isNotEmpty
                            ? _controllers['field_of_study']!.text
                            : null,
                    'completed_year':
                        _controllers['completed_year']!.text.isNotEmpty
                            ? int.tryParse(_controllers['completed_year']!.text)
                            : null,
                  };

                  if (_educationData.isNotEmpty || educationLevelId != null) {
                    if (educationLevelId != null) {
                      await Supabase.instance.client
                          .from('user_education')
                          .upsert(educationData)
                          .eq('user_id', widget.userId);
                      setState(() {
                        if (_educationData.isEmpty) {
                          _educationData = {
                            'education_level_id': educationLevelId
                          };
                        } else {
                          _educationData['education_level_id'] =
                              educationLevelId;
                        }
                      });
                    } else {
                      await Supabase.instance.client
                          .from('user_education')
                          .delete()
                          .eq('user_id', widget.userId);
                    }
                  }

                  _showSnackBar(
                      _localizations.get('changesSaved'), _colors.success);
                  _reloadEducation();
                  Navigator.pop(context);
                } catch (e) {
                  _showSnackBar('Error saving education: $e', _colors.error);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _colors.whatsappGreenLight,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(_localizations.get('save'),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  // âââ Employment Edit ââââââââââââââââââââââââââââââââââââââââââââââââââââââ
  // Shows a bottom sheet listing all employment rows.
  // User can Add a new row, Edit or Delete an existing one.
  // Each row = one occupation + status + employer entry in user_employments.

  void _showEditEmploymentDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: _colors.secondaryBackground,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                  decoration: BoxDecoration(
                    border:
                        Border(bottom: BorderSide(color: _colors.borderColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _localizations.get('employment'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _colors.textPrimary,
                          ),
                        ),
                      ),
                      // Add new row button
                      GestureDetector(
                        onTap: () async {
                          Navigator.pop(ctx);
                          await _showAddEditEmploymentRowDialog(null, null);
                          if (mounted) _showEditEmploymentDialog();
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: _colors.whatsappGreenLight.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: _colors.whatsappGreenLight
                                    .withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded,
                                  size: 15, color: _colors.whatsappGreenLight),
                              const SizedBox(width: 4),
                              Text(
                                _localizations.get('addNew'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _colors.whatsappGreenLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: _colors.textSecondary, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),

                // Employment rows list
                Expanded(
                  child: _allEmployments.isEmpty && _customEmployments.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.work_outline,
                                  size: 40, color: _colors.textSecondary),
                              const SizedBox(height: 12),
                              Text(
                                'No employment added yet',
                                style: TextStyle(
                                    color: _colors.textSecondary, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap + Add New to add employment',
                                style: TextStyle(
                                    color: _colors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            ..._allEmployments.asMap().entries.map((entry) {
                              final e = entry.value;
                              final occupationName =
                                  e['occupations']?['occupation_name'] ?? '';
                              final statusName =
                                  e['employment_status']?['status_name'] ?? '';
                              final employer = (e['employer'] as String?) ?? '';
                              final occupationId = e['occupation_id'] as int?;
                              final statusId =
                                  e['employment_status_id'] as int?;

                              return _buildEmploymentEditRow(
                                occupationName: occupationName,
                                statusName: statusName,
                                employer: employer,
                                isCustom: false,
                                onEdit: () async {
                                  Navigator.pop(ctx);
                                  await _showAddEditEmploymentRowDialog(
                                    {
                                      'occupation_id': occupationId,
                                      'employment_status_id': statusId,
                                      'employer': employer
                                    },
                                    null,
                                  );
                                  if (mounted) _showEditEmploymentDialog();
                                },
                                onDelete: () async {
                                  if (occupationId != null) {
                                    try {
                                      await Supabase.instance.client
                                          .from('user_employments')
                                          .delete()
                                          .eq('occupation_id', occupationId);
                                      await _reloadEmployments();
                                      setSheetState(() {});
                                      _showSnackBar(
                                          _localizations.get('changesSaved'),
                                          _colors.success);
                                    } catch (err) {
                                      _showSnackBar(
                                          'Error: $err', _colors.error);
                                    }
                                  }
                                },
                              );
                            }),
                            ..._customEmployments.asMap().entries.map((entry) {
                              final ce = entry.value;
                              final occupationName = ce['name'] ?? '';
                              final employer =
                                  (ce['employer'] as String?) ?? '';
                              final id = ce['id'];

                              return _buildEmploymentEditRow(
                                occupationName: occupationName,
                                statusName: _getEmploymentStatusName(
                                    ce['employment_status_id']),
                                employer: employer,
                                isCustom: true,
                                onEdit: () async {
                                  Navigator.pop(ctx);
                                  await _showAddEditEmploymentRowDialog(
                                    null,
                                    {
                                      'id': id,
                                      'name': occupationName,
                                      'employer': employer,
                                      'employment_status_id':
                                          ce['employment_status_id']
                                    },
                                  );
                                  if (mounted) _showEditEmploymentDialog();
                                },
                                onDelete: () async {
                                  if (id != null) {
                                    try {
                                      await Supabase.instance.client
                                          .from('user_custom_employments')
                                          .delete()
                                          .eq('id', id);
                                      await _reloadEmployments();
                                      setSheetState(() {});
                                      _showSnackBar(
                                          _localizations.get('changesSaved'),
                                          _colors.success);
                                    } catch (err) {
                                      _showSnackBar(
                                          'Error: $err', _colors.error);
                                    }
                                  }
                                },
                              );
                            }),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmploymentEditRow({
    required String occupationName,
    required String statusName,
    required String employer,
    required bool isCustom,
    required VoidCallback onEdit,
    required Future<void> Function() onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _colors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _colors.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                    label: _localizations.get('occupation'),
                    value: occupationName.isNotEmpty ? occupationName : 'â',
                    colors: _colors),
                if (employer.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  _InfoRow(
                      label: _localizations.get('employer'),
                      value: employer,
                      colors: _colors),
                ],
                if (statusName.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  _InfoRow(
                      label: _localizations.get('employmentStatus'),
                      value: statusName,
                      colors: _colors),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _colors.whatsappGreenLight.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.edit_outlined,
                      size: 14, color: _colors.whatsappGreenLight),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: _colors.secondaryBackground,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      title: Text('Remove Employment',
                          style: TextStyle(
                              color: _colors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                      content: Text(
                        'Remove "${occupationName.isNotEmpty ? occupationName : 'this entry'}" from your employment?',
                        style: TextStyle(
                            color: _colors.textSecondary, fontSize: 13),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(_localizations.get('cancel'),
                              style: TextStyle(color: _colors.textSecondary)),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _colors.error,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(_localizations.get('delete'),
                              style: const TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) await onDelete();
                },
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _colors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.delete_outline_rounded,
                      size: 14, color: _colors.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Add or edit a single employment row.
  // If [existingRow] is non-null â editing a standard (user_employments) row.
  // If [existingCustom] is non-null â editing a custom (user_custom_employments) row.
  // Both null â adding new.
  Future<void> _showAddEditEmploymentRowDialog(
    Map<String, dynamic>? existingRow,
    Map<String, dynamic>? existingCustom,
  ) async {
    final isEditing = existingRow != null || existingCustom != null;
    final isCustom = existingCustom != null;

    // Local controllers
    final occupationNameController = TextEditingController(
      text: isCustom ? (existingCustom!['name'] ?? '') : '',
    );
    final employerController = TextEditingController(
      text: isCustom
          ? (existingCustom!['employer'] ?? '')
          : (existingRow?['employer'] ?? ''),
    );

    int? selectedOccupationId =
        isCustom ? null : (existingRow?['occupation_id'] as int?);
    int? selectedStatusId = isCustom
        ? (existingCustom!['employment_status_id'] as int?)
        : (existingRow?['employment_status_id'] as int?);

    // Lock toggle to the correct mode when editing; free when adding new
    bool useCustomOccupation = isCustom;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: _colors.secondaryBackground,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEditing ? 'Edit Employment' : 'Add Employment',
            style: TextStyle(color: _colors.textPrimary),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Toggle: Select from list vs Custom text
                  // When editing an existing row, the toggle is locked to the correct mode
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: _colors.primaryBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _colors.borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: isEditing
                                ? null
                                : () => setDialogState(
                                    () => useCustomOccupation = false),
                            child: Opacity(
                              opacity: (isEditing && useCustomOccupation)
                                  ? 0.35
                                  : 1.0,
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: !useCustomOccupation
                                      ? _colors.whatsappGreenLight
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  'Select',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: !useCustomOccupation
                                        ? Colors.white
                                        : _colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: isEditing
                                ? null
                                : () => setDialogState(
                                    () => useCustomOccupation = true),
                            child: Opacity(
                              opacity: (isEditing && !useCustomOccupation)
                                  ? 0.35
                                  : 1.0,
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: useCustomOccupation
                                      ? _colors.whatsappGreenLight
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  'Custom',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: useCustomOccupation
                                        ? Colors.white
                                        : _colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Occupation â dropdown (select) or free text (custom)
                  if (!useCustomOccupation)
                    _SimpleDropdown(
                      label: _localizations.get('occupation'),
                      hintText: _localizations.get('tapToSelect'),
                      items: widget.occupation ?? [],
                      selectedId: selectedOccupationId,
                      displayText: (item) =>
                          _ProfileHelpers.resolveDisplayText(item),
                      onChanged: (value) =>
                          setDialogState(() => selectedOccupationId = value),
                      colors: _colors,
                      localizations: _localizations,
                    )
                  else
                    _TextFieldContainer(
                      label: _localizations.get('occupation'),
                      value: '',
                      colors: _colors,
                      isEditable: true,
                      showPrefixIcon: false,
                      controller: occupationNameController,
                    ),

                  SizedBox(height: _kFieldGap),

                  // Employer â always shown
                  _TextFieldContainer(
                    label: _localizations.get('employer'),
                    value: '',
                    colors: _colors,
                    isEditable: true,
                    showPrefixIcon: false,
                    controller: employerController,
                  ),

                  SizedBox(height: _kFieldGap),

                  // Employment Status â always shown for both select and custom
                  _SimpleDropdown(
                    label: _localizations.get('employmentStatus'),
                    hintText: _localizations.get('tapToSelect'),
                    items: widget.employmentStatus ?? [],
                    selectedId: selectedStatusId,
                    displayText: (item) =>
                        _ProfileHelpers.resolveDisplayText(item),
                    onChanged: (value) =>
                        setDialogState(() => selectedStatusId = value),
                    colors: _colors,
                    localizations: _localizations,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_localizations.get('cancel'),
                  style: TextStyle(
                      color: _colors.textSecondary,
                      fontWeight: FontWeight.w500)),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  if (!useCustomOccupation) {
                    if (selectedOccupationId == null) {
                      _showSnackBar(
                          'Please select an occupation', _colors.warning);
                      return;
                    }
                    final rowData = {
                      'user_id': widget.userId,
                      'occupation_id': selectedOccupationId,
                      'employment_status_id': selectedStatusId,
                      'employer': employerController.text.trim().isEmpty
                          ? null
                          : employerController.text.trim(),
                    };
                    await Supabase.instance.client
                        .from('user_employments')
                        .upsert(rowData);
                  } else {
                    final customName = occupationNameController.text.trim();
                    if (customName.isEmpty) {
                      _showSnackBar(
                          'Please enter an occupation name', _colors.warning);
                      return;
                    }
                    if (isCustom && existingCustom!['id'] != null) {
                      await Supabase.instance.client
                          .from('user_custom_employments')
                          .update({
                        'name': customName,
                        'employer': employerController.text.trim().isEmpty
                            ? null
                            : employerController.text.trim(),
                        'employment_status_id': selectedStatusId,
                      }).eq('id', existingCustom['id']);
                    } else {
                      await Supabase.instance.client
                          .from('user_custom_employments')
                          .insert({
                        'user_id': widget.userId,
                        'name': customName,
                        'employer': employerController.text.trim().isEmpty
                            ? null
                            : employerController.text.trim(),
                        'employment_status_id': selectedStatusId,
                        'created_at': DateTime.now().toIso8601String(),
                      });
                    }
                  }
                  _showSnackBar(
                      _localizations.get('changesSaved'), _colors.success);
                  await _reloadEmployments();
                  Navigator.pop(context);
                } catch (e) {
                  _showSnackBar('Error saving: $e', _colors.error);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _colors.whatsappGreenLight,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_localizations.get('save'),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
    occupationNameController.dispose();
    employerController.dispose();
  }

  Future<void> _reloadSkills() async {
    try {
      final skillsResponse = await Supabase.instance.client
          .from('user_skills')
          .select('skills(name)')
          .eq('user_id', widget.userId);
      final customSkillsResponse = await Supabase.instance.client
          .from('user_custom_skills')
          .select('name')
          .eq('user_id', widget.userId);
      setState(() {
        _allSkills = [
          ...(skillsResponse as List<dynamic>)
              .where((s) => s['skills'] != null)
              .map((s) => s['skills']['name'] as String),
          ...(customSkillsResponse as List<dynamic>)
              .where((cs) => cs['name'] != null)
              .map((cs) => cs['name'] as String),
        ];
      });
    } catch (_) {}
  }

  Future<void> _reloadGifts() async {
    try {
      final giftsResponse = await Supabase.instance.client
          .from('user_gifts')
          .select('gifts(name)')
          .eq('user_id', widget.userId);
      final customGiftsResponse = await Supabase.instance.client
          .from('user_custom_gifts')
          .select('name')
          .eq('user_id', widget.userId);
      setState(() {
        _allGifts = [
          ...(giftsResponse as List<dynamic>)
              .where((g) => g['gifts'] != null)
              .map((g) => g['gifts']['name'] as String),
          ...(customGiftsResponse as List<dynamic>)
              .where((cg) => cg['name'] != null)
              .map((cg) => cg['name'] as String),
        ];
      });
    } catch (_) {}
  }

  Future<void> _reloadTalents() async {
    try {
      final talentsResponse = await Supabase.instance.client
          .from('user_talents')
          .select('talents(name)')
          .eq('user_id', widget.userId);
      final customTalentsResponse = await Supabase.instance.client
          .from('user_custom_talents')
          .select('name')
          .eq('user_id', widget.userId);
      setState(() {
        _allTalents = [
          ...(talentsResponse as List<dynamic>)
              .where((t) => t['talents'] != null)
              .map((t) => t['talents']['name'] as String),
          ...(customTalentsResponse as List<dynamic>)
              .where((ct) => ct['name'] != null)
              .map((ct) => ct['name'] as String),
        ];
      });
    } catch (_) {}
  }

  Future<void> _reloadHobbies() async {
    try {
      final hobbiesResponse = await Supabase.instance.client
          .from('user_hobbies')
          .select('hobbies(name)')
          .eq('user_id', widget.userId);
      final customHobbiesResponse = await Supabase.instance.client
          .from('user_custom_hobbies')
          .select('name')
          .eq('user_id', widget.userId);
      setState(() {
        _allHobbies = [
          ...(hobbiesResponse as List<dynamic>)
              .where((h) => h['hobbies'] != null)
              .map((h) => h['hobbies']['name'] as String),
          ...(customHobbiesResponse as List<dynamic>)
              .where((ch) => ch['name'] != null)
              .map((ch) => ch['name'] as String),
        ];
      });
    } catch (_) {}
  }

  Future<void> _reloadEmployments() async {
    try {
      final employmentResponse = await Supabase.instance.client
          .from('user_employments')
          .select(
              'occupation_id, employment_status_id, employer, occupations(id, occupation_name), employment_status(id, status_name)')
          .eq('user_id', widget.userId);
      final customEmploymentResponse = await Supabase.instance.client
          .from('user_custom_employments')
          .select()
          .eq('user_id', widget.userId);
      setState(() {
        _allEmployments = (employmentResponse as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();
        _customEmployments = (customEmploymentResponse as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _reloadEducation() async {
    try {
      final educationResponse = await Supabase.instance.client
          .from('user_education')
          .select()
          .eq('user_id', widget.userId)
          .limit(1);
      setState(() {
        _educationData =
            educationResponse.isNotEmpty ? educationResponse.first : {};
        _updateControllersFromData();
      });
    } catch (_) {}
  }

  Widget _buildAppBarTitle(bool isCollapsed) {
    final displayName = _ProfileHelpers.getDisplayName(_userData);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0.0, 0.3),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offsetAnimation, child: child),
        );
      },
      child: isCollapsed
          ? Row(
              key: const ValueKey('collapsed'),
              children: [
                Flexible(
                  child: Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _colors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_isUserVerified && widget.verifiedBadge != null) ...[
                  const SizedBox(width: 5),
                  SizedBox(width: 17, height: 17, child: widget.verifiedBadge!),
                ],
                if (_isSeniorPastor && widget.seniorPastorBadge != null) ...[
                  const SizedBox(width: 5),
                  SizedBox(
                      width: 17, height: 17, child: widget.seniorPastorBadge!),
                ],
              ],
            )
          : Row(
              key: const ValueKey('expanded'),
              children: [
                Text(
                  _localizations.get('profile'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _colors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildChurchTab([bool unlocked = true]) {
    return _ChurchTabContent(
      leadershipData: _leadershipData,
      churchAssignments: _churchAssignments,
      colors: _colors,
      localizations: _localizations,
      leadershipScrollController: _tabScrollControllers[1],
      unlocked: unlocked,
    );
  }

  Widget _buildInfoTab([bool unlocked = true]) {
    final gender = widget.gender?.firstWhere(
      (g) => g.id == _userData['gender_id'],
      orElse: () => GenderStruct(),
    );
    final maritalStatus = widget.maritalStatus?.firstWhere(
      (m) => m.id == _userData['marital_status_id'],
      orElse: () => MaritalStatusStruct(),
    );
    final ageGroup = widget.ageGroups?.firstWhere(
      (a) => a.id == _userData['age_group_id'],
      orElse: () => AgeGroupsStruct(),
    );

    return SingleChildScrollView(
      controller: _tabScrollControllers[0],
      physics: unlocked
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _EditableSection(
            title: _localizations.get('basicInfo'),
            icon: Icons.person,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditBasicInfoDialog,
            child: Column(
              children: [
                _TextFieldContainer(
                  label: _localizations.get('fullName'),
                  value: _ProfileHelpers.getFullName(_userData),
                  colors: _colors,
                  showPrefixIcon: false,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: _localizations.get('gender'),
                  value: gender?.name ?? '',
                  colors: _colors,
                  showPrefixIcon: false,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: _localizations.get('ageGroup'),
                  value: ageGroup != null
                      ? ((ageGroup.ageRange?.isNotEmpty == true)
                          ? '${ageGroup.groupName ?? ''} (${ageGroup.ageRange})'
                          : ageGroup.groupName ?? '')
                      : '',
                  colors: _colors,
                  showPrefixIcon: false,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: _localizations.get('dateOfBirth'),
                  value: _ProfileHelpers.formatDate(_userData['date_of_birth']),
                  colors: _colors,
                  showPrefixIcon: false,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: _localizations.get('maritalStatus'),
                  value: maritalStatus?.statusName ?? '',
                  colors: _colors,
                  showPrefixIcon: false,
                ),
                if (_isMarried &&
                    _userData['marriage_anniversary'] != null) ...[
                  SizedBox(height: _kFieldGap),
                  _TextFieldContainer(
                    label: _localizations.get('marriageAnniversary'),
                    value: _ProfileHelpers.formatDate(
                        _userData['marriage_anniversary']),
                    colors: _colors,
                    showPrefixIcon: false,
                  ),
                ],
              ],
            ),
          ),
          _EditableSection(
            title: _localizations.get('contact'),
            icon: Icons.contact_phone,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditContactDialog,
            child: Column(
              children: [
                _TextFieldContainer(
                  label: _localizations.get('phone'),
                  value: _userData['phone_number'] ?? '',
                  colors: _colors,
                  prefixIcon:
                      Icon(Icons.phone, size: 20, color: _colors.textSecondary),
                  onTap: (_userData['phone_number']?.isNotEmpty == true &&
                          !_phoneAuth)
                      ? () async {
                          final uri =
                              Uri.parse('tel:${_userData['phone_number']}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          }
                        }
                      : null,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: _localizations.get('email'),
                  value: _userData['email'] ?? '',
                  colors: _colors,
                  prefixIcon:
                      Icon(Icons.email, size: 20, color: _colors.textSecondary),
                  onTap: (_userData['email']?.isNotEmpty == true && !_emailAuth)
                      ? () async {
                          final uri = Uri.parse('mailto:${_userData['email']}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          }
                        }
                      : null,
                ),
                SizedBox(height: _kFieldGap),
                _TextFieldContainer(
                  label: _localizations.get('address'),
                  value: _userData['address'] ?? '',
                  colors: _colors,
                  prefixIcon: Icon(Icons.location_on,
                      size: 20, color: _colors.textSecondary),
                ),
              ],
            ),
          ),
          _EditableSection(
            title: _localizations.get('social'),
            icon: Icons.public,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditSocialDialog,
            child: _SocialAccountsGrid(
              accounts: _socialAccounts,
              colors: _colors,
              onTap: _launchSocialAccount,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationWorkTab([bool unlocked = true]) {
    return SingleChildScrollView(
      controller: _tabScrollControllers[2],
      physics: unlocked
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _EditableSection(
            title: _localizations.get('education'),
            icon: Icons.school,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditEducationDialog,
            child: Column(
              children: [
                if (_educationData.isEmpty)
                  Text(
                    'No education information',
                    style: TextStyle(
                      fontSize: 14,
                      color: _colors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else ...[
                  if (_educationData['education_level_id'] != null) ...[
                    _InfoRow(
                      label: 'Level',
                      value: _getEducationLevelName(
                          _educationData['education_level_id']),
                      colors: _colors,
                    ),
                    const SizedBox(height: 5),
                  ],
                  if (_educationData['institution'] != null) ...[
                    _InfoRow(
                      label: 'Institution',
                      value: _educationData['institution'],
                      colors: _colors,
                    ),
                    const SizedBox(height: 5),
                  ],
                  if (_educationData['field_of_study'] != null) ...[
                    _InfoRow(
                      label: 'Field of study',
                      value: _educationData['field_of_study'],
                      colors: _colors,
                    ),
                    const SizedBox(height: 5),
                  ],
                  if (_educationData['completed_year'] != null)
                    _InfoRow(
                      label: 'Completed',
                      value: _educationData['completed_year'].toString(),
                      colors: _colors,
                    ),
                ],
              ],
            ),
          ),
          _EditableSection(
            title: _localizations.get('employment'),
            icon: Icons.work,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditEmploymentDialog,
            child: _allEmployments.isEmpty && _customEmployments.isEmpty
                ? Text(
                    'No employment information',
                    style: TextStyle(
                      fontSize: 14,
                      color: _colors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                : Column(
                    children: [
                      ..._allEmployments.asMap().entries.map((entry) {
                        final e = entry.value;
                        final occupationName =
                            e['occupations']?['occupation_name'] ?? '';
                        final statusName =
                            e['employment_status']?['status_name'] ?? '';
                        final employer = (e['employer'] as String?) ?? '';
                        return _EmploymentCard(
                          occupationName: occupationName,
                          statusName: statusName,
                          employer: employer,
                          colors: _colors,
                          localizations: _localizations,
                        );
                      }),
                      ..._customEmployments.map((ce) {
                        final occupationName = ce['name'] ?? '';
                        final statusId = ce['employment_status_id'] as int?;
                        final statusName = _getEmploymentStatusName(statusId);
                        final employer = (ce['employer'] as String?) ?? '';
                        return _EmploymentCard(
                          occupationName: occupationName,
                          statusName: statusName,
                          employer: employer,
                          colors: _colors,
                          localizations: _localizations,
                        );
                      }),
                    ],
                  ),
          ),
          _EditableSection(
            title: _localizations.get('skills'),
            icon: Icons.lightbulb,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditSkillsDialog,
            child: _ChipList(
              items: _allSkills,
              colors: _colors,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbilitiesTab([bool unlocked = true]) {
    return SingleChildScrollView(
      controller: _tabScrollControllers[3],
      physics: unlocked
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _EditableSection(
            title: _localizations.get('gifts'),
            icon: Icons.celebration,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditGiftsDialog,
            child: _ChipList(
              items: _allGifts,
              colors: _colors,
              backgroundColor: _colors.success.withOpacity(0.1),
            ),
          ),
          _EditableSection(
            title: _localizations.get('talents'),
            icon: Icons.star,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditTalentsDialog,
            child: _ChipList(
              items: _allTalents,
              colors: _colors,
              backgroundColor: _colors.warning.withOpacity(0.1),
            ),
          ),
          _EditableSection(
            title: _localizations.get('hobbies'),
            icon: Icons.sports_soccer,
            colors: _colors,
            isEditable: _isCurrentUser,
            onEdit: _showEditHobbiesDialog,
            child: _ChipList(
              items: _allHobbies,
              colors: _colors,
              backgroundColor: _colors.info.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: _colors.whatsappGreenLight,
              strokeWidth: 2.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _localizations.get('loading'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _colors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded,
                  size: 36, color: _colors.error),
            ),
            const SizedBox(height: 20),
            Text(
              'Error Loading Profile',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _colors.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unknown error occurred',
              style: TextStyle(
                fontSize: 14,
                color: _colors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadUserData,
              style: ElevatedButton.styleFrom(
                backgroundColor: _colors.whatsappGreenLight,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Try Again',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  String _getEducationLevelName(dynamic id) {
    if (id == null || widget.educationLevel == null) return '';
    final level = widget.educationLevel!.firstWhere(
      (e) => e.id == id,
      orElse: () => FormalEducationLevelStruct(),
    );
    return level.educationLevel ?? '';
  }

  String _getEmploymentStatusName(dynamic id) {
    if (id == null || widget.employmentStatus == null) return '';
    final status = widget.employmentStatus!.firstWhere(
      (e) => e.id == id,
      orElse: () => EmploymentStatusStruct(),
    );
    return status.statusName ?? '';
  }

  Future<void> _launchSocialAccount(String platform, String username) async {
    if (username.isEmpty) return;
    final urls = {
      'facebook': 'https://facebook.com/',
      'instagram': 'https://instagram.com/',
      'twitter': 'https://twitter.com/',
      'x_twitter': 'https://twitter.com/',
      'linkedin': 'https://linkedin.com/in/',
      'whatsapp': 'https://wa.me/',
      'youtube': 'https://youtube.com/',
      'tiktok': 'https://tiktok.com/@',
    };
    String cleanUsername = username;
    if (platform == 'whatsapp') {
      cleanUsername = username.replaceAll(RegExp(r'[^0-9+]'), '');
    } else {
      cleanUsername = username.replaceFirst('@', '');
    }
    String url = '${urls[platform]}$cleanUsername';
    if (username.startsWith('http')) {
      url = username;
    }
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      print('Error launching URL: $e');
    }
  }

  void _showExpandedImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(0),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withOpacity(0.9),
            child: Center(
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 0.5,
                maxScale: 3,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        'Failed to load image',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showImagePickerOptions() {
    if (!_isCurrentUser) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: _colors.secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.camera_alt, color: _colors.textPrimary),
                  title: Text(_localizations.get('takePhoto'),
                      style: TextStyle(color: _colors.textPrimary)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading:
                      Icon(Icons.photo_library, color: _colors.textPrimary),
                  title: Text(_localizations.get('chooseFromGallery'),
                      style: TextStyle(color: _colors.textPrimary)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_userData['profile_image'] != null)
                  ListTile(
                    leading: Icon(Icons.delete, color: _colors.error),
                    title: Text(_localizations.get('removePhoto'),
                        style: TextStyle(color: _colors.error)),
                    onTap: () {
                      Navigator.pop(context);
                      _updateUserData({'profile_image': null});
                    },
                  ),
                ListTile(
                  leading: Icon(Icons.close, color: _colors.textSecondary),
                  title: Text(_localizations.get('cancel'),
                      style: TextStyle(color: _colors.textSecondary)),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (pickedFile != null) {
      try {
        final bytes = await pickedFile.readAsBytes();
        final file = FFUploadedFile(
          bytes: Uint8List.fromList(bytes),
          name: pickedFile.name,
        );
        final result = await uploadFileToSupabaseAndGetBlurHash(
          widget.bucketName,
          widget.filePath ?? 'profile_images',
          file,
          widget.supabaseUrl,
          widget.supabasePublicKey,
        );
        if (result != null) {
          _updateUserData({'profile_image': result});
        }
      } catch (e) {
        print('Error uploading image: $e');
        _showSnackBar('Error uploading image', _colors.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _colors = _AppColors.fromContext(
      context,
      primaryColor: widget.primaryColor ?? const Color(0xFF075E54),
      secondaryColor: widget.secondaryColor,
      primaryBackgroundColor: widget.primaryBackground,
      secondaryBackgroundColor: widget.secondaryBackground,
    );
    _localizations = _ProfileLocalizations(context);

    if (_isLoading) {
      return _buildLoading();
    }
    if (_errorMessage != null) {
      return _buildError();
    }
    return _buildProfileWithCollapsingHeader();
  }

  Widget _buildProfileWithCollapsingHeader() {
    final fullName = _ProfileHelpers.getFullName(_userData);
    final displayName = _ProfileHelpers.getDisplayName(_userData);
    final churchName = _userData['current_church_name'] ?? '';
    final publicId = _userData['public_id'] ?? '';
    final hasBio = _userData['profile_bio']?.toString().isNotEmpty == true;

    return Scaffold(
      backgroundColor: _colors.primaryBackground,
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          // Unlock tab scrolling once the tab bar is pinned at top
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_tabsUnlocked.value != innerBoxIsScrolled) {
              _tabsUnlocked.value = innerBoxIsScrolled;
            }
          });
          return [
            /// AppBar - switches title when tabs stick to top (profile card out of sight)
            SliverAppBar(
              backgroundColor: _colors.primaryBackground,
              foregroundColor: _colors.textPrimary,
              elevation: 0,
              pinned: true,
              snap: false,
              floating: false,
              automaticallyImplyLeading: true,
              expandedHeight: 0,
              title: _buildAppBarTitle(innerBoxIsScrolled),
            ),

            /// Profile Card
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _colors.secondaryBackground,
                  borderRadius: BorderRadius.circular(_kCardRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    /// MAIN PROFILE ROW
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        /// LEFT SIDE (Text Info)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// DISPLAY NAME
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: _colors.textPrimary,
                                        letterSpacing: -0.3,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (_isUserVerified &&
                                      widget.verifiedBadge != null) ...[
                                    const SizedBox(width: 5),
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: widget.verifiedBadge!,
                                    ),
                                  ],
                                  if (_isSeniorPastor &&
                                      widget.seniorPastorBadge != null) ...[
                                    const SizedBox(width: 5),
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: widget.seniorPastorBadge!,
                                    ),
                                  ],
                                ],
                              ),

                              const SizedBox(height: 7),

                              /// CHURCH NAME
                              if (churchName.isNotEmpty)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.church_rounded,
                                      size: 14,
                                      color: _colors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        churchName,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _colors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (_isChurchVerified &&
                                        widget.verifiedBadge != null) ...[
                                      const SizedBox(width: 4),
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: widget.verifiedBadge!,
                                      ),
                                    ],
                                  ],
                                ),

                              const SizedBox(height: 10),

                              /// REGISTRATION ID CHIP
                              if (publicId.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 11, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: _colors.whatsappGreenLight
                                        .withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _colors.whatsappGreenLight
                                          .withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.tag_rounded,
                                          size: 10,
                                          color: _colors.whatsappGreenLight),
                                      const SizedBox(width: 4),
                                      Text(
                                        publicId,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _colors.whatsappGreenLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              /// ACTION BUTTONS ROW
                              if (!_isCurrentUser &&
                                  widget.onClickChat != null) ...[
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    /// CHAT BUTTON
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          widget.onClickChat!(widget.userId);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              _colors.whatsappGreenLight,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 11),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.chat_bubble_rounded,
                                                size: 16),
                                            const SizedBox(width: 6),
                                            Text(
                                              _localizations.get('chat'),
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    /// CALL BUTTON
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () async {
                                          final phone =
                                              _userData['phone_number'] ?? '';
                                          if (phone.isNotEmpty) {
                                            final uri = Uri.parse('tel:$phone');
                                            if (await canLaunchUrl(uri)) {
                                              await launchUrl(uri);
                                            }
                                          }
                                        },
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                              color: _colors.whatsappGreenLight
                                                  .withOpacity(0.5),
                                              width: 1.5),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 11),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.call_rounded,
                                                size: 16,
                                                color:
                                                    _colors.whatsappGreenLight),
                                            const SizedBox(width: 6),
                                            Text(
                                              _localizations.get('call'),
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    _colors.whatsappGreenLight,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(width: 16),

                        /// RIGHT SIDE (AVATAR)
                        GestureDetector(
                          onTap: _profileImageUrl != null
                              ? () => _showExpandedImage(_profileImageUrl!)
                              : null,
                          child: _AvatarWidget(
                            imageUrl: _profileImageUrl,
                            fullName: fullName,
                            isEditable: _isCurrentUser,
                            colors: _colors,
                            radius: 40,
                            onTap:
                                _isCurrentUser ? _showImagePickerOptions : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            /// Bio Sliver (only if bio exists)
            if (hasBio)
              SliverToBoxAdapter(
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _colors.secondaryBackground,
                    borderRadius: BorderRadius.circular(_kCardRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ReadMoreText(
                              _userData['profile_bio']?.toString() ?? '',
                              trimMode: TrimMode.Line,
                              trimLines: 2,
                              trimCollapsedText: 'More',
                              trimExpandedText: '  Close',
                              style: TextStyle(
                                fontSize: 14,
                                color: _colors.textPrimary,
                                height: 1.5,
                              ),
                              moreStyle: TextStyle(
                                fontSize: 14,
                                color: _colors.whatsappGreenLight,
                                fontWeight: FontWeight.w600,
                              ),
                              lessStyle: TextStyle(
                                fontSize: 14,
                                color: _colors.whatsappGreenLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_isCurrentUser)
                            Padding(
                              padding: const EdgeInsets.only(left: 8, top: 2),
                              child: GestureDetector(
                                onTap: _showEditBioDialog,
                                child: Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: _colors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            /// Sticky Tabs
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                tabController: _tabController,
                colors: _colors,
              ),
            ),
          ];
        },
        body: ValueListenableBuilder<bool>(
          valueListenable: _tabsUnlocked,
          builder: (context, unlocked, _) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildInfoTab(unlocked),
                _buildChurchTab(unlocked),
                _buildEducationWorkTab(unlocked),
                _buildAbilitiesTab(unlocked),
              ],
            );
          },
        ),
      ),
    );
  }
}