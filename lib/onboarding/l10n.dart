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
      PrivacyLevel.public => tr(context, 'Everyone', 'Kila mtu'),
      PrivacyLevel.members =>
        tr(context, 'Church members', 'Washirika wa kanisa'),
      PrivacyLevel.leaders => tr(context, 'Leaders', 'Viongozi'),
      PrivacyLevel.seniorPastor =>
        tr(context, 'Senior Pastor only', 'Mchungaji Kiongozi tu'),
      PrivacyLevel.private => tr(context, 'Only me', 'Mimi tu'),
    };

String privacyHint(BuildContext context, PrivacyLevel level) => switch (level) {
      PrivacyLevel.public => tr(
          context,
          'Anyone, including guests',
          'Yeyote, pamoja na wageni',
        ),
      PrivacyLevel.members => tr(
          context,
          'Verified members of your church',
          'Washirika waliothibitishwa wa kanisa lako',
        ),
      PrivacyLevel.leaders => tr(
          context,
          'The Senior Pastor, pastors and church leaders',
          'Mchungaji Kiongozi, wachungaji na viongozi wa kanisa',
        ),
      PrivacyLevel.seniorPastor => tr(
          context,
          'Only the Senior Pastor of your church',
          'Mchungaji Kiongozi wa kanisa lako pekee',
        ),
      PrivacyLevel.private =>
        tr(context, 'Nobody else can see it', 'Hakuna mwingine anayeona'),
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
