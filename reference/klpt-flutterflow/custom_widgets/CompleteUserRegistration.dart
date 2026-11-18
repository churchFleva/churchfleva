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

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Design Constants
const double _kSectionGap = 24.0;
const double _kFieldGap = 16.0;
const double _kItemGap = 12.0;
const double _kBorderRadius = 16.0;
const double _kCardBorderRadius = 16.0;
const double _kButtonBorderRadius = 12.0;
const double _kNavButtonHeight = 48.0; // Reduced height

// Color scheme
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
  final Color danger;
  final Color surface;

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
    required this.danger,
    required this.surface,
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

    return _AppColors(
      primary: primaryColor,
      secondary: secondaryColor ?? primaryColor.withOpacity(0.8),
      primaryBackground: primaryBackgroundColor ??
          (isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFC)),
      secondaryBackground: secondaryBackgroundColor ??
          (isDark ? const Color(0xFF1E1E1E) : Colors.white),
      borderColor: borderColor ??
          (isDark ? const Color(0xFF2D3748) : const Color(0xFFE2E8F0)),
      textPrimary: isDark ? Colors.white : const Color(0xFF1A202C),
      textSecondary: isDark ? const Color(0xFFA0AEC0) : const Color(0xFF718096),
      success: const Color(0xFF66BB6A),
      warning: const Color(0xFFFFA726),
      danger: const Color(0xFFEF5350),
      surface: secondaryBackgroundColor ??
          (isDark ? const Color(0xFF1E1E1E) : Colors.white),
    );
  }
}

// Localization helper
class _RegistrationLocalizations {
  final BuildContext context;

  _RegistrationLocalizations(this.context);

  bool get isSwahili {
    try {
      final locale = Localizations.localeOf(context);
      return locale.languageCode == 'sw';
    } catch (_) {
      return false;
    }
  }

  String translateDatabaseContent(String englishText) {
    if (!isSwahili || englishText.isEmpty) {
      return englishText;
    }

    final translations = {
      'Education': 'Elimu',
      'Marital status': 'Hali ya Ndoa',
      'Employment and Occupation': 'Ajira na Kazi',
      'Talent': 'Talanta',
      'Gifts': 'Zawadi',
      'Skills': 'Ujuzi',
      'Date of birth': 'Tarehe ya Kuzaliwa',
      'Hobbies': 'Vichezo na Burudani',
      'Public': 'Kila mtu anaweza kuona',
      'Church Members': 'Wanakanisa wenzako tu',
      'Cell Members': 'Wanakikundi chako tu',
      'Private': 'Wewe tu',
      'Everyone': 'Kila Mtu',
      'Only Me': 'Mimi Pekee',
      'Male': 'Mwanaume',
      'Female': 'Mwanamke',
      'Other': 'Nyingine',
      'Single': 'Hajaoa',
      'Married': 'Ameoa',
      'Divorced': 'Ametaliki',
      'Widowed': 'Mfiwa',
      'Separated': 'Amekaa',
      'Primary': 'Msingi',
      'Secondary': 'Sekondari',
      'Diploma': 'Stashahada',
      'Bachelor': 'Shahada ya Kwanza',
      'Master': 'Shahada ya Uzamili',
      'PhD': 'Dokta',
      'Other': 'Nyingine',
      'Employed': 'Anaajiriwa',
      'Self-employed': 'Mwajiriwa wa Kibinafsi',
      'Unemployed': 'Hana Ajira',
      'Student': 'Mwanafunzi',
      'Retired': 'Mstaafu',
      'Basic details': 'Maelezo Msingi',
      'Contact information': 'Mawasiliano',
      'Type': 'Andika',
    };

    return translations[englishText] ?? englishText;
  }

  Map<String, String> get strings {
    return isSwahili ? _swahiliStrings : _englishStrings;
  }

  static final Map<String, String> _englishStrings = {
    'church': 'Church',
    'completeProfile': 'Complete Your Profile',
    'regNumber': 'Registration Number',
    'personalInfo': 'Personal Information',
    'personalInfoDesc': 'Basic information about you',
    'churchFamily': 'Church & Family',
    'churchFamilyDesc': 'Connect with your church community and family',
    'educationWork': 'Education, Skills & Work',
    'educationWorkDesc': 'Your education, skills and current work',
    'skillsInterests': 'Gifts, Talents & Hobbies',
    'skillsInterestsDesc': 'Your spiritual gifts, talents and hobbies',
    'firstName': 'First Name',
    'middleName': 'Middle Name',
    'lastName': 'Last Name',
    'gender': 'Gender',
    'dateOfBirth': 'Date of Birth',
    'maritalStatus': 'Marital Status',
    'marriageAnniversary': 'Marriage Anniversary',
    'email': 'Email',
    'phone': 'Phone Number',
    'address': 'Address',
    'bio': 'Bio/About Me',
    'selectCell': 'Cell',
    'departments': 'Departments',
    'groups': 'Groups',
    'familyInfo': 'Family Information',
    'selectFamily': 'Select Existing Family',
    'createNewFamily': 'Create New Family',
    'familyName': 'Family Name',
    'familyDescription': 'Description',
    'familyMembers': 'Family Members',
    'addMember': 'Add Member',
    'churchMember': 'Church Member',
    'nonChurchMember': 'Non-Church Member',
    'or': 'Or',
    'addFamilyMember': 'Add Family Member',
    'fullName': 'Full Name',
    'relationship': 'Relationship to Family',
    'contacts': 'Contacts',
    'profileImage': 'Profile Image',
    'isHead': 'Are you the Head of this Family?',
    'education': 'Education',
    'highestEducation': 'Highest Education Level',
    'selectEducation': 'Select Education Level',
    'employment': 'Employment',
    'selectOccupation': 'Select Occupation(s)',
    'employmentStatus': 'Employment Status',
    'customEmployment': 'Custom Occupation',
    'skills': 'Skills',
    'addCustomSkill': 'Add your skill if not listed above',
    'spiritualGifts': 'Spiritual Gifts',
    'addCustomGift': 'Add your gift if not listed above',
    'talentsAbilities': 'Talents & Abilities',
    'addCustomTalent': 'Add your talent if not listed above',
    'addCustomHobby': 'Add your hobby if not listed above',
    'privacySettings': 'Privacy',
    'privacyDesc': 'Who can see this',
    'selectPrivacy': 'Select privacy level',
    'public': 'Everyone can see this',
    'churchMembers': 'Church members only',
    'cellMembers': 'Your cell members only',
    'private': 'Only you can see this',
    'applyToAll': 'Apply to all items',
    'previous': 'Previous',
    'next': 'Next',
    'saveContinue': 'Continue',
    'complete': 'Complete',
    'saveExit': 'Save & Exit',
    'exit': 'Exit',
    'continue': 'Continue',
    'startOver': 'Start Over',
    'add': 'Add',
    'delete': 'Delete',
    'upload': 'Upload',
    'select': 'Select',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'applyPrivacy': 'Choose who can see',
    'apply': 'Apply',
    'requiredField': 'Please fill this section',
    'invalidEmail': 'Please enter a valid email',
    'invalidPhone': 'Please enter a valid phone number',
    'selectCellRequired': 'Please select a cell/group',
    'selectFamilyRequired': 'Please select or create a family',
    'saveSuccess': 'Saved successfully',
    'moduleSaved': 'Section saved successfully',
    'memberAdded': 'Family member added successfully',
    'progressRestored': 'Progress restored from last session',
    'registrationComplete': 'Registration Complete!',
    'privacySaved': 'Privacy settings saved',
    'privacyApplied': 'Privacy applied to all sections',
    'saveError': 'Error saving data',
    'uploadError': 'Error uploading image',
    'validationError': 'Please complete all required fields',
    'continueRegistration': 'Continue Registration?',
    'unsavedProgress':
        'You have unsaved registration progress from your last session.',
    'saveProgress': 'Save Progress?',
    'incompleteModules': 'You have {count} incomplete section(s).',
    'progressSaved': 'Your progress will be saved automatically.',
    'autoSaving': 'Auto-saving...',
    'applyPrivacyToAll': 'Apply Privacy to All',
    'applyPrivacyConfirm': 'Apply {privacy} privacy to all items?',
    'enterFirstName': 'Enter your name',
    'enterLastName': 'Enter last name',
    'enterEmail': 'Enter email address',
    'enterPhone': 'Enter phone number',
    'enterAddress': 'Enter your address',
    'enterBio': 'Tell us about yourself',
    'enterCustomHobby': 'Enter your hobby',
    'search': 'Search...',
    'noCellsAvailable': 'No cells/groups available to select',
    'noDepartmentsAvailable': 'No departments available',
    'noGroupsAvailable': 'No groups available',
    'noFamiliesAvailable': 'No existing families available',
    'noEducationLevels': 'No education levels available',
    'noSkillsAvailable': 'No skills listed yet. You can add your own.',
    'noGiftsAvailable': 'No spiritual gifts available',
    'noTalentsAvailable': 'No talents available',
    'noHobbiesAvailable': 'No hobbies available',
    'noPrivacyEntities': 'No privacy settings available',
    'noPrivacyLevels': 'No privacy levels available',
    'noGenderOptions': 'No gender options available',
    'noMaritalStatusOptions': 'No marital status options available',
    'noEmploymentStatusOptions': 'No employment status options available',
    'noOccupationOptions': 'No occupation options available',
    'privacyRequired': 'Please set privacy for all items in this section',
    'privacyComplete': 'Privacy set',
    'privacyIncomplete': 'Privacy required',
    'privacySummary': 'Privacy Summary',
    'privacyForSection': 'Privacy for this section',
    'applyToSection': 'Apply to this section',
    'setPrivacyBeforeContinue': 'Set privacy before continuing',
    'customItems': 'Custom items',
    'addCustom': 'Add custom',
    'typeAndPressEnter': 'Type and press comma to add',
    'institution': 'Institution',
    'fieldOfStudy': 'Field of Study',
    'completionYear': 'Completion Year',
    'required': 'Required',
    'mandatory': 'Mandatory',
    'optional': 'Optional',
    'dobPrivacyNote':
        'Used only for age-related records. You control who can see this.',
    'saveFamily': 'Save Family',
    'addFamilyMembers': 'Add Family Members',
    'selectDepartment': 'Select Department(s)',
    'selectGroup': 'Select Group(s)',
    'hobbies': 'Hobbies & Interests',
    'hobbiesDesc': 'Your leisure activities',
    'facebook': 'Facebook',
    'instagram': 'Instagram',
    'twitter': 'Twitter/X',
    'youtube': 'YouTube',
    'tiktok': 'TikTok',
    'whatsapp': 'WhatsApp',
    'socialAccounts': 'Social Accounts',
    'socialAccountsDesc': 'Connect your social media profiles',
    'deleteFamily': 'Delete Family',
    'deleteMember': 'Delete Member',
    'deleteItem': 'Delete Item',
    'edit': 'Edit',
    'update': 'Update',
    'deleteConfirmation': 'Are you sure you want to delete?',
    'memberDeleted': 'Family member deleted',
    'itemDeleted': 'Item deleted',
    'familyDeleted': 'Family deleted',
    'noFamilySelected': 'No family selected',
    'selectOrCreateFamily': 'Please select or create a family first',
    'multiSelectHint': 'You can select multiple options',
    'tapToSelect': 'Click here to select',
    'tapToDeselect': 'Tap to deselect',
    'basicDetails': 'Basic details',
    'contactInfo': 'Contact information',
    'ifNotListed': 'If not listed above',
    'relationshipToFamily': 'Your Relationship to this Family',
    'isFamilyHead': 'Are you the Head of this Family?',
    'selectRelationship': 'Select your relationship',
    'father': 'Father',
    'mother': 'Mother',
    'son': 'Son',
    'daughter': 'Daughter',
    'husband': 'Husband',
    'wife': 'Wife',
    'brother': 'Brother',
    'sister': 'Sister',
    'grandfather': 'Grandfather',
    'grandmother': 'Grandmother',
    'uncle': 'Uncle',
    'aunt': 'Aunt',
    'cousin': 'Cousin',
    'nephew': 'Nephew',
    'niece': 'Niece',
    'other': 'Other',
    'familyInfoDesc': 'You can add multiple families to your profile',
    'createFamilyDesc': 'Create a new family if it doesn\'t exist yet',
    'addFamilyMemberDesc':
        'Add family members who are not registered in this church',
    'typeCustomRelationship': 'Type your relationship',
    'selectFromList': 'Select from list',
    'orTypeCustom': 'Or type custom relationship',
    'ageGroup': 'Age Group',
    'selectAgeGroup': 'Select Age Group',
    'emailAuthHint': 'Used for login, cannot be changed',
    'phoneAuthHint': 'Used for login, cannot be changed',
    'age': 'Age',
    'ageDesc': 'Your age information',
  };

