import 'package:flutter/widgets.dart';

import 'models.dart';

/// English or Kiswahili, following the app locale. Every onboarding string
/// goes through this until the app moves to ARB files.
String tr(BuildContext context, String en, String sw) {
  final code = Localizations.maybeLocaleOf(context)?.languageCode;
  return code == 'sw' ? sw : en;
}

bool isSwahili(BuildContext context) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'sw';

String privacyLabel(BuildContext context, PrivacyLevel level) =>
    switch (level) {
      PrivacyLevel.private => tr(context, 'Only me', 'Mimi tu'),
      PrivacyLevel.leaders =>
        tr(context, 'Pastor and leaders', 'Mchungaji na viongozi'),
      PrivacyLevel.members =>
        tr(context, 'Church members', 'Washirika wa kanisa'),
      PrivacyLevel.public => tr(context, 'Everyone', 'Kila mtu'),
    };

String privacyHint(BuildContext context, PrivacyLevel level) => switch (level) {
      PrivacyLevel.private =>
        tr(context, 'Nobody else can see it', 'Hakuna mwingine anayeona'),
      PrivacyLevel.leaders => tr(
          context,
          'The Senior Pastor, church admins and leaders',
          'Mchungaji Kiongozi, wasimamizi na viongozi wa kanisa',
        ),
      PrivacyLevel.members => tr(
          context,
          'Verified members of your local church',
          'Washirika waliothibitishwa wa kanisa lako',
        ),
      PrivacyLevel.public => tr(
          context,
          'Anyone, including guests',
          'Yeyote, pamoja na wageni',
        ),
    };

String genderLabel(BuildContext context, Gender gender) => switch (gender) {
      Gender.male => tr(context, 'Male', 'Mwanaume'),
      Gender.female => tr(context, 'Female', 'Mwanamke'),
    };

String ageGroupLabel(BuildContext context, AgeGroup group) => switch (group) {
      AgeGroup.child => tr(context, 'Child (0–12)', 'Mtoto (0–12)'),
      AgeGroup.youth => tr(context, 'Youth (13–35)', 'Kijana (13–35)'),
      AgeGroup.adult => tr(context, 'Adult (36–59)', 'Mtu mzima (36–59)'),
      AgeGroup.elder => tr(context, 'Elder (60+)', 'Mzee (60+)'),
    };

String formatDate(BuildContext context, DateTime date) {
  const en = [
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
    'Dec',
  ];
  const sw = [
    'Jan',
    'Feb',
    'Mac',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final months = isSwahili(context) ? sw : en;
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