  static final Map<String, String> _swahiliStrings = {
    'church': 'Kanisa',
    'completeProfile': 'Kamilisha Wasifu',
    'regNumber': 'Namba ya Usajili',
    'personalInfo': 'Taarifa Zako',
    'personalInfoDesc': 'Maelezo muhimu kukuhusu',
    'churchFamily': 'Kanisa na Familia',
    'churchFamilyDesc': 'Ungana na jumuiya ya kanisa na familia yako',
    'educationWork': 'Elimu, Ujuzi na Kazi',
    'educationWorkDesc': 'Elimu yako, ujuzi na kazi unayofanya',
    'skillsInterests': 'Karama, Talanta na Vichezo',
    'skillsInterestsDesc': 'Karama zako, talanta na vichezo unavyopenda',
    'firstName': 'Jina la Kwanza',
    'middleName': 'Jina la Kati',
    'lastName': 'Jina la Mwisho',
    'gender': 'Jinsia',
    'dateOfBirth': 'Tarehe ya Kuzaliwa',
    'maritalStatus': 'Hali ya Ndoa',
    'marriageAnniversary': 'Siku ya Ndoa',
    'email': 'Barua Pepe',
    'phone': 'Namba ya Simu',
    'address': 'Anwani',
    'bio': 'Kuhusu Mimi',
    'selectCell': 'Seli',
    'departments': 'Idara',
    'groups': 'Kikundi',
    'familyInfo': 'Taarifa za Familia',
    'selectFamily': 'Chagua Familia Iliyopo',
    'createNewFamily': 'Unda Familia Mpya',
    'familyName': 'Jina la Familia',
    'familyDescription': 'Maelezo ya Familia',
    'familyMembers': 'Wanafamilia',
    'addMember': 'Ongeza Mwanafamilia',
    'churchMember': 'Mwanakanisa',
    'nonChurchMember': 'Mwanafamilia (Sio Mwanakanisa)',
    'or': 'Au',
    'addFamilyMember': 'Ongeza Mwanafamilia',
    'fullName': 'Jina Kamili',
    'relationship': 'Uhusiano na Familia',
    'contacts': 'Mawasiliano',
    'profileImage': 'Picha ya Wasifu',
    'isHead': 'Je, wewe ni Mkuu wa Familia hii?',
    'education': 'Elimu',
    'highestEducation': 'Elimu Uliyofikia',
    'selectEducation': 'Chagua Kiwango cha Elimu',
    'employment': 'Ajira',
    'selectOccupation': 'Chagua Kazi',
    'employmentStatus': 'Hali ya Ajira',
    'customEmployment': 'Kazi Nyingine',
    'skills': 'Ujuzi',
    'addCustomSkill': 'Ongeza ujuzi wako usio kwenye orodha',
    'spiritualGifts': 'Karama',
    'addCustomGift': 'Ongeza kipawa chako kisicho kwenye orodha',
    'talentsAbilities': 'Talanta',
    'addCustomTalent': 'Ongeza talanta yako isiyo kwenye orodha',
    'addCustomHobby': 'Ongeza kichezo chako kisicho kwenye orodha',
    'privacySettings': 'Nani Anaweza Kuona',
    'privacyDesc': 'Chagua nani aweze kuona',
    'selectPrivacy': 'Chagua',
    'public': 'Kila mtu',
    'churchMembers': 'Wanakanisa tu',
    'cellMembers': 'Wanakikundi wangu tu',
    'private': 'Mimi tu',
    'applyToAll': 'Tumia kwa vyote',
    'previous': 'Nyuma',
    'next': 'Mbele',
    'saveContinue': 'Endelea',
    'complete': 'Maliza',
    'saveExit': 'Hifadhi na Toka',
    'exit': 'Toka',
    'continue': 'Endelea',
    'startOver': 'Anza Tena',
    'add': 'Ongeza',
    'delete': 'Futa',
    'upload': 'Pakia',
    'select': 'Chagua',
    'cancel': 'Ghairi',
    'confirm': 'Thibitisha',
    'applyPrivacy': 'Chagua anayeona',
    'apply': 'Tumia',
    'requiredField': 'Tafadhali jaza hapa',
    'invalidEmail': 'Barua pepe sio sahihi',
    'invalidPhone': 'Namba ya simu sio sahihi',
    'selectCellRequired': 'Tafadhali chagua seli/kikundi',
    'selectFamilyRequired': 'Chagua au unda familia',
    'saveSuccess': 'Imehifadhiwa',
    'moduleSaved': 'Sehemu imehifadhiwa',
    'memberAdded': 'Mwanafamilia ameongezwa',
    'progressRestored': 'Maendeleo yamerudishwa kutoka kwa kikao cha mwisho',
    'registrationComplete': 'Usajili Umekamilika!',
    'privacySaved': 'Umechagua nani aweze kuona',
    'privacyApplied': 'Faragha imetumika kwa sehemu zote',
    'saveError': 'Hitilafu ilitokea, jaribu tena',
    'uploadError': 'Hitilafu kupakia picha',
    'validationError': 'Jaza sehemu zote muhimu',
    'continueRegistration': 'Endelea na Usajili?',
    'unsavedProgress': 'Uliacha bila kumaliza. Ungependa kuendelea?',
    'saveProgress': 'Hifadhi Maendeleo?',
    'incompleteModules': 'Una {count} sehemu isiyokamilika.',
    'progressSaved': 'Maendeleo yako yatahifadhiwa kiotomatiki.',
    'autoSaving': 'Inahifadhi kiotomatiki...',
    'applyPrivacyToAll': 'Tumia Faragha Kwa Wote',
    'applyPrivacyConfirm': 'Tumia faragha ya {privacy} kwa vitu vyote?',
    'enterFirstName': 'Andika jina lako',
    'enterLastName': 'Andika jina la mwisho',
    'enterEmail': 'Andika anwani ya barua pepe',
    'enterPhone': 'Andika nambari ya simu',
    'enterAddress': 'Andika anwani yako',
    'enterBio': 'Tuambie kukuhusu',
    'enterCustomHobby': 'Andika kichezo chako',
    'search': 'Tafuta...',
    'noCellsAvailable': 'Hakuna seli vilivyopo',
    'noDepartmentsAvailable': 'Hakuna idara zilizopatikana',
    'noGroupsAvailable': 'Hakuna makundi yaliyopatikana',
    'noFamiliesAvailable': 'Hakuna familia zilizopo',
    'noEducationLevels': 'Hakuna viwango vya elimu',
    'noSkillsAvailable': 'Haujaongeza ujuzi. Unaweza kuanza sasa.',
    'noGiftsAvailable': 'Haujaongeza karama.',
    'noTalentsAvailable': 'Haujaongeza talanta.',
    'noHobbiesAvailable': 'Haujaongeza vichezo vyako.',
    'noPrivacyEntities': 'Hakuna mipangilio ya faragha iliyopatikana',
    'noPrivacyLevels': 'Hakuna viwango vya faragha vilivyopatikana',
    'noGenderOptions': 'Hakuna chaguzi za jinsia zilizopatikana',
    'noMaritalStatusOptions': 'Hakuna chaguzi za hali ya ndoa zilizopatikana',
    'noEmploymentStatusOptions':
        'Hakuna chaguzi za hali ya ajira zilizopatikana',
    'noOccupationOptions': 'Hakuna chaguzi za kazi zilizopatikana',
    'privacyRequired':
        'Tafadhali weka faragha kwa vitu vyote katika sehemu hii',
    'privacyComplete': 'Faragha imewekwa',
    'privacyIncomplete': 'Faragha inahitajika',
    'privacySummary': 'Muhtasari wa Faragha',
    'privacyForSection': 'Faragha kwa sehemu hii',
    'applyToSection': 'Tumia kwa sehemu hii',
    'setPrivacyBeforeContinue': 'Weka faragha kabla ya kuendelea',
    'customItems': 'Vitu maalum',
    'addCustom': 'Ongeza ambacho hakijaorodheshwa',
    'typeAndPressEnter': 'Chapa na ubonyeze koma kuongeza',
    'institution': 'Shule/Chuo',
    'fieldOfStudy': 'Shahada/Kozi',
    'completionYear': 'Mwaka wa Kumaliza',
    'required': 'Inahitajika',
    'mandatory': 'Lazima',
    'optional': 'Hiari',
    'dobPrivacyNote':
        'Inatumika kujua umri wako tu. Wewe unachagua nani aweze kuona.',
    'saveFamily': 'Hifadhi Familia',
    'addFamilyMembers': 'Ongeza Wanafamilia',
    'selectDepartment': 'Chagua Idara',
    'selectGroup': 'Chagua Makundi',
    'hobbies': 'Vichezo na Burudani',
    'hobbiesDesc': 'Shughuli zako za burudani',
    'facebook': 'Facebook',
    'instagram': 'Instagram',
    'twitter': 'X (Twitter)',
    'youtube': 'YouTube',
    'tiktok': 'TikTok',
    'whatsapp': 'WhatsApp',
    'socialAccounts': 'Akaunti za Mitandao',
    'socialAccountsDesc': 'Unganisha akaunti zako',
    'deleteFamily': 'Futa Familia',
    'deleteMember': 'Futa Mwanafamilia',
    'deleteItem': 'Futa Kitu',
    'edit': 'Hariri',
    'update': 'Sasisha',
    'deleteConfirmation': 'Una hakika unataka kufuta?',
    'memberDeleted': 'Mwanafamilia amefutwa',
    'itemDeleted': 'Imeondolewa',
    'familyDeleted': 'Familia imefutwa',
    'noFamilySelected': 'Haujachagua familia',
    'selectOrCreateFamily': 'Chagua au unda familia kwanza',
    'multiSelectHint': 'Unaweza kuchagua zaidi ya moja',
    'tapToSelect': 'Bonyeza hapa kuchagua',
    'tapToDeselect': 'Gusa kuondoa',
    'basicDetails': 'Maelezo Msingi',
    'contactInfo': 'Mawasiliano',
    'ifNotListed': 'Kama haiko kwenye orodha hapo juu',
    'relationshipToFamily': 'Uhusiano Wako na Familia Hii',
    'isFamilyHead': 'Je, wewe ni Mkuu wa Familia hii?',
    'selectRelationship': 'Chagua uhusiano wako',
    'father': 'Baba',
    'mother': 'Mama',
    'son': 'Mwana',
    'daughter': 'Binti',
    'husband': 'Mume',
    'wife': 'Mke',
    'brother': 'Kaka',
    'sister': 'Dada',
    'grandfather': 'Babu',
    'grandmother': 'Bibi',
    'uncle': 'Mjomba',
    'aunt': 'Shangazi',
    'cousin': 'Binamu',
    'nephew': 'Mjukuu wa kiume',
    'niece': 'Mjukuu wa kike',
    'other': 'Nyingine',
    'familyInfoDesc':
        'Unaweza kuongeza familia zaidi ya moja kwenye wasifu wako',
    'createFamilyDesc':
        'Unda familia mpya ikiwa haipo kwenye orodha ya familia zilizopo',
    'addFamilyMemberDesc': 'Ongeza wanafamilia ambao hawajasajiliwa kanisani',
    'typeCustomRelationship': 'Chapa uhusiano wako',
    'selectFromList': 'Chagua kutoka kwenye orodha',
    'orTypeCustom': 'Au chapa uhusiano wako',
    'ageGroup': 'Kundi la Umri',
    'selectAgeGroup': 'Chagua Kundi la Umri',
    'emailAuthHint': 'Inatumika kwa kuingia, haiwezi kubadilishwa',
    'phoneAuthHint': 'Inatumika kwa kuingia, haiwezi kubadilishwa',
    'age': 'Umri',
    'ageDesc': 'Taarifa zako za umri',
  };

  String format(String key, {Map<String, dynamic>? args}) {
    String text = strings[key] ?? key;

    if (args != null) {
      args.forEach((key, value) {
        text = text.replaceAll('{$key}', value.toString());
      });
    }

    return text;
  }
}

// Privacy Level class
class _PrivacyLevel {
  final int id;
  final String personnel;
  final String description;
  final String translatedPersonnel;
  final IconData icon;

  _PrivacyLevel({
    required this.id,
    required this.personnel,
    required this.description,
    required this.translatedPersonnel,
    required this.icon,
  });

  factory _PrivacyLevel.fromStruct(
      PrivacyLevelStruct? struct, _RegistrationLocalizations localizations) {
    if (struct == null) {
      return _PrivacyLevel(
        id: 0,
        personnel: 'Private',
        description: 'Only you can see',
        translatedPersonnel: 'Private',
        icon: Icons.lock,
      );
    }

    final personnel = struct.personnel ?? '';
    final description = struct.description ?? '';
    IconData icon = Icons.security;

    switch (personnel.toLowerCase()) {
      case 'public':
      case 'everyone':
        icon = Icons.public;
        break;
      case 'church members':
      case 'church_members':
        icon = Icons.church;
        break;
      case 'cell members':
      case 'cell_members':
        icon = Icons.group;
        break;
      case 'private':
      case 'only me':
        icon = Icons.lock;
        break;
      default:
        icon = Icons.security;
    }

    return _PrivacyLevel(
      id: struct.id ?? 0,
      personnel: personnel,
      description: description,
      translatedPersonnel: localizations.translateDatabaseContent(personnel),
      icon: icon,
    );
  }
}

// Display text resolver
String resolveDisplayText(dynamic item) {
  if (item == null) return '';

  // Handle Maps (Supabase direct)
  if (item is Map<String, dynamic>) {
    return item['name'] ??
        item['occupation_name'] ??
        item['status_name'] ??
        item['education_level'] ??
        item['full_name'] ??
        item['group_name'] ??
        '';
  }

  // Handle Structs
  if (item is GenderStruct) return item.name ?? '';
  if (item is MaritalStatusStruct) return item.statusName ?? '';
  if (item is AgeGroupsStruct) return item.groupName ?? '';
  if (item is CellStruct) return item.name ?? '';
  if (item is GroupsStruct) return item.name ?? '';
  if (item is DepartmentsStruct) return item.name ?? '';
  if (item is OccupationsStruct) return item.occupationName ?? '';
  if (item is SkillsStruct) return item.name ?? '';
  if (item is GiftsStruct) return item.name ?? '';
  if (item is TalentsStruct) return item.name ?? '';
  if (item is HobbiesStruct) return item.name ?? '';
  if (item is FormalEducationLevelStruct) return item.educationLevel ?? '';
  if (item is EmploymentStatusStruct) return item.statusName ?? '';

  return '';
}

// Modern Date Picker
class _ModernDatePicker extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final VoidCallback? onChanged;
  final _AppColors colors;
  final Color primaryColor;
  final Color secondaryColor;

  const _ModernDatePicker({
    required this.controller,
    required this.label,
    this.onChanged,
    required this.colors,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colors.textSecondary),
        floatingLabelStyle: TextStyle(color: colors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_kBorderRadius),
          borderSide: BorderSide(color: colors.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_kBorderRadius),
          borderSide: BorderSide(color: colors.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_kBorderRadius),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        filled: true,
        fillColor: colors.secondaryBackground,
        suffixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(Icons.calendar_month, color: colors.textSecondary),
        ),
      ),
      onTap: () async {
        final currentDate = controller.text.isNotEmpty
            ? DateTime.parse(controller.text)
            : DateTime.now();

        final date = await showDatePicker(
          context: context,
          initialDate: currentDate,
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: isDark
                  ? ThemeData.dark().copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: primaryColor,
                        onPrimary: Colors.white,
                        surface: colors.secondaryBackground,
                        onSurface: Colors.white,
                        background: colors.secondaryBackground,
                      ),
                      dialogBackgroundColor: colors.secondaryBackground,
                      textTheme: Theme.of(context).textTheme.copyWith(
                            bodyLarge: TextStyle(color: Colors.white),
                            bodyMedium: TextStyle(color: Colors.white),
                            titleMedium: TextStyle(color: Colors.white),
                          ),
                    )
                  : ThemeData.light().copyWith(
                      colorScheme: ColorScheme.light(
                        primary: primaryColor,
                        onPrimary: Colors.white,
                        surface: colors.secondaryBackground,
                        onSurface: colors.textPrimary,
                        background: colors.secondaryBackground,
                      ),
                      dialogBackgroundColor: colors.secondaryBackground,
                    ),
              child: child!,
            );
          },
        );
        if (date != null) {
          controller.text =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
          onChanged?.call();
        }
      },
    );
  }
}

// Modern Image Picker with Supabase upload
class _ModernImagePicker extends StatefulWidget {
  final String? currentImage;
  final Function(String?) onImageChanged;
  final String bucketName;
  final String filePath;
  final String supabaseUrl;
  final String supabaseKey;
  final _AppColors colors;
  final bool isFamilyMember;
  final String? userId;

  const _ModernImagePicker({
    required this.currentImage,
    required this.onImageChanged,
    required this.bucketName,
    required this.filePath,
    required this.supabaseUrl,
    required this.supabaseKey,
    required this.colors,
    this.isFamilyMember = false,
    this.userId,
  });

  @override
  __ModernImagePickerState createState() => __ModernImagePickerState();
}

class __ModernImagePickerState extends State<_ModernImagePicker> {
  bool _isUploading = false;
  String? _currentImageUrl;
  String? _currentBlurHash;

  @override
  void initState() {
    super.initState();
    _extractCurrentImageData();
  }

  @override
  void didUpdateWidget(_ModernImagePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentImage != oldWidget.currentImage) {
      _extractCurrentImageData();
    }
  }

  void _extractCurrentImageData() {
    if (widget.currentImage == null) {
      setState(() {
        _currentImageUrl = null;
        _currentBlurHash = null;
      });
      return;
    }

    try {
      final data = jsonDecode(widget.currentImage!);
      setState(() {
        _currentImageUrl = data['image_url'];
        _currentBlurHash = data['bash_string'];
      });
    } catch (_) {
      setState(() {
        _currentImageUrl = widget.currentImage;
        _currentBlurHash = null;
      });
    }
  }

  Future<void> _deleteCurrentImage() async {
    if (_currentImageUrl == null) return;

    try {
      final uri = Uri.parse(_currentImageUrl!);
      final pathSegments = uri.path.split('/');
      if (pathSegments.length < 6) return;

      final filePath = pathSegments.sublist(4).join('/');
      final deleteUrl =
          '${widget.supabaseUrl}/storage/v1/object/${widget.bucketName}/$filePath';

      final response = await http.delete(
        Uri.parse(deleteUrl),
        headers: {
          'Authorization': 'Bearer ${widget.supabaseKey}',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        // Silently handle deletion failure
      }
    } catch (_) {
      // Silently handle deletion error
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (pickedFile != null) {
      setState(() {
        _isUploading = true;
      });

      try {
        if (_currentImageUrl != null) {
          await _deleteCurrentImage();
        }

        final bytes = await pickedFile.readAsBytes();
        final file = FFUploadedFile(
          bytes: Uint8List.fromList(bytes),
          name: pickedFile.name,
        );

        final result = await uploadFileToSupabaseAndGetBlurHash(
          widget.bucketName,
          widget.filePath,
          file,
          widget.supabaseUrl,
          widget.supabaseKey,
        );

        if (result != null) {
          widget.onImageChanged(result);
          _extractCurrentImageData();
          _showSnackBar(
              'Profile photo uploaded successfully', widget.colors.success);
        } else {
          throw Exception('Upload failed');
        }
      } catch (_) {
        _showSnackBar('Error uploading image', widget.colors.danger);
      } finally {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(0),
            topRight: Radius.circular(0),
          ),
        ),
        margin: EdgeInsets.zero,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isUploading ? null : _pickImage,
      child: Stack(
        children: [
          Container(
            width: widget.isFamilyMember ? 60 : 80,
            height: widget.isFamilyMember ? 60 : 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.colors.primary,
                width: 2,
              ),
            ),
            child: ClipOval(
              child: _currentImageUrl != null
                  ? Image.network(
                      _currentImageUrl!,
                      width: widget.isFamilyMember ? 56 : 76,
                      height: widget.isFamilyMember ? 56 : 76,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            color: widget.colors.primary,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    )
                  : _buildPlaceholder(),
            ),
          ),
          if (_isUploading)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: widget.isFamilyMember ? 24 : 28,
              height: widget.isFamilyMember ? 24 : 28,
              decoration: BoxDecoration(
                color: widget.colors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                    color: widget.colors.secondaryBackground, width: 2),
              ),
              child: Icon(
                Icons.camera_alt,
                size: widget.isFamilyMember ? 12 : 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: widget.isFamilyMember ? 56 : 76,
      height: widget.isFamilyMember ? 56 : 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.colors.secondaryBackground,
      ),
      child: Icon(
        Icons.person,
        size: widget.isFamilyMember ? 24 : 32,
        color: widget.colors.textSecondary,
      ),
    );
  }
}

// Modern Header with Public ID
class _ModernHeader extends StatefulWidget {
  final String? churchName;
  final String firstName;
  final String lastName;
  final String? initialProfileImage;
  final String? publicId;
  final _AppColors colors;
  final _RegistrationLocalizations localizations;
  final String bucketName;
  final String filePath;
  final String supabaseUrl;
  final String supabaseKey;
  final Function(String?)? onImageSaved;

  const _ModernHeader({
    required this.churchName,
    required this.firstName,
    required this.lastName,
    required this.initialProfileImage,
    required this.publicId,
    required this.colors,
    required this.localizations,
    required this.bucketName,
    required this.filePath,
    required this.supabaseUrl,
    required this.supabaseKey,
    this.onImageSaved,
  });

  @override
  State<_ModernHeader> createState() => _ModernHeaderState();
}

class _ModernHeaderState extends State<_ModernHeader> {
  String? _currentImageJson;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    _currentImageJson = widget.initialProfileImage;
    _extractImageUrl();
  }

  void _extractImageUrl() {
    if (_currentImageJson == null) return;
    try {
      final map = jsonDecode(_currentImageJson!);
      _currentImageUrl = map['image_url'];
    } catch (_) {
      _currentImageUrl = null;
    }
  }

  void _onImageChanged(String? imageJson) {
    if (imageJson == null) return;

    setState(() {
      _currentImageJson = imageJson;
      _extractImageUrl();
    });

    widget.onImageSaved?.call(imageJson);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.colors.secondaryBackground,
        borderRadius: BorderRadius.circular(_kCardBorderRadius),
        border: Border.all(color: widget.colors.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.churchName?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.church,
                            size: 16, color: widget.colors.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.churchName!,
                            style: TextStyle(
                              fontSize: 14,
                              color: widget.colors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '${widget.firstName} ${widget.lastName}'.trim(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: widget.colors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.publicId?.isNotEmpty == true)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.colors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.colors.primary,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${widget.localizations.strings['regNumber']}: ${widget.publicId}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: widget.colors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _ModernImagePicker(
            currentImage: _currentImageJson,
            bucketName: widget.bucketName,
            filePath: widget.filePath,
            supabaseUrl: widget.supabaseUrl,
            supabaseKey: widget.supabaseKey,
            colors: widget.colors,
            onImageChanged: _onImageChanged,
          ),
        ],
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
    required List<int> selectedIds,
    required String Function(dynamic) displayText,
    required Function(List<int>) onSelectionChanged,
    required _AppColors colors,
    required _RegistrationLocalizations localizations,
    bool multiSelect = true,
    bool searchable = true,
  }) async {
    final TextEditingController searchController = TextEditingController();
    List<dynamic> filteredItems = List.from(items);
    List<int> currentSelectedIds = List.from(selectedIds);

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
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: colors.secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: colors.textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar (if searchable)
                  if (searchable)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setModalState(() {
                            filterItems(value);
                          });
                        },
                        decoration: InputDecoration(
                          hintText: localizations.strings['search'],
                          prefixIcon: Icon(Icons.search, color: colors.primary),
                          suffixIcon: searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    searchController.clear();
                                    setModalState(() {
                                      filterItems('');
                                    });
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.primary),
                          ),
                          filled: true,
                          fillColor: colors.primaryBackground,
                        ),
                      ),
                    ),

                  // Items List
                  Expanded(
                    child: filteredItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  localizations.isSwahili
                                      ? 'Hakuna vitu vilivyopatikana'
                                      : 'No items found',
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                  ),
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
                              final itemId = _safeExtractId(item);
                              final isSelected = itemId != null &&
                                  currentSelectedIds.contains(itemId);
                              final display = displayText(item);

                              return ListTile(
                                title: Text(
                                  display,
                                  style: TextStyle(
                                    color: isSelected
                                        ? colors.secondary
                                        : colors.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                                leading: multiSelect
                                    ? Checkbox(
                                        value: isSelected,
                                        onChanged: (value) {
                                          if (itemId == null) return;

                                          setModalState(() {
                                            if (isSelected) {
                                              currentSelectedIds.remove(itemId);
                                            } else {
                                              currentSelectedIds.add(itemId);
                                            }
                                          });
                                        },
                                        activeColor: colors.secondary,
                                      )
                                    : Radio(
                                        value: itemId,
                                        groupValue:
                                            currentSelectedIds.isNotEmpty
                                                ? currentSelectedIds.first
                                                : null,
                                        onChanged: (value) {
                                          if (value == null) return;
                                          setModalState(() {
                                            currentSelectedIds = [value];
                                          });
                                        },
                                        activeColor: colors.secondary,
                                      ),
                                onTap: () {
                                  if (itemId == null) return;

                                  setModalState(() {
                                    if (multiSelect) {
                                      if (isSelected) {
                                        currentSelectedIds.remove(itemId);
                                      } else {
                                        currentSelectedIds.add(itemId);
                                      }
                                    } else {
                                      currentSelectedIds = [itemId];
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),

                  // Footer with multi-select hint and actions
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: colors.borderColor),
                      ),
                      color: colors.primaryBackground,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (multiSelect)
                          Text(
                            localizations.strings['multiSelectHint']!,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${currentSelectedIds.length} ${localizations.isSwahili ? 'imechaguliwa' : 'selected'}',
                              style: TextStyle(
                                color: colors.textSecondary,
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                onSelectionChanged(currentSelectedIds);
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                              ),
                              child: Text(
                                localizations.strings['apply']!,
                                style: TextStyle(fontSize: 14),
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

  static int? _safeExtractId(dynamic item) {
    try {
      if (item == null) return null;
      if (item is DepartmentsStruct) return item.id;
      if (item is GroupsStruct) return item.id;
      if (item is HobbiesStruct) return item.id;
      if (item is SkillsStruct) return item.id;
      if (item is TalentsStruct) return item.id;
      if (item is GiftsStruct) return item.id;
      if (item is OccupationsStruct) return item.id;
      if (item is FormalEducationLevelStruct) return item.id;
      if (item is EmploymentStatusStruct) return item.id;
      if (item is GenderStruct) return item.id;
      if (item is MaritalStatusStruct) return item.id;
      if (item is CellStruct) return item.id;
      if (item is FamiliesStruct) return item.id;
      if (item is AgeGroupsStruct) return item.id;
      // Handle Maps
      if (item is Map<String, dynamic>) {
        return item['id'] ?? item['Id'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

// Simple Dropdown for Gender, Marital Status and Age Group
class _SimpleDropdown extends StatelessWidget {
  final String? label;
  final String hintText;
  final List<dynamic> items;
  final int? selectedId;
  final String Function(dynamic) displayText;
  final ValueChanged<int?> onChanged;
  final _AppColors colors;
  final _RegistrationLocalizations localizations;
  final bool isRequired;
  final String? errorText;
  final bool isTouched;
  final VoidCallback? onTap;

  const _SimpleDropdown({
    this.label,
    required this.hintText,
    required this.items,
    required this.selectedId,
    required this.displayText,
    required this.onChanged,
    required this.colors,
    required this.localizations,
    this.isRequired = false,
    this.errorText,
    this.isTouched = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final validIds =
        items.map((e) => _safeExtractId(e)).whereType<int>().toSet();
    final int? safeValue =
        selectedId != null && validIds.contains(selectedId) ? selectedId : null;
    final bool showError = isRequired && selectedId == null && isTouched;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Optional label
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Dropdown field
        InkWell(
          onTap: () {
            onTap?.call();

            if (items.isNotEmpty) {
              _showSimpleSelectionDialog(context);
            }
          },
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            decoration: BoxDecoration(
              color: colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(
                color: showError ? colors.danger : colors.borderColor,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Text(
                      safeValue != null
                          ? _getDisplayTextForId(safeValue)
                          : hintText,
                      style: TextStyle(
                        color: showError
                            ? colors.danger
                            : (safeValue != null
                                ? colors.textPrimary
                                : colors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.arrow_drop_down,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Error text
        if (showError) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              errorText ?? localizations.strings['requiredField']!,
              style: TextStyle(
                color: colors.danger,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showSimpleSelectionDialog(BuildContext context) {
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
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label ?? hintText,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: colors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              localizations.isSwahili
                                  ? 'Hakuna chaguzi zilizopatikana'
                                  : 'No options available',
                              style: TextStyle(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final itemId = _safeExtractId(item);
                          final isSelected =
                              itemId != null && selectedId == itemId;
                          final display = displayText(item);

                          return ListTile(
                            title: Text(
                              display,
                              style: TextStyle(
                                color: isSelected
                                    ? colors.secondary
                                    : colors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            leading: Radio<int?>(
                              value: itemId,
                              groupValue: selectedId,
                              onChanged: (value) {
                                onChanged(value);
                                Navigator.pop(context);
                              },
                              activeColor: colors.secondary,
                            ),
                            onTap: () {
                              onChanged(itemId);
                              Navigator.pop(context);
                            },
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

  String _getDisplayTextForId(int id) {
    try {
      final item = items.firstWhere(
        (item) => _safeExtractId(item) == id,
        orElse: () => null,
      );
      if (item != null) {
        if (item is AgeGroupsStruct) {
          final groupName = item.groupName ?? '';
          final ageRange = item.ageRange ?? '';
          if (groupName.isNotEmpty && ageRange.isNotEmpty) {
            return '$groupName ($ageRange)';
          } else if (groupName.isNotEmpty) {
            return groupName;
          } else if (ageRange.isNotEmpty) {
            return ageRange;
          }
          return '';
        }
        return displayText(item);
      }
    } catch (_) {
      // ignore
    }
    return '';
  }

  int? _safeExtractId(dynamic item) {
    try {
      if (item == null) return null;
      if (item is GenderStruct) return item.id;
      if (item is MaritalStatusStruct) return item.id;
      if (item is AgeGroupsStruct) return item.id;
      if (item is Map<String, dynamic>) {
        return item['id'] ?? item['Id'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

// Structured Selector Field with Add Button
class _StructuredSelectorField extends StatefulWidget {
  final String sectionTitle;
  final List<dynamic> items;
  final List<int> selectedIds;
  final String Function(dynamic) displayText;
  final Function(List<int>) onSelectionChanged;
  final _AppColors colors;
  final _RegistrationLocalizations localizations;
  final List<String> customItems;
  final Function(List<String>) onCustomItemsChanged;
  final String itemName;
  final String hintText;
  final bool showCustomSection;
  final bool showTitle;
  final bool showOptional;

  const _StructuredSelectorField({
    required this.sectionTitle,
    required this.items,
    required this.selectedIds,
    required this.displayText,
    required this.onSelectionChanged,
    required this.colors,
    required this.localizations,
    required this.customItems,
    required this.onCustomItemsChanged,
    required this.itemName,
    required this.hintText,
    this.showCustomSection = true,
    this.showTitle = true,
    this.showOptional = false,
  });

  @override
  State<_StructuredSelectorField> createState() =>
      _StructuredSelectorFieldState();
}

class _StructuredSelectorFieldState extends State<_StructuredSelectorField> {
  final TextEditingController _customController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _customController.addListener(_updateAddButtonState);
  }

  @override
  void dispose() {
    _customController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateAddButtonState() {
    setState(() {});
  }

  void _addCustomItem() {
    final text = _customController.text.trim();
    if (text.isEmpty) return;

    final newItems = List<String>.from(widget.customItems);
    if (!newItems.contains(text)) {
      newItems.add(text);
      widget.onCustomItemsChanged(newItems);
    }

    _customController.clear();
    _focusNode.unfocus();
  }

  void _removeCustomItem(int index) {
    final newItems = List<String>.from(widget.customItems);
    newItems.removeAt(index);
    widget.onCustomItemsChanged(newItems);
  }

  void _removeSelectedItem(int itemId) {
    final newIds = List<int>.from(widget.selectedIds);
    newIds.remove(itemId);
    widget.onSelectionChanged(newIds);
  }

  @override
  Widget build(BuildContext context) {
    final selectedItems = widget.items.where((item) {
      final itemId = _SelectionBottomSheet._safeExtractId(item);
      return itemId != null && widget.selectedIds.contains(itemId);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SECTION TITLE ONLY - Conditionally show
        if (widget.showTitle) ...[
          Text(
            widget.sectionTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: widget.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
        ],

        // SELECTOR FIELD
        InkWell(
          onTap: () {
            _SelectionBottomSheet.show(
              context: context,
              title: widget.sectionTitle,
              items: widget.items,
              selectedIds: widget.selectedIds,
              displayText: widget.displayText,
              onSelectionChanged: widget.onSelectionChanged,
              colors: widget.colors,
              localizations: widget.localizations,
              multiSelect: true,
              searchable: true,
            );
          },
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(color: widget.colors.borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.selectedIds.isEmpty && widget.customItems.isEmpty
                        ? widget.hintText
                        : '${widget.selectedIds.length + widget.customItems.length} '
                            '${widget.localizations.isSwahili ? 'imechaguliwa' : 'selected'}',
                    style: TextStyle(
                      color: widget.selectedIds.isEmpty &&
                              widget.customItems.isEmpty
                          ? widget.colors.textSecondary
                          : widget.colors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: widget.colors.textSecondary,
                ),
              ],
            ),
          ),
        ),

        // CHIPS
        if (selectedItems.isNotEmpty || widget.customItems.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...selectedItems.map((item) {
                final itemId = _SelectionBottomSheet._safeExtractId(item)!;
                final display = widget.displayText(item);

                return Chip(
                  label: Text(display),
                  backgroundColor: widget.colors.primary.withOpacity(0.1),
                  side: BorderSide(
                    color: widget.colors.primary.withOpacity(0.3),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => _removeSelectedItem(itemId),
                );
              }),
              ...widget.customItems.asMap().entries.map((entry) {
                return Chip(
                  label: Text(entry.value),
                  backgroundColor: widget.colors.primary.withOpacity(0.1),
                  side: BorderSide(
                    color: widget.colors.primary.withOpacity(0.3),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => _removeCustomItem(entry.key),
                );
              }),
            ],
          ),
        ],

        // CUSTOM INPUT SECTION (only show if enabled)
        if (widget.showCustomSection) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.colors.primaryBackground.withOpacity(0.5),
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(color: widget.colors.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.localizations.isSwahili
                      ? 'Ongeza ${widget.itemName} chako ambacho hakijaorodheshwa hapo juu'
                      : 'Add your ${widget.itemName} if not listed above',
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customController,
                        focusNode: _focusNode,
                        decoration: InputDecoration(
                          hintText: widget.localizations.isSwahili
                              ? widget.itemName == 'kipawa'
                                  ? 'Andika kipawa chako hapa'
                                  : widget.itemName == 'kichezo'
                                      ? 'Andika kichezo chako hapa'
                                      : widget.itemName == 'ujuzi'
                                          ? 'Andika ujuzi wako hapa'
                                          : 'Andika ${widget.itemName} hapa'
                              : 'Type your ${widget.itemName} here',
                          filled: true,
                          fillColor: widget.colors.secondaryBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                            borderSide:
                                BorderSide(color: widget.colors.borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                            borderSide:
                                BorderSide(color: widget.colors.primary),
                          ),
                          suffixIcon: _customController.text.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: ElevatedButton(
                                    onPressed: _addCustomItem,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: widget.colors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            _kBorderRadius),
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      widget.localizations.isSwahili
                                          ? 'Ongeza'
                                          : 'Add',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        onSubmitted: (_) => _addCustomItem(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// Occupation Selector Field with Add Button
class _OccupationSelectorField extends StatefulWidget {
  final List<dynamic> items;
  final List<int> selectedIds;
  final String Function(dynamic) displayText;
  final Function(List<int>) onSelectionChanged;
  final _AppColors colors;
  final _RegistrationLocalizations localizations;
  final String? customItem;
  final Function(String?) onCustomItemChanged;

  const _OccupationSelectorField({
    required this.items,
    required this.selectedIds,
    required this.displayText,
    required this.onSelectionChanged,
    required this.colors,
    required this.localizations,
    this.customItem,
    required this.onCustomItemChanged,
  });

  @override
  State<_OccupationSelectorField> createState() =>
      _OccupationSelectorFieldState();
}

class _OccupationSelectorFieldState extends State<_OccupationSelectorField> {
  final TextEditingController _customController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.customItem != null && widget.customItem!.isNotEmpty) {
      _customController.text = widget.customItem!;
    }
    _customController.addListener(_updateAddButtonState);
  }

  @override
  void didUpdateWidget(_OccupationSelectorField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.customItem != oldWidget.customItem) {
      _customController.text = widget.customItem ?? '';
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateAddButtonState() {
    setState(() {});
  }

  void _addCustomItem() {
    final text = _customController.text.trim();
    if (text.isEmpty) return;

    widget.onCustomItemChanged(text);
    _customController.clear();
    _focusNode.unfocus();
  }

  void _removeCustomItem() {
    widget.onCustomItemChanged(null);
    _customController.clear();
  }

  void _removeSelectedItem(int itemId) {
    final newIds = List<int>.from(widget.selectedIds);
    newIds.remove(itemId);
    widget.onSelectionChanged(newIds);
  }

  @override
  Widget build(BuildContext context) {
    final selectedItems = widget.items.where((item) {
      final itemId = _SelectionBottomSheet._safeExtractId(item);
      return itemId != null && widget.selectedIds.contains(itemId);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SELECTOR FIELD
        InkWell(
          onTap: () {
            _SelectionBottomSheet.show(
              context: context,
              title: widget.localizations.strings['employment']!,
              items: widget.items,
              selectedIds: widget.selectedIds,
              displayText: widget.displayText,
              onSelectionChanged: widget.onSelectionChanged,
              colors: widget.colors,
              localizations: widget.localizations,
              multiSelect: true,
              searchable: true,
            );
          },
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(color: widget.colors.borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.selectedIds.isEmpty &&
                            (widget.customItem == null ||
                                widget.customItem!.isEmpty)
                        ? widget.localizations.strings['selectOccupation']!
                        : '${widget.selectedIds.length + (widget.customItem?.isNotEmpty == true ? 1 : 0)} '
                            '${widget.localizations.isSwahili ? 'imechaguliwa' : 'selected'}',
                    style: TextStyle(
                      color: widget.selectedIds.isEmpty &&
                              (widget.customItem == null ||
                                  widget.customItem!.isEmpty)
                          ? widget.colors.textSecondary
                          : widget.colors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: widget.colors.textSecondary,
                ),
              ],
            ),
          ),
        ),

        // CHIPS
        if (selectedItems.isNotEmpty ||
            (widget.customItem != null && widget.customItem!.isNotEmpty)) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...selectedItems.map((item) {
                final itemId = _SelectionBottomSheet._safeExtractId(item)!;
                final display = widget.displayText(item);

                return Chip(
                  label: Text(display),
                  backgroundColor: widget.colors.primary.withOpacity(0.1),
                  side: BorderSide(
                    color: widget.colors.primary.withOpacity(0.3),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => _removeSelectedItem(itemId),
                );
              }),
              if (widget.customItem != null && widget.customItem!.isNotEmpty)
                Chip(
                  label: Text(widget.customItem!),
                  backgroundColor: widget.colors.primary.withOpacity(0.1),
                  side: BorderSide(
                    color: widget.colors.primary.withOpacity(0.3),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: _removeCustomItem,
                ),
            ],
          ),
        ],

        // CUSTOM INPUT SECTION
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.colors.primaryBackground.withOpacity(0.5),
            borderRadius: BorderRadius.circular(_kBorderRadius),
            border: Border.all(color: widget.colors.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.localizations.isSwahili
                    ? 'Ongeza kazi yako ambayo haijaorodheshwa hapo juu'
                    : 'Add your occupation if not listed above',
                style: TextStyle(
                  fontSize: 12,
                  color: widget.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customController,
                      focusNode: _focusNode,
                      decoration: InputDecoration(
                        hintText: widget.localizations.isSwahili
                            ? 'Andika kazi yako hapa'
                            : 'Type your occupation here',
                        filled: true,
                        fillColor: widget.colors.secondaryBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          borderSide:
                              BorderSide(color: widget.colors.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          borderSide: BorderSide(color: widget.colors.primary),
                        ),
                        suffixIcon: _customController.text.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: ElevatedButton(
                                  onPressed: _addCustomItem,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: widget.colors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(_kBorderRadius),
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    widget.localizations.isSwahili
                                        ? 'Ongeza'
                                        : 'Add',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              )
                            : null,
                      ),
                      onSubmitted: (_) => _addCustomItem(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Family Member Form with Relationship Selector
class _FamilyMemberForm extends StatefulWidget {
  final int? familyId;
  final String tempFamilyId;
  final void Function(FamilyMembersStruct member)? onSave;
  final void Function(FamilyMembersStruct member)? onUpdate;
  final VoidCallback onCancel;
  final _AppColors colors;
  final bool isExistingFamily;
  final String familyName;
  final FamilyMembersStruct? existingMember;
  final String bucketName;
  final String filePath;
  final String supabaseUrl;
  final String supabaseKey;
  final bool isCurrentUser;
  final List<String> relationshipOptions;
  final String? churchName;

  const _FamilyMemberForm({
    this.familyId,
    required this.tempFamilyId,
    this.onSave,
    this.onUpdate,
    required this.onCancel,
    required this.colors,
    required this.isExistingFamily,
    required this.familyName,
    this.existingMember,
    required this.bucketName,
    required this.filePath,
    required this.supabaseUrl,
    required this.supabaseKey,
    this.isCurrentUser = false,
    required this.relationshipOptions,
    this.churchName,
  });

  @override
  State<_FamilyMemberForm> createState() => _FamilyMemberFormState();
}

class _FamilyMemberFormState extends State<_FamilyMemberForm> {
  final _formKey = GlobalKey<FormState>();
  String _fullName = '';
  String _relationship = '';
  String? _contacts;
  bool _isHead = false;
  String? _imageJsonString;
  final TextEditingController _customRelationshipController =
      TextEditingController();
  bool _showCustomRelationshipInput = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingMember != null) {
      _fullName = widget.existingMember!.fullName ?? '';
      _relationship = widget.existingMember!.relationship ?? '';
      _contacts = widget.existingMember!.contacts;
      _isHead = widget.existingMember!.isHead ?? false;
      _imageJsonString = widget.existingMember!.image;

      if (_relationship.isNotEmpty &&
          !widget.relationshipOptions.contains(_relationship) &&
          ![
            'father',
            'mother',
            'son',
            'daughter',
            'husband',
            'wife',
            'brother',
            'sister',
            'grandfather',
            'grandmother',
            'uncle',
            'aunt',
            'cousin',
            'nephew',
            'niece',
            'other'
          ].contains(_relationship.toLowerCase())) {
        _customRelationshipController.text = _relationship;
        _showCustomRelationshipInput = true;
      }
    } else if (widget.isCurrentUser) {
      _relationship = '';
      _isHead = false;
    }
  }

  void _showRelationshipSelector() {
    final localizations = _RegistrationLocalizations(context);

    String localRelationship = _relationship;
    bool localShowCustom = _showCustomRelationshipInput;
    final TextEditingController localCustomController =
        TextEditingController(text: _customRelationshipController.text);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  color: widget.colors.secondaryBackground,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    // HEADER
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: widget.colors.primaryBackground,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              localizations.isSwahili
                                  ? 'Chagua au andika uhusiano'
                                  : 'Select or type relationship',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: widget.colors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close,
                                color: widget.colors.textSecondary),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),

                    // LIST
                    Expanded(
                      child: ListView(
                        children:
                            widget.relationshipOptions.map((relationship) {
                          return RadioListTile<String>(
                            value: relationship,
                            groupValue: localRelationship,
                            activeColor: widget.colors.primary,
                            title: Text(relationship),
                            onChanged: (value) {
                              setModalState(() {
                                localRelationship = value!;
                                localShowCustom = false;
                                localCustomController.clear();
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),

                    const Divider(),

                    // CUSTOM INPUT
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizations.isSwahili
                                ? 'Au andika uhusiano wako'
                                : 'Or type your relationship',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: widget.colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: localCustomController,
                            decoration: InputDecoration(
                              hintText: localizations.isSwahili
                                  ? 'Andika hapa'
                                  : 'Type here',
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: widget.colors.primary),
                              ),
                            ),
                            onChanged: (value) {
                              setModalState(() {
                                localRelationship =
                                    value.trim().isEmpty ? '' : value.trim();
                                localShowCustom = value.trim().isNotEmpty;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: localRelationship.isEmpty
                                  ? null
                                  : () {
                                      setState(() {
                                        _relationship = localRelationship;
                                        _showCustomRelationshipInput =
                                            localShowCustom;
                                        _customRelationshipController.text =
                                            localShowCustom
                                                ? localRelationship
                                                : '';
                                      });
                                      Navigator.pop(context);
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: widget.colors.primary,
                              ),
                              child: Text(
                                  localizations.strings['apply'] ?? 'Apply'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    if (_showCustomRelationshipInput &&
        _customRelationshipController.text.isNotEmpty) {
      _relationship = _customRelationshipController.text.trim();
    }

    // Validate relationship for current user
    if (widget.isCurrentUser && _relationship.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: widget.colors.secondaryBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kCardBorderRadius),
          ),
          title: Text('Relationship Required'),
          content: Text(
            'You must set your relationship to the family. Without a relationship, the family will be removed from your profile.',
            style: TextStyle(color: widget.colors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: widget.colors.primary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onCancel();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.colors.danger,
              ),
              child: Text('Remove Family'),
            ),
          ],
        ),
      );
      return;
    }

    // Validate relationship for family member
    if (!widget.isCurrentUser && _relationship.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: widget.colors.secondaryBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kCardBorderRadius),
          ),
          title: Text('Relationship Required'),
          content: Text(
            'You must set a relationship for this family member.',
            style: TextStyle(color: widget.colors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: TextStyle(color: widget.colors.primary),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final member = FamilyMembersStruct(
      id: widget.existingMember?.id,
      familyId: widget.familyId ?? widget.existingMember?.familyId,
      fullName: _fullName,
      relationship: _relationship,
      contacts: _contacts,
      isHead: _isHead,
      image: _imageJsonString,
      tempFamilyId: widget.tempFamilyId,
    );

    if (widget.existingMember != null && widget.onUpdate != null) {
      widget.onUpdate!(member);
    } else if (widget.onSave != null) {
      widget.onSave!(member);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = _RegistrationLocalizations(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.colors.secondaryBackground,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isCurrentUser
                      ? 'Your Relationship to Family'
                      : (widget.existingMember != null
                          ? 'Edit Family Member'
                          : 'Add Family Member'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: widget.colors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: widget.colors.textSecondary),
                  onPressed: widget.onCancel,
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              widget.isCurrentUser
                  ? 'Set your relationship to the "${widget.familyName}" family. This helps others understand your role in the family.'
                  : 'Add a family member who is NOT registered in ${widget.churchName ?? "this church"}. Church members will be linked through their own registration.',
              style: TextStyle(color: widget.colors.textSecondary),
            ),

            const SizedBox(height: 16),

            // IMAGE PICKER - Only for non-current user
            if (!widget.isCurrentUser) ...[
              Center(
                child: _ModernImagePicker(
                  currentImage: _imageJsonString,
                  onImageChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _imageJsonString = value;
                    });
                  },
                  bucketName: widget.bucketName,
                  filePath: widget.filePath,
                  supabaseUrl: widget.supabaseUrl,
                  supabaseKey: widget.supabaseKey,
                  colors: widget.colors,
                  isFamilyMember: true,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // FORM
            Form(
              key: _formKey,
              child: Column(
                children: [
                  if (!widget.isCurrentUser)
                    TextFormField(
                      initialValue: _fullName,
                      decoration: InputDecoration(
                        labelText: 'Full Name *',
                        labelStyle:
                            TextStyle(color: widget.colors.textSecondary),
                        floatingLabelStyle:
                            TextStyle(color: widget.colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                        ),
                        filled: true,
                        fillColor: widget.colors.secondaryBackground,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          borderSide: BorderSide(color: widget.colors.primary),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                      onSaved: (v) => _fullName = v!,
                    ),
                  if (!widget.isCurrentUser) const SizedBox(height: 12),

                  // Relationship selector
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${localizations.strings['relationship']} *',
                        style: TextStyle(
                          fontSize: 14,
                          color: widget.colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Relationship selector field
                      InkWell(
                        onTap: _showRelationshipSelector,
                        borderRadius: BorderRadius.circular(_kBorderRadius),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: widget.colors.secondaryBackground,
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                            border:
                                Border.all(color: widget.colors.borderColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _showCustomRelationshipInput &&
                                          _customRelationshipController
                                              .text.isNotEmpty
                                      ? _customRelationshipController.text
                                      : _relationship.isNotEmpty
                                          ? _relationship
                                          : widget.isCurrentUser
                                              ? 'Select or type relationship'
                                              : localizations.strings[
                                                  'selectRelationship']!,
                                  style: TextStyle(
                                    color: (_relationship.isNotEmpty ||
                                            (_showCustomRelationshipInput &&
                                                _customRelationshipController
                                                    .text.isNotEmpty))
                                        ? widget.colors.textPrimary
                                        : widget.colors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: widget.colors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Custom relationship input
                      if (_showCustomRelationshipInput) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customRelationshipController,
                          onChanged: (value) {
                            setState(() {
                              _relationship = value;
                            });
                          },
                          decoration: InputDecoration(
                            labelText: localizations
                                .strings['typeCustomRelationship']!,
                            labelStyle:
                                TextStyle(color: widget.colors.textSecondary),
                            floatingLabelStyle:
                                TextStyle(color: widget.colors.primary),
                            hintText: localizations.isSwahili
                                ? 'Andika uhusiano wako'
                                : 'Type your relationship',
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(_kBorderRadius),
                            ),
                            filled: true,
                            fillColor: widget.colors.secondaryBackground,
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(_kBorderRadius),
                              borderSide:
                                  BorderSide(color: widget.colors.primary),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  if (!widget.isCurrentUser) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _contacts,
                      decoration: InputDecoration(
                        labelText: 'Contact (optional)',
                        labelStyle:
                            TextStyle(color: widget.colors.textSecondary),
                        floatingLabelStyle:
                            TextStyle(color: widget.colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                        ),
                        filled: true,
                        fillColor: widget.colors.secondaryBackground,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          borderSide: BorderSide(color: widget.colors.primary),
                        ),
                      ),
                      onSaved: (v) => _contacts = v,
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Yes/No selection for Head of Family
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.strings['isHead']!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: widget.colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // No button (default)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _isHead = false;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: !_isHead
                                    ? widget.colors.primary.withOpacity(0.1)
                                    : widget.colors.secondaryBackground,
                                foregroundColor: !_isHead
                                    ? widget.colors.primary
                                    : widget.colors.textSecondary,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  side: BorderSide(
                                    color: !_isHead
                                        ? widget.colors.primary
                                        : widget.colors.borderColor,
                                    width: !_isHead ? 2 : 1,
                                  ),
                                ),
                              ),
                              child: Text(
                                localizations.isSwahili ? 'Hapana' : 'No',
                                style: TextStyle(
                                  fontWeight: !_isHead
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Yes button
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _isHead = true;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _isHead
                                    ? widget.colors.primary.withOpacity(0.1)
                                    : widget.colors.secondaryBackground,
                                foregroundColor: _isHead
                                    ? widget.colors.primary
                                    : widget.colors.textSecondary,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  side: BorderSide(
                                    color: _isHead
                                        ? widget.colors.primary
                                        : widget.colors.borderColor,
                                    width: _isHead ? 2 : 1,
                                  ),
                                ),
                              ),
                              child: Text(
                                localizations.isSwahili ? 'Ndiyo' : 'Yes',
                                style: TextStyle(
                                  fontWeight: _isHead
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ACTIONS
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(_kButtonBorderRadius),
                      ),
                      side: BorderSide(color: widget.colors.borderColor),
                    ),
                    child: Text(
                      localizations.strings['cancel']!,
                      style: TextStyle(color: widget.colors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.colors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(_kButtonBorderRadius),
                      ),
                    ),
                    child: Text(
                      widget.isCurrentUser
                          ? 'Save Relationship'
                          : (widget.existingMember != null ? 'Update' : 'Save'),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Family Data Structure with User Relationship
class _UserFamilyData {
  final int? existingFamilyId;
  final String? tempFamilyId;
  final String familyName;
  final String? description;
  final List<FamilyMembersStruct> members;
  final bool isNew;
  String? userRelationship;
  bool? userIsHead;

  _UserFamilyData({
    this.existingFamilyId,
    this.tempFamilyId,
    required this.familyName,
    this.description,
    required this.members,
    required this.isNew,
    this.userRelationship,
    this.userIsHead,
  });

  Map<String, dynamic> toMap() {
    return {
      'existingFamilyId': existingFamilyId,
      'tempFamilyId': tempFamilyId,
      'familyName': familyName,
      'description': description,
      'members': members.map((m) => m.toMap()).toList(),
      'isNew': isNew,
      'userRelationship': userRelationship,
      'userIsHead': userIsHead,
    };
  }

  factory _UserFamilyData.fromMap(Map<String, dynamic> map) {
    return _UserFamilyData(
      existingFamilyId: map['existingFamilyId'],
      tempFamilyId: map['tempFamilyId'],
      familyName: map['familyName'],
      description: map['description'],
      members: (map['members'] as List)
          .map((m) => FamilyMembersStruct.fromMap(m))
          .toList(),
      isNew: map['isNew'],
      userRelationship: map['userRelationship'],
      userIsHead: map['userIsHead'],
    );
  }
}

// Session Management
class _RegistrationSession {
  static const String _keyPrefix = 'user_registration_';
  static const String _currentModuleKey = '${_keyPrefix}current_module';
  static const String _userDataKey = '${_keyPrefix}user_data';
  static const String _timestampKey = '${_keyPrefix}last_save';

  static Future<void> saveProgress({
    required String userId,
    required int currentModule,
    required Map<String, dynamic> userData,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('${_currentModuleKey}_$userId', currentModule);
      await prefs.setString('${_userDataKey}_$userId', jsonEncode(userData));
      await prefs.setString(
        '${_timestampKey}_$userId',
        DateTime.now().toIso8601String(),
      );
    } catch (_) {
      // Silently handle save error
    }
  }

  static Future<Map<String, dynamic>> loadProgress(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('${_userDataKey}_$userId');
      return data != null ? Map<String, dynamic>.from(jsonDecode(data)) : {};
    } catch (_) {
      return {};
    }
  }

  static Future<int> getCurrentModule(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('${_currentModuleKey}_$userId') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> clearProgress(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_currentModuleKey}_$userId');
      await prefs.remove('${_userDataKey}_$userId');
      await prefs.remove('${_timestampKey}_$userId');
    } catch (_) {
      // Silently handle clear error
    }
  }

  static Future<DateTime?> getLastSaveTime(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = prefs.getString('${_timestampKey}_$userId');
      return timestamp != null ? DateTime.parse(timestamp) : null;
    } catch (_) {
      return null;
    }
  }
}

// Searchable Dropdown for Single Selection
class _SearchableDropdown<T> extends StatefulWidget {
  final String label;
  final String hintText;
  final T? value;
  final List<T> items;
  final String Function(T) displayText;
  final void Function(T?) onChanged;
  final _AppColors colors;
  final _RegistrationLocalizations localizations;

  const _SearchableDropdown({
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.displayText,
    required this.onChanged,
    required this.colors,
    required this.localizations,
  });

  @override
  __SearchableDropdownState createState() => __SearchableDropdownState<T>();
}

class __SearchableDropdownState<T> extends State<_SearchableDropdown<T>> {
  late TextEditingController _searchController;
  List<T> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredItems = List.from(widget.items);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredItems = List.from(widget.items);
      });
    } else {
      setState(() {
        _filteredItems = widget.items.where((item) {
          final text = widget.displayText(item).toLowerCase();
          return text.contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  Future<void> _showSearchableDropdown() async {
    _searchController.clear();
    _filteredItems = List.from(widget.items);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: widget.colors.secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.colors.primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.label,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: widget.colors.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close,
                              color: widget.colors.textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setModalState(() {
                          _filterItems(value);
                        });
                      },
                      decoration: InputDecoration(
                        hintText: widget.localizations.strings['search'],
                        prefixIcon:
                            Icon(Icons.search, color: widget.colors.primary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setModalState(() {
                                    _filterItems('');
                                  });
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: widget.colors.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: widget.colors.primary),
                        ),
                        filled: true,
                        fillColor: widget.colors.primaryBackground,
                      ),
                    ),
                  ),

                  // Items List
                  Expanded(
                    child: _filteredItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: widget.colors.textSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  widget.localizations.isSwahili
                                      ? 'Hakuna vitu vilivyopatikana'
                                      : 'No items found',
                                  style: TextStyle(
                                    color: widget.colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: _filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];
                              final isSelected = item == widget.value;
                              final display = widget.displayText(item);

                              return ListTile(
                                title: Text(
                                  display,
                                  style: TextStyle(
                                    color: isSelected
                                        ? widget.colors.secondary
                                        : widget.colors.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                                leading: Radio<T>(
                                  value: item,
                                  groupValue: widget.value,
                                  onChanged: (value) {
                                    widget.onChanged(value);
                                    Navigator.pop(context);
                                  },
                                  activeColor: widget.colors.secondary,
                                ),
                                onTap: () {
                                  widget.onChanged(item);
                                  Navigator.pop(context);
                                },
                              );
                            },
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: widget.colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _showSearchableDropdown,
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(color: widget.colors.borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.value != null
                        ? widget.displayText(widget.value!)
                        : widget.hintText,
                    style: TextStyle(
                      color: widget.value != null
                          ? widget.colors.textPrimary
                          : widget.colors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: widget.colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Step Header with Progress
class _StepHeader extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> moduleTitles;
  final _AppColors colors;

  const _StepHeader({
    required this.currentStep,
    required this.totalSteps,
    required this.moduleTitles,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryBackground,
        borderRadius: BorderRadius.circular(_kCardBorderRadius),
        border: Border.all(color: colors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current step title and step indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Current module title
              Expanded(
                child: Text(
                  moduleTitles[currentStep],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Step indicator (e.g., "1 / 4")
              Text(
                '${currentStep + 1} / $totalSteps',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Linear progress bar
          LinearProgressIndicator(
            value: (currentStep + 1) / totalSteps,
            backgroundColor: colors.primaryBackground,
            color: colors.secondary,
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}

// Navigation Buttons Component
class _NavigationButtons extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;
  final VoidCallback onSaveExit;
  final VoidCallback onContinue;
  final bool canContinue;
  final _AppColors colors;
  final _RegistrationLocalizations localizations;

  const _NavigationButtons({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onSaveExit,
    required this.onContinue,
    required this.canContinue,
    required this.colors,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    final isFirstStep = currentStep == 0;
    final isLastStep = currentStep == totalSteps - 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.secondaryBackground,
        border: Border(
          top: BorderSide(color: colors.borderColor),
        ),
      ),
      child: Row(
        children: [
          // Back Button (Icon) - Always visible
          Container(
            height: _kNavButtonHeight,
            width: _kNavButtonHeight,
            decoration: BoxDecoration(
              color: colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kButtonBorderRadius),
              border: Border.all(color: colors.borderColor),
            ),
            child: IconButton(
              onPressed: onBack,
              icon: Icon(
                Icons.arrow_back,
                color: colors.textPrimary,
              ),
              tooltip: localizations.strings['previous']!,
            ),
          ),

          const SizedBox(width: 12),

          // Save & Exit Button (visible from step 1 onwards)
          if (!isFirstStep) ...[
            Expanded(
              child: SizedBox(
                height: _kNavButtonHeight,
                child: OutlinedButton(
                  onPressed: onSaveExit,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_kButtonBorderRadius),
                    ),
                  ),
                  child: Text(
                    localizations.strings['saveExit']!,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ] else ...[
            // Spacer on first step
            Expanded(child: Container()),
            const SizedBox(width: 12),
          ],

          // Continue/Complete Button
          Expanded(
            child: SizedBox(
              height: _kNavButtonHeight,
              child: ElevatedButton(
                onPressed: canContinue ? onContinue : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_kButtonBorderRadius),
                  ),
                ),
                child: Text(
                  isLastStep
                      ? localizations.strings['complete']!
                      : localizations.strings['next']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Main Widget
class CompleteUserRegistration extends StatefulWidget {
  const CompleteUserRegistration({
    super.key,
    this.width,
    this.height,
    required this.userId,
    this.availableUsersDetails,
    this.cellList,
    this.departmentList,
    this.groupList,
    this.educationLevels,
    this.skills,
    this.gifts,
    this.occupations,
    this.talents,
    this.gender,
    this.maritalStatus,
    this.onSave,
    this.employmentStatus,
    this.families,
    this.churchName,
    required this.onComplete,
    required this.primaryColor,
    this.secondaryColor,
    this.primaryBackgroundColor,
    this.secondaryBackgroundColor,
    required this.bucketName,
    required this.filePath,
    required this.supabasePublicKey,
    required this.supabaseUrl,
    required this.marriedStatus,
    this.hobbies,
    this.privacyEntities,
    this.privacyLevels,
    this.boarderRadius,
    this.ageGroups,
  });

  final double? width;
  final double? height;
  final String userId;
  final UsersStruct? availableUsersDetails;
  final List<CellStruct>? cellList;
  final List<DepartmentsStruct>? departmentList;
  final List<GroupsStruct>? groupList;
  final List<FormalEducationLevelStruct>? educationLevels;
  final List<SkillsStruct>? skills;
  final List<GiftsStruct>? gifts;
  final List<OccupationsStruct>? occupations;
  final List<TalentsStruct>? talents;
  final List<GenderStruct>? gender;
  final List<MaritalStatusStruct>? maritalStatus;
  final Future Function(
      UsersStruct usersData,
      List<int>? departmentsId,
      List<int>? groupsId,
      int? cellId,
      List<UserEmploymentsStruct>? userEmployments,
      List<UserCustomEmploymentsStruct>? userCustomEmployment,
      List<UserEducationStruct>? userEducation,
      List<UserCustomTalentsStruct>? userCustomTalents,
      List<UserCustomGiftsStruct>? userCustomGifts,
      UserCustomSkillsStruct? userCustomSkills,
      List<FamiliesStruct>? createdFamily,
      List<FamilyMembersStruct>? familyMembers,
      List<UserCustomHobbiesStruct>? userCustomHobbies,
      List<UserPrivacyStruct>? userPrivacySettings)? onSave;
  final List<EmploymentStatusStruct>? employmentStatus;
  final List<FamiliesStruct>? families;
  final String? churchName;
  final Future Function() onComplete;
  final Color primaryColor;
  final Color? secondaryColor;
  final Color? primaryBackgroundColor;
  final Color? secondaryBackgroundColor;
  final String bucketName;
  final String filePath;
  final String supabasePublicKey;
  final String supabaseUrl;
  final int marriedStatus;
  final List<HobbiesStruct>? hobbies;
  final List<PrivacyEntityStruct>? privacyEntities;
  final List<PrivacyLevelStruct>? privacyLevels;
  final Color? boarderRadius;
  final List<AgeGroupsStruct>? ageGroups;

  @override
  State<CompleteUserRegistration> createState() =>
      _CompleteUserRegistrationState();
}

class _CompleteUserRegistrationState extends State<CompleteUserRegistration> {
  late _AppColors _colors;
  late _RegistrationLocalizations _localizations;

  int _currentStep = 0;
  final List<bool> _completedModules = [false, false, false, false];

  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _profileBioController = TextEditingController();
  final _marriageAnniversaryController = TextEditingController();
  final _dateOfBirthController = TextEditingController();

  final _facebookController = TextEditingController();
  final _instagramController = TextEditingController();
  final _twitterController = TextEditingController();
  final _youtubeController = TextEditingController();
  final _tiktokController = TextEditingController();
  final _whatsappController = TextEditingController();

  int? _selectedGenderId;
  int? _selectedMaritalStatusId;
  int? _selectedCellId;
  List<int> _selectedDepartmentIds = [];
  List<int> _selectedGroupIds = [];

  // MULTIPLE FAMILIES SUPPORT WITH USER RELATIONSHIP
  final List<_UserFamilyData> _userFamilies = [];
  final _newFamilyNameController = TextEditingController();
  final _newFamilyDescriptionController = TextEditingController();
  bool _showCreateFamilyForm = false;

  String? _profileImageJson;

  int? _selectedEducationLevelId;
  final _institutionController = TextEditingController();
  final _fieldOfStudyController = TextEditingController();
  final _completedYearController = TextEditingController();

  List<int> _selectedOccupationIds = [];
  int? _selectedEmploymentStatusId;
  final _customEmploymentController = TextEditingController();

  List<int> _selectedSkillIds = [];
  List<String> _customSkills = [];

  List<int> _selectedGiftIds = [];
  List<String> _customGifts = [];

  List<int> _selectedTalentIds = [];
  List<String> _customTalents = [];

  List<int> _selectedHobbyIds = [];
  List<String> _customHobbies = [];

  final Map<String, int> _privacySettings = {};
  List<_PrivacyLevel> _privacyLevels = [];

  Timer? _autoSaveTimer;
  bool _isAutoSaving = false;
  bool _hasUnsavedChanges = false;
  bool _hasError = false;
  String? _errorMessage;

  String? _publicId;

  // New fields for age group
  int? _selectedAgeGroupId;

  // Validation state trackers
  bool _genderTouched = false;
  bool _maritalStatusTouched = false;
  bool _ageGroupTouched = false;
  bool _cellTouched = false;

  // Relationship options
  final List<String> _relationshipOptions = [
    'Father',
    'Mother',
    'Son',
    'Daughter',
    'Husband',
    'Wife',
    'Brother',
    'Sister',
    'Grandfather',
    'Grandmother',
    'Uncle',
    'Aunt',
    'Cousin',
    'Nephew',
    'Niece',
  ];

  // Module titles - Updated to reflect new name
  final List<String> _moduleTitles = [
    'Personal Information',
    'Church & Family',
    'Education, Skills & Work',
    'Spiritual Gifts, Talents & Hobbies',
  ];

  // Helper getters
  bool get _isFirstStep => _currentStep == 0;
  bool get _isLastStep => _currentStep == _moduleTitles.length - 1;

  // Validation Methods
  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0: // Personal Information
        return _firstNameController.text.trim().isNotEmpty &&
            _lastNameController.text.trim().isNotEmpty &&
            _selectedGenderId != null &&
            _selectedMaritalStatusId != null &&
            _selectedAgeGroupId != null;
      case 1: // Church & Family
        return _selectedCellId != null;
      case 2: // Education, Skills & Work (optional)
        return true;
      case 3: // Spiritual Gifts & Talents (optional)
        return true;
      default:
        return true;
    }
  }

  bool get _canProceedFromCurrentStep => _validateCurrentStep();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _colors = _AppColors.fromContext(
          context,
          primaryColor: widget.primaryColor,
          secondaryColor: widget.secondaryColor,
          primaryBackgroundColor: widget.primaryBackgroundColor,
          secondaryBackgroundColor: widget.secondaryBackgroundColor,
          borderColor: widget.boarderRadius,
        );
        _localizations = _RegistrationLocalizations(context);

        _initializeForm();
        _safeInitializePrivacy();
        _updateCompletedModules();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _loadSavedProgress();
          }
        });

        setState(() {});
      }
    });

    _startAutoSaveTimer();
  }

  // Navigation Methods
  void _goToPreviousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _markUnsavedChanges();
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _goToNextStep() {
    if (!_validateCurrentStep()) {
      if (_currentStep == 0) {
        if (_selectedGenderId == null) {
          _genderTouched = true;
        }
        if (_selectedMaritalStatusId == null) {
          _maritalStatusTouched = true;
        }
        if (_selectedAgeGroupId == null) {
          _ageGroupTouched = true;
        }
      } else if (_currentStep == 1) {
        if (_selectedCellId == null) {
          _cellTouched = true;
        }
      }

      setState(() {});
      _showValidationError();
      return;
    }

    if (_currentStep < _moduleTitles.length - 1) {
      setState(() {
        _currentStep++;
        _markUnsavedChanges();
      });
    } else {
      _completeRegistration();
    }
  }

  void _showValidationError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _localizations.isSwahili
              ? 'Tafadhali kamilisha sehemu zote muhimu kabla ya kuendelea'
              : 'Please complete all required fields before continuing.',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: _colors.warning,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _saveAndExit() async {
    try {
      await _saveProgressToSession();
      _showSnackBar(
        _localizations.isSwahili
            ? 'Maendeleo yamehifadhiwa'
            : 'Progress saved successfully',
        _colors.success,
      );
      Navigator.pop(context);
    } catch (_) {
      _showSnackBar(
        _localizations.strings['saveError']!,
        _colors.danger,
      );
    }
  }

  Future<void> _completeRegistration() async {
    if (!_validateCurrentStep()) {
      _showValidationError();
      return;
    }

    try {
      await _saveAllData();
      await _clearSavedProgress();
      _showCompletionDialog();
    } catch (e) {
      _showSnackBar(
        '${_localizations.strings['saveError']!}: $e',
        _colors.danger,
      );
    }
  }

  void _initializeForm() {
    final user = widget.availableUsersDetails;

    if (user == null) return;

    _publicId = user.publicId;

    _firstNameController.text = user.firstName ?? '';
    _middleNameController.text = user.middleName ?? '';
    _lastNameController.text = user.lastName ?? '';
    _emailController.text = user.email ?? '';
    _phoneController.text = user.phoneNumber ?? '';
    _addressController.text = user.address ?? '';
    _profileBioController.text = user.profileBio ?? '';
    _marriageAnniversaryController.text = user.marriageAnniversary ?? '';
    _dateOfBirthController.text = user.dateOfBirth ?? '';

    _facebookController.text = user.facebook ?? '';
    _instagramController.text = user.instagram ?? '';
    _twitterController.text = user.xTwitter ?? '';
    _youtubeController.text = user.youtube ?? '';
    _tiktokController.text = user.tiktok ?? '';
    _whatsappController.text = user.whatsapp ?? '';

    _selectedGenderId =
        (user.genderId != null && user.genderId! > 0) ? user.genderId : null;

    _selectedMaritalStatusId =
        (user.maritalStatusId != null && user.maritalStatusId! > 0)
            ? user.maritalStatusId
            : null;

    _selectedAgeGroupId = (user.ageGroupId != null && user.ageGroupId! > 0)
        ? user.ageGroupId
        : null;

    _profileImageJson = user.profileImage;
  }

  void _updateCompletedModules() {
    _completedModules[0] = _firstNameController.text.isNotEmpty &&
        _lastNameController.text.isNotEmpty &&
        _selectedGenderId != null &&
        _selectedMaritalStatusId != null &&
        _selectedAgeGroupId != null;

    _completedModules[1] = _selectedCellId != null;

    _completedModules[2] = true;
    _completedModules[3] = true;
  }

  void _markUnsavedChanges() {
    if (!_hasUnsavedChanges && mounted) {
      setState(() {
        _hasUnsavedChanges = true;
        _updateCompletedModules();
      });
    }
  }

  void _safeInitializePrivacy() {
    if (widget.privacyLevels == null || widget.privacyLevels!.isEmpty) return;

    _privacyLevels = (widget.privacyLevels ?? []).map((level) {
      return _PrivacyLevel.fromStruct(level, _localizations);
    }).toList();

    final defaultLevelId =
        _privacyLevels.isNotEmpty ? _privacyLevels.first.id : 1;
    _privacySettings['marital'] = defaultLevelId;
    _privacySettings['education'] = defaultLevelId;
    _privacySettings['employment'] = defaultLevelId;
  }

  Future<void> _loadSavedProgress() async {
    try {
      final savedData = await _RegistrationSession.loadProgress(widget.userId);
      if (savedData.isNotEmpty) {
        final savedModule =
            await _RegistrationSession.getCurrentModule(widget.userId);
        final lastSave =
            await _RegistrationSession.getLastSaveTime(widget.userId);

        if (lastSave != null &&
            DateTime.now().difference(lastSave).inHours < 24) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showResumeDialog(savedData, savedModule);
            }
          });
        }
      }
    } catch (_) {
      // Silently handle load error
    }
  }

  void _showResumeDialog(Map<String, dynamic> savedData, int savedModule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kCardBorderRadius),
        ),
        title: Text(_localizations.strings['continueRegistration']!),
        content: Text(_localizations.strings['unsavedProgress']!),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearSavedProgress();
            },
            child: Text(
              _localizations.strings['startOver']!,
              style: TextStyle(color: _colors.primary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _restoreProgress(savedData, savedModule);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.primary,
            ),
            child: Text(_localizations.strings['continue']!),
          ),
        ],
      ),
    );
  }

  void _restoreProgress(Map<String, dynamic> savedData, int savedModule) {
    setState(() {
      _currentStep = savedModule;

      _firstNameController.text = savedData['firstName'] ?? '';
      _middleNameController.text = savedData['middleName'] ?? '';
      _lastNameController.text = savedData['lastName'] ?? '';
      _emailController.text = savedData['email'] ?? '';
      _phoneController.text = savedData['phone'] ?? '';
      _addressController.text = savedData['address'] ?? '';
      _profileBioController.text = savedData['profileBio'] ?? '';
      _marriageAnniversaryController.text =
          savedData['marriageAnniversary'] ?? '';
      _dateOfBirthController.text = savedData['dateOfBirth'] ?? '';

      _facebookController.text = savedData['facebook'] ?? '';
      _instagramController.text = savedData['instagram'] ?? '';
      _twitterController.text = savedData['twitter'] ?? '';
      _youtubeController.text = savedData['youtube'] ?? '';
      _tiktokController.text = savedData['tiktok'] ?? '';
      _whatsappController.text = savedData['whatsapp'] ?? '';

      _newFamilyNameController.text = savedData['newFamilyName'] ?? '';
      _newFamilyDescriptionController.text =
          savedData['newFamilyDescription'] ?? '';
      _institutionController.text = savedData['institution'] ?? '';
      _fieldOfStudyController.text = savedData['fieldOfStudy'] ?? '';
      _completedYearController.text = savedData['completedYear'] ?? '';
      _customEmploymentController.text = savedData['customEmployment'] ?? '';

      if (savedData['customSkills'] is List) {
        _customSkills = List<String>.from(savedData['customSkills']);
      }
      if (savedData['customGifts'] is List) {
        _customGifts = List<String>.from(savedData['customGifts']);
      }
      if (savedData['customTalents'] is List) {
        _customTalents = List<String>.from(savedData['customTalents']);
      }
      if (savedData['customHobbies'] is List) {
        _customHobbies = List<String>.from(savedData['customHobbies']);
      }

      _selectedGenderId = savedData['genderId'];
      _selectedMaritalStatusId = savedData['maritalStatusId'];
      _selectedAgeGroupId = savedData['ageGroupId'];
      _selectedCellId = savedData['cellId'];
      _selectedEducationLevelId = savedData['educationLevelId'];
      _selectedEmploymentStatusId = savedData['employmentStatusId'];

      if (savedData['departmentIds'] is List) {
        _selectedDepartmentIds = List<int>.from(savedData['departmentIds']);
      }
      if (savedData['groupIds'] is List) {
        _selectedGroupIds = List<int>.from(savedData['groupIds']);
      }
      if (savedData['occupationIds'] is List) {
        _selectedOccupationIds = List<int>.from(savedData['occupationIds']);
      }
      if (savedData['hobbyIds'] is List) {
        _selectedHobbyIds = List<int>.from(savedData['hobbyIds']);
      }
      if (savedData['skillIds'] is List) {
        _selectedSkillIds = List<int>.from(savedData['skillIds']);
      }
      if (savedData['giftIds'] is List) {
        _selectedGiftIds = List<int>.from(savedData['giftIds']);
      }
      if (savedData['talentIds'] is List) {
        _selectedTalentIds = List<int>.from(savedData['talentIds']);
      }

      if (savedData['completedModules'] is List) {
        for (int i = 0; i < savedData['completedModules'].length; i++) {
          if (i < _completedModules.length) {
            _completedModules[i] = savedData['completedModules'][i] ?? false;
          }
        }
      }

      _showCreateFamilyForm = savedData['showCreateFamilyForm'] ?? false;
      _profileImageJson = savedData['profileImage'];

      if (savedData['privacySettings'] is Map) {
        final savedPrivacy =
            Map<String, int>.from(savedData['privacySettings']);
        _privacySettings.addAll(savedPrivacy);
      }

      if (savedData['publicId'] != null) {
        _publicId = savedData['publicId'];
      }
    });
  }

  void _startAutoSaveTimer() {
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_hasUnsavedChanges && mounted) {
        _autoSave();
      }
    });
  }

  Future<void> _autoSave() async {
    if (_isAutoSaving || !mounted) return;

    setState(() {
      _isAutoSaving = true;
    });

    try {
      final userData = _collectCurrentData();
      await _RegistrationSession.saveProgress(
        userId: widget.userId,
        currentModule: _currentStep,
        userData: userData,
      );

      setState(() {
        _hasUnsavedChanges = false;
      });
    } catch (_) {
      // Silently handle auto-save error
    } finally {
      if (mounted) {
        setState(() {
          _isAutoSaving = false;
        });
      }
    }
  }

  Map<String, dynamic> _collectCurrentData() {
    return {
      'firstName': _firstNameController.text,
      'middleName': _middleNameController.text,
      'lastName': _lastNameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'address': _addressController.text,
      'profileBio': _profileBioController.text,
      'marriageAnniversary': _marriageAnniversaryController.text,
      'dateOfBirth': _dateOfBirthController.text,
      'facebook': _facebookController.text,
      'instagram': _instagramController.text,
      'twitter': _twitterController.text,
      'youtube': _youtubeController.text,
      'tiktok': _tiktokController.text,
      'whatsapp': _whatsappController.text,
      'newFamilyName': _newFamilyNameController.text,
      'newFamilyDescription': _newFamilyDescriptionController.text,
      'institution': _institutionController.text,
      'fieldOfStudy': _fieldOfStudyController.text,
      'completedYear': _completedYearController.text,
      'customEmployment': _customEmploymentController.text,
      'customSkills': _customSkills,
      'customGifts': _customGifts,
      'customTalents': _customTalents,
      'customHobbies': _customHobbies,
      'genderId': _selectedGenderId,
      'maritalStatusId': _selectedMaritalStatusId,
      'ageGroupId': _selectedAgeGroupId,
      'cellId': _selectedCellId,
      'educationLevelId': _selectedEducationLevelId,
      'employmentStatusId': _selectedEmploymentStatusId,
      'departmentIds': _selectedDepartmentIds,
      'groupIds': _selectedGroupIds,
      'occupationIds': _selectedOccupationIds,
      'hobbyIds': _selectedHobbyIds,
      'skillIds': _selectedSkillIds,
      'giftIds': _selectedGiftIds,
      'talentIds': _selectedTalentIds,
      'showCreateFamilyForm': _showCreateFamilyForm,
      'userFamilies': _userFamilies.map((f) => f.toMap()).toList(),
      'profileImage': _profileImageJson,
      'completedModules': _completedModules,
      'privacySettings': _privacySettings,
      'lastUpdated': DateTime.now().toIso8601String(),
      'publicId': _publicId,
    };
  }

  Future<void> _clearSavedProgress() async {
    await _RegistrationSession.clearProgress(widget.userId);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _disposeControllers();
    if (_hasUnsavedChanges) {
      _autoSave();
    }
    super.dispose();
  }

  void _disposeControllers() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _profileBioController.dispose();
    _marriageAnniversaryController.dispose();
    _dateOfBirthController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _twitterController.dispose();
    _youtubeController.dispose();
    _tiktokController.dispose();
    _whatsappController.dispose();
    _newFamilyNameController.dispose();
    _newFamilyDescriptionController.dispose();
    _institutionController.dispose();
    _fieldOfStudyController.dispose();
    _completedYearController.dispose();
    _customEmploymentController.dispose();
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          width: double.infinity,
          child: Text(
            message,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(0),
            topRight: Radius.circular(0),
          ),
        ),
        margin: EdgeInsets.zero,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Generate temp ID for new family
  String _generateTempFamilyId(String familyName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final nameHash = familyName.hashCode.abs();
    return 'temp_${widget.userId}_${nameHash}_$timestamp';
  }

  void _showCreateFamilyBottomSheet() {
    _newFamilyNameController.clear();
    _newFamilyDescriptionController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _colors.secondaryBackground,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Create New Family',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _colors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _colors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  _localizations.strings['createFamilyDesc']!,
                  style: TextStyle(color: _colors.textSecondary),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _newFamilyNameController,
                  decoration: InputDecoration(
                    labelText:
                        '${_localizations.strings['familyName']!} (${_localizations.strings['mandatory']!})',
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _newFamilyDescriptionController,
                  decoration: InputDecoration(
                    labelText: _localizations.strings['familyDescription'] ??
                        'Description',
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                  maxLines: 2,
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(_kButtonBorderRadius),
                          ),
                          side: BorderSide(color: _colors.borderColor),
                        ),
                        child: Text(
                          _localizations.strings['cancel']!,
                          style: TextStyle(color: _colors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_newFamilyNameController.text.isEmpty) return;
                          _addNewFamily();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _colors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(_kButtonBorderRadius),
                          ),
                        ),
                        child: Text(
                          _localizations.strings['saveFamily']!,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addNewFamily() {
    if (_newFamilyNameController.text.isEmpty) return;

    final tempFamilyId = _generateTempFamilyId(_newFamilyNameController.text);

    final newFamily = _UserFamilyData(
      existingFamilyId: null,
      tempFamilyId: tempFamilyId,
      familyName: _newFamilyNameController.text,
      description: _newFamilyDescriptionController.text.isNotEmpty
          ? _newFamilyDescriptionController.text
          : null,
      members: [],
      isNew: true,
    );

    setState(() {
      _userFamilies.add(newFamily);
      _newFamilyNameController.clear();
      _newFamilyDescriptionController.clear();
      _markUnsavedChanges();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openCurrentUserRelationshipForm(_userFamilies.length - 1);
    });

    _showSnackBar(
      _localizations.isSwahili ? 'New family added' : 'New family added',
      _colors.success,
    );
  }

  void _addExistingFamily(int familyId) {
    final existingFamily = widget.families?.firstWhere(
      (f) => f.id == familyId,
      orElse: () => FamiliesStruct(),
    );

    if (existingFamily != null && existingFamily.name != null) {
      final alreadyAdded = _userFamilies.any(
        (f) => f.existingFamilyId == familyId,
      );

      if (alreadyAdded) {
        _showSnackBar(
          _localizations.isSwahili
              ? 'This family is already added'
              : 'This family is already added',
          _colors.warning,
        );
        return;
      }

      final newFamily = _UserFamilyData(
        existingFamilyId: familyId,
        tempFamilyId: null,
        familyName: existingFamily.name!,
        description: existingFamily.description,
        members: [],
        isNew: false,
      );

      setState(() {
        _userFamilies.add(newFamily);
        _markUnsavedChanges();
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openCurrentUserRelationshipForm(_userFamilies.length - 1);
      });

      _showSnackBar(
        _localizations.isSwahili ? 'Family added' : 'Family added',
        _colors.success,
      );
    }
  }

  void _openCurrentUserRelationshipForm(int familyIndex) {
    final family = _userFamilies[familyIndex];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _FamilyMemberForm(
          familyId: family.existingFamilyId,
          tempFamilyId: family.tempFamilyId ?? '',
          onSave: (member) {
            setState(() {
              _userFamilies[familyIndex].userRelationship = member.relationship;
              _userFamilies[familyIndex].userIsHead = member.isHead;
              _markUnsavedChanges();
            });
            Navigator.pop(context);
          },
          onCancel: () {
            Navigator.pop(context);
            // FIX 1: Remove family if user cancels without setting relationship
            setState(() {
              _userFamilies.removeAt(familyIndex);
              _markUnsavedChanges();
            });
          },
          colors: _colors,
          isExistingFamily: !family.isNew,
          familyName: family.familyName,
          bucketName: widget.bucketName,
          filePath: widget.filePath,
          supabaseUrl: widget.supabaseUrl,
          supabaseKey: widget.supabasePublicKey,
          isCurrentUser: true,
          relationshipOptions: _relationshipOptions,
          churchName: widget.churchName,
        );
      },
    );
  }

  void _editCurrentUserRelationship(int familyIndex) {
    final family = _userFamilies[familyIndex];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _FamilyMemberForm(
          familyId: family.existingFamilyId,
          tempFamilyId: family.tempFamilyId ?? '',
          onSave: (member) {
            setState(() {
              _userFamilies[familyIndex].userRelationship = member.relationship;
              _userFamilies[familyIndex].userIsHead = member.isHead;
              _markUnsavedChanges();
            });
            Navigator.pop(context);
          },
          onCancel: () {
            Navigator.pop(context);
          },
          colors: _colors,
          isExistingFamily: !family.isNew,
          familyName: family.familyName,
          existingMember: FamilyMembersStruct(
            relationship: family.userRelationship,
            isHead: family.userIsHead,
          ),
          bucketName: widget.bucketName,
          filePath: widget.filePath,
          supabaseUrl: widget.supabaseUrl,
          supabaseKey: widget.supabasePublicKey,
          isCurrentUser: true,
          relationshipOptions: _relationshipOptions,
          churchName: widget.churchName,
        );
      },
    );
  }

  void _removeFamily(int index) {
    final family = _userFamilies[index];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kCardBorderRadius),
        ),
        title: Text(_localizations.strings['deleteConfirmation']!),
        content: Text(
          _localizations.isSwahili
              ? 'Are you sure you want to remove family "${family.familyName}" from your profile?'
              : 'Are you sure you want to remove family "${family.familyName}" from your profile?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              _localizations.strings['cancel']!,
              style: TextStyle(color: _colors.primary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _userFamilies.removeAt(index);
                _markUnsavedChanges();
              });
              Navigator.pop(context);
              _showSnackBar(
                _localizations.strings['familyDeleted']!,
                _colors.success,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.danger,
            ),
            child: Text(_localizations.strings['delete']!),
          ),
        ],
      ),
    );
  }

  void _openAddFamilyMemberForm(int familyIndex) {
    final family = _userFamilies[familyIndex];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _FamilyMemberForm(
          familyId: family.existingFamilyId,
          tempFamilyId: family.tempFamilyId ?? '',
          onSave: (member) {
            setState(() {
              _userFamilies[familyIndex].members.add(member);
              _markUnsavedChanges();
            });
            Navigator.pop(context);
          },
          onCancel: () {
            Navigator.pop(context);
          },
          colors: _colors,
          isExistingFamily: !family.isNew,
          familyName: family.familyName,
          bucketName: widget.bucketName,
          filePath: widget.filePath,
          supabaseUrl: widget.supabaseUrl,
          supabaseKey: widget.supabasePublicKey,
          relationshipOptions: _relationshipOptions,
          churchName: widget.churchName,
        );
      },
    );
  }

  void _openEditFamilyMemberForm(int familyIndex, int memberIndex) {
    final family = _userFamilies[familyIndex];
    final member = family.members[memberIndex];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _FamilyMemberForm(
          familyId: family.existingFamilyId,
          tempFamilyId: family.tempFamilyId ?? '',
          onUpdate: (updatedMember) {
            setState(() {
              _userFamilies[familyIndex].members[memberIndex] = updatedMember;
              _markUnsavedChanges();
            });
            Navigator.pop(context);
          },
          onCancel: () {
            Navigator.pop(context);
          },
          colors: _colors,
          isExistingFamily: !family.isNew,
          familyName: family.familyName,
          existingMember: member,
          bucketName: widget.bucketName,
          filePath: widget.filePath,
          supabaseUrl: widget.supabaseUrl,
          supabaseKey: widget.supabasePublicKey,
          relationshipOptions: _relationshipOptions,
          churchName: widget.churchName,
        );
      },
    );
  }

  void _deleteFamilyMember(int familyIndex, int memberIndex) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kCardBorderRadius),
        ),
        title: Text(_localizations.strings['deleteConfirmation']!),
        content: Text(_localizations.isSwahili
            ? 'Are you sure you want to delete this family member?'
            : 'Are you sure you want to delete this family member?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              _localizations.strings['cancel']!,
              style: TextStyle(color: _colors.primary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _userFamilies[familyIndex].members.removeAt(memberIndex);
                _markUnsavedChanges();
              });
              Navigator.pop(context);
              _showSnackBar(
                _localizations.strings['memberDeleted']!,
                _colors.success,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.danger,
            ),
            child: Text(_localizations.strings['delete']!),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _colors.secondaryBackground,
          borderRadius: BorderRadius.circular(_kCardBorderRadius),
          border: Border.all(color: _colors.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child);
  }

  Widget _buildCellSelection() {
    final selectedCell = _selectedCellId != null && widget.cellList != null
        ? widget.cellList!.firstWhere(
            (c) => c.id == _selectedCellId,
            orElse: () => CellStruct(),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_localizations.strings['selectCell']!} (${_localizations.strings['mandatory']!})',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            setState(() {
              _cellTouched = true;
            });
            if (widget.cellList != null && widget.cellList!.isNotEmpty) {
              _SelectionBottomSheet.show(
                context: context,
                title: _localizations.strings['selectCell']!,
                items: widget.cellList!,
                selectedIds: _selectedCellId != null ? [_selectedCellId!] : [],
                displayText: resolveDisplayText,
                onSelectionChanged: (ids) {
                  setState(() {
                    _selectedCellId = ids.isNotEmpty ? ids.first : null;
                    _markUnsavedChanges();
                  });
                },
                colors: _colors,
                localizations: _localizations,
                multiSelect: false,
                searchable: true,
              );
            }
          },
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(
                color: (_selectedCellId == null && _cellTouched)
                    ? _colors.danger
                    : _colors.borderColor,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedCell != null
                        ? resolveDisplayText(selectedCell)
                        : _localizations.strings['tapToSelect']!,
                    style: TextStyle(
                      color: (_selectedCellId == null && _cellTouched)
                          ? _colors.danger
                          : selectedCell != null
                              ? _colors.textPrimary
                              : _colors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: _colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (_selectedCellId == null && _cellTouched) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              _localizations.strings['selectCellRequired']!,
              style: TextStyle(
                color: _colors.danger,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEducationLevelSelection() {
    final selectedLevel =
        _selectedEducationLevelId != null && widget.educationLevels != null
            ? widget.educationLevels!.firstWhere(
                (e) => e.id == _selectedEducationLevelId,
                orElse: () => FormalEducationLevelStruct(),
              )
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Highest Education Level',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            _showEducationLevelSelector();
          },
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(color: _colors.borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedLevel != null
                        ? _localizations.translateDatabaseContent(
                            selectedLevel.educationLevel ?? '')
                        : 'Highest Education Level',
                    style: TextStyle(
                      color: selectedLevel != null
                          ? _colors.textPrimary
                          : _colors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: _colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showEducationLevelSelector() {
    if (widget.educationLevels == null || widget.educationLevels!.isEmpty) {
      return;
    }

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
            color: _colors.secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _colors.primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Highest Education Level',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _colors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: widget.educationLevels!.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: _colors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _localizations.isSwahili
                                  ? 'Hakuna viwango vya elimu vilivyopatikana'
                                  : 'No education levels available',
                              style: TextStyle(
                                color: _colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: widget.educationLevels!.length,
                        itemBuilder: (context, index) {
                          final level = widget.educationLevels![index];
                          final isSelected =
                              _selectedEducationLevelId == level.id;
                          final display =
                              _localizations.translateDatabaseContent(
                                  level.educationLevel ?? '');

                          return ListTile(
                            title: Text(
                              display,
                              style: TextStyle(
                                color: isSelected
                                    ? _colors.secondary
                                    : _colors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            leading: Radio<int?>(
                              value: level.id,
                              groupValue: _selectedEducationLevelId,
                              onChanged: (value) {
                                setState(() {
                                  _selectedEducationLevelId = value;
                                  _markUnsavedChanges();
                                });
                                Navigator.pop(context);
                              },
                              activeColor: _colors.secondary,
                            ),
                            onTap: () {
                              setState(() {
                                _selectedEducationLevelId = level.id;
                                _markUnsavedChanges();
                              });
                              Navigator.pop(context);
                            },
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

  Widget _buildEmploymentStatusSelection() {
    final selectedStatus =
        _selectedEmploymentStatusId != null && widget.employmentStatus != null
            ? widget.employmentStatus!.firstWhere(
                (e) => e.id == _selectedEmploymentStatusId,
                orElse: () => EmploymentStatusStruct(),
              )
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Employment Status',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            _showEmploymentStatusSelector();
          },
          borderRadius: BorderRadius.circular(_kBorderRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _colors.secondaryBackground,
              borderRadius: BorderRadius.circular(_kBorderRadius),
              border: Border.all(color: _colors.borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedStatus != null
                        ? _localizations.translateDatabaseContent(
                            selectedStatus.statusName ?? '')
                        : 'Employment Status',
                    style: TextStyle(
                      color: selectedStatus != null
                          ? _colors.textPrimary
                          : _colors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: _colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showEmploymentStatusSelector() {
    if (widget.employmentStatus == null || widget.employmentStatus!.isEmpty) {
      return;
    }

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
            color: _colors.secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _colors.primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Employment Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _colors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: widget.employmentStatus!.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: _colors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _localizations.isSwahili
                                  ? 'Hakuna hali za ajira zilizopatikana'
                                  : 'No employment status options available',
                              style: TextStyle(
                                color: _colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: widget.employmentStatus!.length,
                        itemBuilder: (context, index) {
                          final status = widget.employmentStatus![index];
                          final isSelected =
                              _selectedEmploymentStatusId == status.id;
                          final display =
                              _localizations.translateDatabaseContent(
                                  status.statusName ?? '');

                          return ListTile(
                            title: Text(
                              display,
                              style: TextStyle(
                                color: isSelected
                                    ? _colors.secondary
                                    : _colors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            leading: Radio<int?>(
                              value: status.id,
                              groupValue: _selectedEmploymentStatusId,
                              onChanged: (value) {
                                setState(() {
                                  _selectedEmploymentStatusId = value;
                                  _markUnsavedChanges();
                                });
                                Navigator.pop(context);
                              },
                              activeColor: _colors.secondary,
                            ),
                            onTap: () {
                              setState(() {
                                _selectedEmploymentStatusId = status.id;
                                _markUnsavedChanges();
                              });
                              Navigator.pop(context);
                            },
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

  Widget _buildGenderSelection() {
    return _SimpleDropdown(
      label: _localizations.strings['gender']!,
      hintText: _localizations.strings['tapToSelect']!,
      items: widget.gender ?? [],
      selectedId: _selectedGenderId,
      displayText: (gender) => _localizations
          .translateDatabaseContent((gender as GenderStruct).name ?? ''),
      onChanged: (id) {
        setState(() {
          _selectedGenderId = id;
          _genderTouched = true;
          _markUnsavedChanges();
        });
      },
      onTap: () {
        setState(() {
          _genderTouched = true;
        });
      },
      colors: _colors,
      localizations: _localizations,
      isRequired: true,
      errorText: _localizations.strings['requiredField'],
      isTouched: _genderTouched,
    );
  }

  Widget _buildMaritalStatusSelection() {
    return _SimpleDropdown(
      hintText: _localizations.strings['tapToSelect']!,
      items: widget.maritalStatus ?? [],
      selectedId: _selectedMaritalStatusId,
      displayText: (status) => _localizations.translateDatabaseContent(
          (status as MaritalStatusStruct).statusName ?? ''),
      onChanged: (id) {
        setState(() {
          _selectedMaritalStatusId = id;
          _maritalStatusTouched = true;
          _markUnsavedChanges();
        });
      },
      onTap: () {
        setState(() {
          _maritalStatusTouched = true;
        });
      },
      colors: _colors,
      localizations: _localizations,
      isRequired: true,
      errorText: _localizations.strings['requiredField'],
      isTouched: _maritalStatusTouched,
    );
  }

  Widget _buildAgeGroupSelection() {
    return _SimpleDropdown(
      label:
          '${_localizations.strings['ageGroup']!} (${_localizations.strings['mandatory']!})',
      hintText: _localizations.strings['tapToSelect']!,
      items: widget.ageGroups ?? [],
      selectedId: _selectedAgeGroupId,
      displayText: (ageGroup) {
        if (ageGroup is AgeGroupsStruct) {
          final groupName =
              _localizations.translateDatabaseContent(ageGroup.groupName ?? '');
          final ageRange = ageGroup.ageRange ?? '';

          if (groupName.isNotEmpty && ageRange.isNotEmpty) {
            return '$groupName ($ageRange)';
          } else if (groupName.isNotEmpty) {
            return groupName;
          } else if (ageRange.isNotEmpty) {
            return ageRange;
          }
          return '';
        }
        return _localizations.translateDatabaseContent(
            (ageGroup as AgeGroupsStruct).groupName ?? '');
      },
      onChanged: (id) {
        setState(() {
          _selectedAgeGroupId = id;
          _ageGroupTouched = true;
          _markUnsavedChanges();
        });
      },
      onTap: () {
        setState(() {
          _ageGroupTouched = true;
        });
      },
      colors: _colors,
      localizations: _localizations,
      isRequired: true,
      errorText: _localizations.strings['requiredField'],
      isTouched: _ageGroupTouched,
    );
  }

  Widget _buildFamilySelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_localizations.strings['familyInfo']!} (${_localizations.strings['optional']!})',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _localizations.strings['familyInfoDesc']!,
          style: TextStyle(
            fontSize: 12,
            color: _colors.textSecondary,
          ),
        ),
        const SizedBox(height: _kFieldGap),

        // Add Family Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (widget.families != null && widget.families!.isNotEmpty) {
                    _SelectionBottomSheet.show(
                      context: context,
                      title: _localizations.strings['selectFamily']!,
                      items: widget.families!,
                      selectedIds: [],
                      displayText: (family) =>
                          (family as FamiliesStruct).name ?? '',
                      onSelectionChanged: (ids) {
                        if (ids.isNotEmpty) {
                          _addExistingFamily(ids.first);
                        }
                      },
                      colors: _colors,
                      localizations: _localizations,
                      multiSelect: false,
                      searchable: true,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colors.secondaryBackground,
                  foregroundColor: _colors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_kBorderRadius),
                    side: BorderSide(color: _colors.primary, width: 1.5),
                  ),
                  elevation: 2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.group, size: 24, color: _colors.primary),
                    const SizedBox(height: 8),
                    Text(
                      _localizations.strings['selectFamily']!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _showCreateFamilyBottomSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colors.secondaryBackground,
                  foregroundColor: _colors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_kBorderRadius),
                    side: BorderSide(color: _colors.primary, width: 1.5),
                  ),
                  elevation: 2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_circle_outline,
                        size: 24, color: _colors.primary),
                    const SizedBox(height: 8),
                    Text(
                      _localizations.strings['createNewFamily']!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Display Added Families
        if (_userFamilies.isNotEmpty) ...[
          const SizedBox(
              height:
                  _kSectionGap), // FIX 3: Changed from 12 to _kSectionGap for consistent spacing
          Text(
            _localizations.isSwahili ? 'Added Families' : 'Added Families',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ..._userFamilies.asMap().entries.map((entry) {
            final index = entry.key;
            final family = entry.value;
            return _buildFamilyCard(family, index);
          }).toList(),
        ],
      ],
    );
  }

  Widget _buildFamilyCard(_UserFamilyData family, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _colors.secondaryBackground,
        borderRadius: BorderRadius.circular(_kCardBorderRadius),
        border: Border.all(color: _colors.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      family.familyName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _colors.textPrimary,
                      ),
                    ),
                    if (family.description != null &&
                        family.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          family.description!,
                          style: TextStyle(
                            fontSize: 12,
                            color: _colors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  if (family.isNew)
                    Chip(
                      label: Text(
                        _localizations.isSwahili ? 'New' : 'New',
                        style: const TextStyle(fontSize: 10),
                      ),
                      backgroundColor: _colors.primary.withOpacity(0.1),
                      side: BorderSide(color: _colors.primary),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                    ),
                  IconButton(
                    icon: Icon(Icons.delete, color: _colors.danger, size: 20),
                    onPressed: () => _removeFamily(index),
                  ),
                ],
              ),
            ],
          ),

          // Current User's Relationship to Family
          if (family.userRelationship != null || family.userIsHead != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _colors.primaryBackground,
                borderRadius: BorderRadius.circular(_kBorderRadius),
                border: Border.all(color: _colors.borderColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.person, size: 16, color: _colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _localizations.isSwahili
                              ? 'Your Relationship: ${family.userRelationship ?? "Not set yet"}'
                              : 'Your Relationship: ${family.userRelationship ?? "Not set yet"}',
                          style: TextStyle(
                            fontSize: 12,
                            color: _colors.textPrimary,
                          ),
                        ),
                        if (family.userIsHead == true)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _localizations.isSwahili
                                  ? 'Head of Family'
                                  : 'Head of Family',
                              style: TextStyle(
                                fontSize: 11,
                                color: _colors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, size: 16, color: _colors.primary),
                    onPressed: () => _editCurrentUserRelationship(index),
                  ),
                ],
              ),
            ),
          ],

          // Family Members
          if (family.members.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              _localizations.strings['familyMembers']!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...family.members.asMap().entries.map((memberEntry) {
              final memberIndex = memberEntry.key;
              final member = memberEntry.value;
              return _buildFamilyMemberItem(member, index, memberIndex);
            }).toList(),
          ],

          // Add Family Member Button
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 14, color: _colors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _localizations.strings['addFamilyMemberDesc']!,
                      style: TextStyle(
                        fontSize: 10,
                        color: _colors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add, size: 16),
                label: Text(_localizations.strings['addFamilyMember']!),
                onPressed: () => _openAddFamilyMemberForm(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyMemberItem(
      FamilyMembersStruct member, int familyIndex, int memberIndex) {
    Map<String, dynamic>? imageJson;
    String? imageUrl;

    if (member.image != null && member.image!.isNotEmpty) {
      try {
        imageJson = jsonDecode(member.image!);
        imageUrl = imageJson?['image_url'];
      } catch (_) {
        imageUrl = member.image;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _colors.primaryBackground,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        border: Border.all(color: _colors.borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
            child: imageUrl == null ? const Icon(Icons.person, size: 16) : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName ?? '',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  member.relationship ?? '',
                  style: TextStyle(
                    color: _colors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (member.contacts != null && member.contacts!.isNotEmpty)
                  Text(
                    member.contacts!,
                    style: TextStyle(
                      fontSize: 11,
                      color: _colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (member.isHead)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  _localizations.isSwahili ? 'Head' : 'Head',
                  style: const TextStyle(fontSize: 10),
                ),
                backgroundColor: _colors.primary.withOpacity(0.1),
                side: BorderSide(color: _colors.primary),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
            ),
          IconButton(
            icon: Icon(Icons.edit, color: _colors.primary, size: 18),
            onPressed: () =>
                _openEditFamilyMemberForm(familyIndex, memberIndex),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: _colors.danger, size: 18),
            onPressed: () => _deleteFamilyMember(familyIndex, memberIndex),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentsSelection() {
    return _StructuredSelectorField(
      sectionTitle: _localizations.strings['departments']!,
      items: widget.departmentList ?? [],
      selectedIds: _selectedDepartmentIds,
      displayText: resolveDisplayText,
      onSelectionChanged: (ids) {
        setState(() {
          _selectedDepartmentIds = ids;
          _markUnsavedChanges();
        });
      },
      colors: _colors,
      localizations: _localizations,
      customItems: const [],
      onCustomItemsChanged: (_) {},
      itemName: _localizations.isSwahili ? 'department' : 'department',
      hintText: _localizations.strings['tapToSelect']!,
      showCustomSection: false,
      showOptional: false,
    );
  }

  Widget _buildGroupsSelection() {
    return _StructuredSelectorField(
      sectionTitle: _localizations.strings['groups']!,
      items: widget.groupList ?? [],
      selectedIds: _selectedGroupIds,
      displayText: resolveDisplayText,
      onSelectionChanged: (ids) {
        setState(() {
          _selectedGroupIds = ids;
          _markUnsavedChanges();
        });
      },
      colors: _colors,
      localizations: _localizations,
      customItems: const [],
      onCustomItemsChanged: (_) {},
      itemName: _localizations.isSwahili ? 'group' : 'group',
      hintText: _localizations.strings['tapToSelect']!,
      showCustomSection: false,
      showOptional: false,
    );
  }

  Widget _buildSkillsSelection() {
    return _StructuredSelectorField(
      sectionTitle: _localizations.strings['skills']!,
      items: widget.skills ?? [],
      selectedIds: _selectedSkillIds,
      displayText: resolveDisplayText,
      onSelectionChanged: (ids) {
        setState(() {
          _selectedSkillIds = ids;
          _markUnsavedChanges();
        });
      },
      colors: _colors,
      localizations: _localizations,
      customItems: _customSkills,
      onCustomItemsChanged: (items) {
        setState(() {
          _customSkills = items;
          _markUnsavedChanges();
        });
      },
      itemName: _localizations.isSwahili ? 'skill' : 'skill',
      hintText: _localizations.strings['tapToSelect']!,
      showTitle: true,
      showOptional: false,
    );
  }

  Widget _buildGiftsSelection() {
    return _StructuredSelectorField(
      sectionTitle: _localizations.strings['spiritualGifts']!,
      items: widget.gifts ?? [],
      selectedIds: _selectedGiftIds,
      displayText: resolveDisplayText,
      onSelectionChanged: (ids) {
        setState(() {
          _selectedGiftIds = ids;
          _markUnsavedChanges();
        });
      },
      colors: _colors,
      localizations: _localizations,
      customItems: _customGifts,
      onCustomItemsChanged: (items) {
        setState(() {
          _customGifts = items;
          _markUnsavedChanges();
        });
      },
      itemName: _localizations.isSwahili ? 'gift' : 'gift',
      hintText: _localizations.strings['tapToSelect']!,
      showOptional: false,
    );
  }

  Widget _buildTalentsSelection() {
    return _StructuredSelectorField(
      sectionTitle: _localizations.strings['talentsAbilities']!,
      items: widget.talents ?? [],
      selectedIds: _selectedTalentIds,
      displayText: resolveDisplayText,
      onSelectionChanged: (ids) {
        setState(() {
          _selectedTalentIds = ids;
          _markUnsavedChanges();
        });
      },
      colors: _colors,
      localizations: _localizations,
      customItems: _customTalents,
      onCustomItemsChanged: (items) {
        setState(() {
          _customTalents = items;
          _markUnsavedChanges();
        });
      },
      itemName: _localizations.isSwahili ? 'talent' : 'talent',
      hintText: _localizations.strings['tapToSelect']!,
      showOptional: false,
    );
  }

  Widget _buildHobbiesSelection() {
    return _StructuredSelectorField(
      sectionTitle: _localizations.strings['hobbies']!,
      items: widget.hobbies ?? [],
      selectedIds: _selectedHobbyIds,
      displayText: resolveDisplayText,
      onSelectionChanged: (ids) {
        setState(() {
          _selectedHobbyIds = ids;
          _markUnsavedChanges();
        });
      },
      colors: _colors,
      localizations: _localizations,
      customItems: _customHobbies,
      onCustomItemsChanged: (items) {
        setState(() {
          _customHobbies = items;
          _markUnsavedChanges();
        });
      },
      itemName: _localizations.isSwahili ? 'hobby' : 'hobby',
      hintText: _localizations.strings['tapToSelect']!,
      showOptional: false,
    );
  }

  Widget _buildOccupationsSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Occupation',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        _OccupationSelectorField(
          items: widget.occupations ?? [],
          selectedIds: _selectedOccupationIds,
          displayText: resolveDisplayText,
          onSelectionChanged: (ids) {
            setState(() {
              _selectedOccupationIds = ids;
              _markUnsavedChanges();
            });
          },
          colors: _colors,
          localizations: _localizations,
          customItem: _customEmploymentController.text.isNotEmpty
              ? _customEmploymentController.text
              : null,
          onCustomItemChanged: (item) {
            setState(() {
              if (item != null) {
                _customEmploymentController.text = item;
              } else {
                _customEmploymentController.clear();
              }
              _markUnsavedChanges();
            });
          },
        ),
      ],
    );
  }

  Future<void> _saveProgressToSession() async {
    final userData = _collectCurrentData();
    await _RegistrationSession.saveProgress(
      userId: widget.userId,
      currentModule: _currentStep,
      userData: userData,
    );

    setState(() {
      _hasUnsavedChanges = false;
    });
  }

  Future<void> _saveAllData() async {
    try {
      final userData = UsersStruct(
        id: widget.userId,
        publicId: widget.availableUsersDetails?.publicId,
        authId: widget.availableUsersDetails?.authId,
        firstName: _firstNameController.text,
        middleName: _middleNameController.text,
        lastName: _lastNameController.text,
        genderId: _selectedGenderId,
        ageGroupId: _selectedAgeGroupId,
        dateOfBirth: _dateOfBirthController.text.isNotEmpty
            ? _dateOfBirthController.text
            : null,
        marriageAnniversary: _selectedMaritalStatusId == widget.marriedStatus
            ? _marriageAnniversaryController.text
            : null,
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        address: _addressController.text,
        profileBio: _profileBioController.text,
        profileImage: _profileImageJson,
        facebook: _facebookController.text.isNotEmpty
            ? _facebookController.text
            : null,
        instagram: _instagramController.text.isNotEmpty
            ? _instagramController.text
            : null,
        xTwitter:
            _twitterController.text.isNotEmpty ? _twitterController.text : null,
        youtube:
            _youtubeController.text.isNotEmpty ? _youtubeController.text : null,
        tiktok:
            _tiktokController.text.isNotEmpty ? _tiktokController.text : null,
        whatsapp: _whatsappController.text.isNotEmpty
            ? _whatsappController.text
            : null,
        isVerified: widget.availableUsersDetails?.isVerified ?? false,
        hasApp: widget.availableUsersDetails?.hasApp ?? false,
        profileUpdated: true,
        maritalStatusId: _selectedMaritalStatusId,
        createdAt: DateTime.now().toIso8601String(),
      );

      // Prepare families data
      List<FamiliesStruct>? createdFamilies;
      List<FamilyMembersStruct>? allFamilyMembers = [];

      for (final family in _userFamilies) {
        if (family.isNew) {
          createdFamilies ??= [];
          createdFamilies.add(FamiliesStruct(
            id: 0,
            name: family.familyName,
            description: family.description,
            churchId: 1,
            stateId: 1,
            tempId: family.tempFamilyId,
          ));
        }

        if (family.userRelationship != null) {
          allFamilyMembers!.add(FamilyMembersStruct(
            familyId: family.existingFamilyId,
            tempFamilyId: family.tempFamilyId,
            fullName:
                '${_firstNameController.text} ${_lastNameController.text}',
            relationship: family.userRelationship,
            isHead: family.userIsHead ?? false,
            contacts:
                _phoneController.text.isNotEmpty ? _phoneController.text : null,
          ));
        }

        if (family.members.isNotEmpty) {
          allFamilyMembers!.addAll(family.members);
        }
      }

      List<UserEducationStruct>? userEducation;
      if (_selectedEducationLevelId != null ||
          _institutionController.text.isNotEmpty) {
        userEducation = [
          UserEducationStruct(
            userId: widget.userId,
            educationLevelId: _selectedEducationLevelId,
            institution: _institutionController.text.isNotEmpty
                ? _institutionController.text
                : null,
            completedYear: _completedYearController.text.isNotEmpty
                ? int.tryParse(_completedYearController.text)
                : null,
            fieldOfStudy: _fieldOfStudyController.text.isNotEmpty
                ? _fieldOfStudyController.text
                : null,
          ),
        ];
      }

      List<UserEmploymentsStruct>? userEmployments;
      if (_selectedOccupationIds.isNotEmpty) {
        userEmployments = _selectedOccupationIds.map((occupationId) {
          return UserEmploymentsStruct(
            occupationId: occupationId,
            userId: widget.userId,
            employmentStatusId: _selectedEmploymentStatusId,
          );
        }).toList();
      }

      List<UserCustomEmploymentsStruct>? userCustomEmployment;
      if (_customEmploymentController.text.isNotEmpty) {
        userCustomEmployment = [
          UserCustomEmploymentsStruct(
            id: 0,
            createdAt: DateTime.now().toIso8601String(),
            name: _customEmploymentController.text,
            userId: widget.userId,
            employmentStatusId: _selectedEmploymentStatusId,
          ),
        ];
      }

      UserCustomSkillsStruct? userCustomSkills;
      if (_customSkills.isNotEmpty || _selectedSkillIds.isNotEmpty) {
        userCustomSkills = UserCustomSkillsStruct(
          id: widget.userId,
          userId: widget.userId,
          name: _customSkills.isNotEmpty ? _customSkills.join(', ') : '',
          createdAt: DateTime.now().toIso8601String(),
        );
      }

      List<UserCustomGiftsStruct>? userCustomGifts;
      if (_customGifts.isNotEmpty) {
        userCustomGifts = [
          UserCustomGiftsStruct(
            id: widget.userId,
            userId: widget.userId,
            name: _customGifts.join(', '),
            createdAt: DateTime.now().toIso8601String(),
          ),
        ];
      }

      List<UserCustomTalentsStruct>? userCustomTalents;
      if (_customTalents.isNotEmpty) {
        userCustomTalents = [
          UserCustomTalentsStruct(
            id: widget.userId,
            userId: widget.userId,
            name: _customTalents.join(', '),
            createdAt: DateTime.now().toIso8601String(),
          ),
        ];
      }

      List<UserCustomHobbiesStruct>? userCustomHobbies;
      if (_customHobbies.isNotEmpty) {
        userCustomHobbies = _customHobbies.map((hobby) {
          return UserCustomHobbiesStruct(
            id: 0,
            userId: widget.userId,
            name: hobby,
            createdAt: DateTime.now().toIso8601String(),
          );
        }).toList();
      }

      List<UserPrivacyStruct> userPrivacySettings = [];
      _privacySettings.forEach((code, levelId) {
        final entity = widget.privacyEntities?.firstWhere(
          (e) => e.code == code,
          orElse: () => PrivacyEntityStruct(),
        );

        if (entity != null) {
          userPrivacySettings.add(UserPrivacyStruct(
            userId: widget.userId,
            privacyEntityId: entity.id ?? 0,
            privacyLevelId: levelId,
          ));
        }
      });

      if (widget.onSave != null) {
        await widget.onSave!(
          userData,
          _selectedDepartmentIds.isNotEmpty ? _selectedDepartmentIds : null,
          _selectedGroupIds.isNotEmpty ? _selectedGroupIds : null,
          _selectedCellId,
          userEmployments,
          userCustomEmployment,
          userEducation,
          userCustomTalents,
          userCustomGifts,
          userCustomSkills,
          createdFamilies,
          allFamilyMembers.isNotEmpty ? allFamilyMembers : null,
          userCustomHobbies,
          userPrivacySettings.isNotEmpty ? userPrivacySettings : null,
        );
      }

      await _clearSavedProgress();

      _showCompletionDialog();
    } catch (e) {
      _showSnackBar(
        '${_localizations.strings['saveError']!}: $e',
        _colors.danger,
      );
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kCardBorderRadius),
        ),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: _colors.success),
            const SizedBox(width: 8),
            Text(_localizations.strings['registrationComplete']!),
          ],
        ),
        content: Text(_localizations.isSwahili
            ? 'Your profile has been successfully updated. You can now access all features of the app.'
            : 'Your profile has been successfully updated. You can now access all features of the app.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onComplete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_kButtonBorderRadius),
              ),
            ),
            child: Text(
              _localizations.isSwahili ? 'Continue to App' : 'Continue to App',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: _colors.primaryBackground,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: _colors.danger,
          ),
          const SizedBox(height: 16),
          Text(
            _localizations.isSwahili
                ? 'Registration Error'
                : 'Registration Error',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _colors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? _localizations.strings['validationError']!,
            style: TextStyle(
              color: _colors.textSecondary,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _hasError = false;
                _errorMessage = null;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_kButtonBorderRadius),
              ),
            ),
            child: Text(_localizations.isSwahili ? 'Retry' : 'Retry',
                style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: widget.onComplete,
            child: Text(
              _localizations.isSwahili
                  ? 'Exit Registration'
                  : 'Exit Registration',
              style: TextStyle(color: _colors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleContent() {
    switch (_currentStep) {
      case 0:
        return _buildPersonalInfoModule();
      case 1:
        return _buildChurchFamilyModule();
      case 2:
        return _buildEducationSkillsEmploymentModule(); // Updated function name
      case 3:
        return _buildGiftsTalentsModule(); // Updated function name (removed skills from this)
      default:
        return Center(child: Text('Module not found'));
    }
  }

  Widget _buildPersonalInfoModule() {
    final strings = _localizations.strings;
    final user = widget.availableUsersDetails;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Basic details
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_localizations.translateDatabaseContent('Basic details')} (${strings['mandatory']!})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameController,
                        onChanged: (_) => _markUnsavedChanges(),
                        decoration: InputDecoration(
                          labelText:
                              '${strings['firstName']!} (${strings['mandatory']!})',
                          labelStyle: TextStyle(color: _colors.textSecondary),
                          floatingLabelStyle: TextStyle(color: _colors.primary),
                          hintText: strings['enterFirstName'],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                          ),
                          filled: true,
                          fillColor: _colors.secondaryBackground,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                            borderSide: BorderSide(color: _colors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: _kItemGap),
                    Expanded(
                      child: TextFormField(
                        controller: _middleNameController,
                        onChanged: (_) => _markUnsavedChanges(),
                        decoration: InputDecoration(
                          labelText:
                              '${strings['middleName']!} (${strings['optional']!})',
                          labelStyle: TextStyle(color: _colors.textSecondary),
                          floatingLabelStyle: TextStyle(color: _colors.primary),
                          hintText: strings['enterFirstName'],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                          ),
                          filled: true,
                          fillColor: _colors.secondaryBackground,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_kBorderRadius),
                            borderSide: BorderSide(color: _colors.primary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _kFieldGap),
                TextFormField(
                  controller: _lastNameController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText:
                        '${strings['lastName']!} (${strings['mandatory']!})',
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    hintText: strings['enterLastName'],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                _buildGenderSelection(),
              ],
            ),
          ),
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings['age']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings['ageDesc']!,
                  style: TextStyle(
                    color: _colors.textSecondary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                _buildAgeGroupSelection(),
                const SizedBox(height: _kFieldGap),
                Text(
                  strings['dateOfBirth']!,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                _ModernDatePicker(
                  controller: _dateOfBirthController,
                  label: _localizations.isSwahili
                      ? 'Select date of birth'
                      : 'Select date of birth',
                  onChanged: () => _markUnsavedChanges(),
                  colors: _colors,
                  primaryColor: _colors.primary,
                  secondaryColor: _colors.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${strings['maritalStatus']!} (${strings['mandatory']!})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                _buildMaritalStatusSelection(),

                // Marriage Anniversary - Conditionally shown
                if (_selectedMaritalStatusId == widget.marriedStatus) ...[
                  const SizedBox(height: 16),
                  Text(
                    '${strings['marriageAnniversary']!} (${strings['optional']!})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ModernDatePicker(
                    controller: _marriageAnniversaryController,
                    label: _localizations.isSwahili
                        ? 'Select marriage anniversary'
                        : 'Select marriage anniversary',
                    onChanged: () => _markUnsavedChanges(),
                    colors: _colors,
                    primaryColor: _colors.primary,
                    secondaryColor: _colors.secondary,
                  ),
                  const SizedBox(height: 16),
                ],

                if (_privacyLevels.isNotEmpty) ...[
                  // FIX 4: Added vertical spacing when anniversary is not shown
                  if (_selectedMaritalStatusId != widget.marriedStatus)
                    const SizedBox(height: 8),
                  Text(
                    _localizations.isSwahili
                        ? 'Who can see your marital status'
                        : 'Who can see your marital status',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: _privacyLevels.map((level) {
                      final isSelected =
                          _privacySettings['marital'] == level.id;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _colors.secondary.withOpacity(0.1)
                              : _colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? _colors.secondary
                                : _colors.borderColor,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(
                            level.icon,
                            color: isSelected
                                ? _colors.secondary
                                : _colors.textSecondary,
                            size: 22,
                          ),
                          title: Text(
                            level.translatedPersonnel,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                              color: isSelected
                                  ? _colors.secondary
                                  : _colors.textPrimary,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            level.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? _colors.textPrimary.withOpacity(0.8)
                                  : _colors.textSecondary,
                            ),
                          ),
                          trailing: isSelected
                              ? Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _colors.secondary,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              _privacySettings['marital'] = level.id;
                              _markUnsavedChanges();
                            });
                          },
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          dense: true,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_localizations.translateDatabaseContent('Contact information')}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),

                // EMAIL FIELD WITH AUTH CHECK
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _emailController,
                      onChanged: (_) => _markUnsavedChanges(),
                      decoration: InputDecoration(
                        labelText: strings['email']!,
                        labelStyle: TextStyle(color: _colors.textSecondary),
                        floatingLabelStyle: TextStyle(color: _colors.primary),
                        hintText: strings['enterEmail'],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                        ),
                        filled: true,
                        fillColor: _colors.secondaryBackground,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          borderSide: BorderSide(color: _colors.primary),
                        ),
                        enabled: !(user?.emailAuth ??
                            false), // Disable if emailAuth is true
                      ),
                      keyboardType: TextInputType.emailAddress,
                      readOnly: user?.emailAuth ??
                          false, // Make read-only if emailAuth is true
                    ),
                    if (user?.emailAuth ?? false) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 12,
                              color: _colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                strings['emailAuthHint']!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _colors.textSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: _kFieldGap),

                // PHONE FIELD WITH AUTH CHECK
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _phoneController,
                      onChanged: (_) => _markUnsavedChanges(),
                      decoration: InputDecoration(
                        labelText: strings['phone']!,
                        labelStyle: TextStyle(color: _colors.textSecondary),
                        floatingLabelStyle: TextStyle(color: _colors.primary),
                        hintText: strings['enterPhone'],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                        ),
                        filled: true,
                        fillColor: _colors.secondaryBackground,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          borderSide: BorderSide(color: _colors.primary),
                        ),
                        enabled: !(user?.phoneAuth ??
                            false), // Disable if phoneAuth is true
                      ),
                      keyboardType: TextInputType.phone,
                      readOnly: user?.phoneAuth ??
                          false, // Make read-only if phoneAuth is true
                    ),
                    if (user?.phoneAuth ?? false) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 12,
                              color: _colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                strings['phoneAuthHint']!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _colors.textSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: _kFieldGap),
                TextFormField(
                  controller: _addressController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['address']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    hintText: strings['enterAddress'],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings['bio']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                TextFormField(
                  controller: _profileBioController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['bio']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    hintText: strings['enterBio'],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _localizations.strings['socialAccounts']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _localizations.strings['socialAccountsDesc']!,
                  style: TextStyle(
                    color: _colors.textSecondary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),

                // WhatsApp - now first with brand color
                TextFormField(
                  controller: _whatsappController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['whatsapp']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle:
                        TextStyle(color: Color(0xFF25D366)), // WhatsApp green
                    hintText:
                        _localizations.isSwahili ? '2557XXXXXX' : '2557XXXXXX',
                    prefixIcon: Icon(FontAwesomeIcons.whatsapp,
                        color: Color(0xFF25D366), size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide:
                          BorderSide(color: Color(0xFF25D366), width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),

                // Facebook with brand color
                TextFormField(
                  controller: _facebookController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['facebook']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle:
                        TextStyle(color: Color(0xFF1877F2)), // Facebook blue
                    hintText: _localizations.isSwahili
                        ? 'jina lako la Facebook'
                        : 'your Facebook username',
                    prefixIcon: Icon(FontAwesomeIcons.facebook,
                        color: Color(0xFF1877F2), size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide:
                          BorderSide(color: Color(0xFF1877F2), width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 12),

                // Instagram with brand color
                TextFormField(
                  controller: _instagramController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['instagram']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle:
                        TextStyle(color: Color(0xFFE4405F)), // Instagram pink
                    hintText: _localizations.isSwahili
                        ? 'jina lako la Instagram'
                        : 'your Instagram username',
                    prefixIcon: Icon(FontAwesomeIcons.instagram,
                        color: Color(0xFFE4405F), size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide:
                          BorderSide(color: Color(0xFFE4405F), width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 12),

                // X (Twitter) with brand color - using the latest X logo
                TextFormField(
                  controller: _twitterController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: 'X (Twitter)',
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle:
                        TextStyle(color: Colors.black), // X black
                    hintText: _localizations.isSwahili
                        ? 'jina lako la X'
                        : 'your X username',
                    prefixIcon: Icon(FontAwesomeIcons.xTwitter,
                        color: Colors.black, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 12),

                // YouTube with brand color
                TextFormField(
                  controller: _youtubeController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['youtube']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle:
                        TextStyle(color: Color(0xFFFF0000)), // YouTube red
                    hintText: _localizations.isSwahili
                        ? 'jina lako la YouTube'
                        : 'your YouTube username',
                    prefixIcon: Icon(FontAwesomeIcons.youtube,
                        color: Color(0xFFFF0000), size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide:
                          BorderSide(color: Color(0xFFFF0000), width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 12),

                // TikTok with brand color
                TextFormField(
                  controller: _tiktokController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: strings['tiktok']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle:
                        TextStyle(color: Color(0xFF000000)), // TikTok black
                    hintText: _localizations.isSwahili
                        ? 'jina lako la TikTok'
                        : 'your TikTok username',
                    prefixIcon: Icon(FontAwesomeIcons.tiktok,
                        color: Color(0xFF000000), size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide:
                          BorderSide(color: Color(0xFF000000), width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.text,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChurchFamilyModule() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cell selection
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildCellSelection(),
          ),

          // Departments selection
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildDepartmentsSelection(),
          ),

          // Groups selection
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildGroupsSelection(),
          ),

          // Family selection
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildFamilySelection(),
          ),
          const SizedBox(height: _kSectionGap),
        ],
      ),
    );
  }

  Widget _buildEducationSkillsEmploymentModule() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Education section
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _localizations.strings['education']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _localizations.strings['educationWorkDesc']!,
                  style: TextStyle(
                    color: _colors.textSecondary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                _buildEducationLevelSelection(),
                const SizedBox(height: _kFieldGap),
                TextFormField(
                  controller: _institutionController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: _localizations.strings['institution']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    hintText: _localizations.isSwahili
                        ? 'Andika shule/chuo'
                        : 'Enter institution name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                TextFormField(
                  controller: _fieldOfStudyController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: _localizations.strings['fieldOfStudy']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    hintText: _localizations.isSwahili
                        ? 'Andika shahada/kozi'
                        : 'Enter field of study',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                TextFormField(
                  controller: _completedYearController,
                  onChanged: (_) => _markUnsavedChanges(),
                  decoration: InputDecoration(
                    labelText: _localizations.strings['completionYear']!,
                    labelStyle: TextStyle(color: _colors.textSecondary),
                    floatingLabelStyle: TextStyle(color: _colors.primary),
                    hintText: _localizations.isSwahili
                        ? 'Andika mwaka wa kumaliza'
                        : 'Enter completion year',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                    ),
                    filled: true,
                    fillColor: _colors.secondaryBackground,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_kBorderRadius),
                      borderSide: BorderSide(color: _colors.primary),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                if (_privacyLevels.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _localizations.isSwahili
                        ? 'Nani aweze kuona maelezo ya elimu yako'
                        : 'Who can see your education information',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: _privacyLevels.map((level) {
                      final isSelected =
                          _privacySettings['education'] == level.id;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _colors.secondary.withOpacity(0.1)
                              : _colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? _colors.secondary
                                : _colors.borderColor,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(
                            level.icon,
                            color: isSelected
                                ? _colors.secondary
                                : _colors.textSecondary,
                            size: 22,
                          ),
                          title: Text(
                            level.translatedPersonnel,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                              color: isSelected
                                  ? _colors.secondary
                                  : _colors.textPrimary,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            level.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? _colors.textPrimary.withOpacity(0.8)
                                  : _colors.textSecondary,
                            ),
                          ),
                          trailing: isSelected
                              ? Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _colors.secondary,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              _privacySettings['education'] = level.id;
                              _markUnsavedChanges();
                            });
                          },
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          dense: true,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),

          // Skills section (moved here from module 3)
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildSkillsSelection(),
          ),

          // Employment section
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _localizations.strings['employment']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _localizations.isSwahili
                      ? 'Maelezo ya ajira yako ya sasa'
                      : 'Details about your current employment',
                  style: TextStyle(
                    color: _colors.textSecondary,
                  ),
                ),
                const SizedBox(height: _kFieldGap),
                _buildEmploymentStatusSelection(),
                const SizedBox(height: _kFieldGap),
                _buildOccupationsSelection(),
                if (_privacyLevels.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _localizations.isSwahili
                        ? 'Nani aweze kuona maelezo ya ajira yako'
                        : 'Who can see your employment information',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: _privacyLevels.map((level) {
                      final isSelected =
                          _privacySettings['employment'] == level.id;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _colors.secondary.withOpacity(0.1)
                              : _colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? _colors.secondary
                                : _colors.borderColor,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(
                            level.icon,
                            color: isSelected
                                ? _colors.secondary
                                : _colors.textSecondary,
                            size: 22,
                          ),
                          title: Text(
                            level.translatedPersonnel,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                              color: isSelected
                                  ? _colors.secondary
                                  : _colors.textPrimary,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            level.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? _colors.textPrimary.withOpacity(0.8)
                                  : _colors.textSecondary,
                            ),
                          ),
                          trailing: isSelected
                              ? Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _colors.secondary,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              _privacySettings['employment'] = level.id;
                              _markUnsavedChanges();
                            });
                          },
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          dense: true,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: _kSectionGap),
        ],
      ),
    );
  }

  Widget _buildGiftsTalentsModule() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Spiritual Gifts section
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildGiftsSelection(),
          ),

          // Talents & Abilities section
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildTalentsSelection(),
          ),

          // Hobbies & Interests section
          const SizedBox(height: _kSectionGap),
          _buildCard(
            child: _buildHobbiesSelection(),
          ),
          const SizedBox(height: _kSectionGap),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _buildErrorState();
    }

    return Scaffold(
      backgroundColor: _colors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _ModernHeader(
              churchName: widget.churchName,
              firstName: _firstNameController.text,
              lastName: _lastNameController.text,
              initialProfileImage: _profileImageJson,
              publicId: _publicId,
              colors: _colors,
              localizations: _localizations,
              bucketName: widget.bucketName,
              filePath: widget.filePath,
              supabaseUrl: widget.supabaseUrl,
              supabaseKey: widget.supabasePublicKey,
              onImageSaved: (imageJson) {
                setState(() {
                  _profileImageJson = imageJson;
                  _markUnsavedChanges();
                });
              },
            ),

            // Step Header
            _StepHeader(
              currentStep: _currentStep,
              totalSteps: _moduleTitles.length,
              moduleTitles: _moduleTitles,
              colors: _colors,
            ),

            // Module Content
            Expanded(
              child: _buildModuleContent(),
            ),

            // Navigation Buttons
            _NavigationButtons(
              currentStep: _currentStep,
              totalSteps: _moduleTitles.length,
              onBack: _goToPreviousStep,
              onSaveExit: _saveAndExit,
              onContinue: _goToNextStep,
              canContinue: _canProceedFromCurrentStep,
              colors: _colors,
              localizations: _localizations,
            ),
          ],
        ),
      ),
    );
  }
}