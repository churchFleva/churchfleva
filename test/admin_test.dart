import 'package:church_f_leva/admin/admin_repository.dart';
import 'package:church_f_leva/admin/admin_screens.dart';
import 'package:church_f_leva/admin/church_people_screen.dart';
import 'package:church_f_leva/app/router.dart';
import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/modules/church_modules_screen.dart';
import 'package:church_f_leva/modules/modules_repository.dart';
import 'package:church_f_leva/modules/organisation_modules_screen.dart';
import 'package:church_f_leva/onboarding/models.dart';
import 'package:church_f_leva/onboarding/onboarding_flow.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:church_f_leva/onboarding/onboarding_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Admin tools with sample data: the test account is a church admin, KLPT's
/// admin and on the ChurchFleva team.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleAdminRepository.shared.reset();
    SampleModulesRepository.shared.reset();
  });

  Future<void> settle(WidgetTester t) async {
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
  }

  Future<void> show(WidgetTester t, String start,
      {Size size = const Size(360, 720)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    GoRoute r(String name, String path, Widget w) =>
        GoRoute(name: name, path: path, builder: (_, __) => w);
    final router = GoRouter(initialLocation: start, routes: [
      r(AdminHubScreen.routeName, AdminHubScreen.routePath,
          const AdminHubScreen()),
      r(VerifyChurchesScreen.routeName, VerifyChurchesScreen.routePath,
          const VerifyChurchesScreen()),
      r(TeamScreen.routeName, TeamScreen.routePath, const TeamScreen()),
      r(OrganisationsScreen.routeName, OrganisationsScreen.routePath,
          const OrganisationsScreen()),
      r(OrganisationAdminsScreen.routeName, OrganisationAdminsScreen.routePath,
          const OrganisationAdminsScreen()),
      r(ChurchPeopleScreen.routeName, ChurchPeopleScreen.routePath,
          const ChurchPeopleScreen()),
      r(ChurchModulesScreen.routeName, ChurchModulesScreen.routePath,
          const ChurchModulesScreen()),
      r(
          OrganisationModulesScreen.routeName,
          OrganisationModulesScreen.routePath,
          const OrganisationModulesScreen()),
    ]);
    await t.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    // Lists build only what is on screen: scroll to it first.
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(f, 200,
          scrollable: find.byType(Scrollable).first);
    }
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await settle(t);
  }

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    final w = size.width.toInt();
    testWidgets('admin screens fit ${w}px', (t) async {
      for (final path in [
        AdminHubScreen.routePath,
        VerifyChurchesScreen.routePath,
        TeamScreen.routePath,
        OrganisationsScreen.routePath,
        OrganisationAdminsScreen.routePath,
        ChurchPeopleScreen.routePath,
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets('the hub shows what the account looks after', (t) async {
    await show(t, AdminHubScreen.routePath);
    expect(find.text('What your church uses'), findsOneWidget);
    expect(find.text('Churches to verify'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    // Two churches to verify; one to join, one claim and one transfer.
    expect(find.text('2 waiting'), findsOneWidget);
    expect(find.text('3 waiting'), findsOneWidget);
    // Further down the hub.
    for (final row in [
      'Committees',
      'Households',
      'Teams',
      'KLPT structure',
      'KLPT teams and ministries',
      'Settings for all KLPT churches',
      'Leadership',
      'KLPT leadership',
      'KLPT admins',
      'Organisations',
      'ChurchFleva team',
    ]) {
      await t.scrollUntilVisible(find.text(row), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text(row), findsOneWidget, reason: row);
    }

    await t.scrollUntilVisible(
        find.text('Settings for all KLPT churches'), -200,
        scrollable: find.byType(Scrollable).first);
    await tap(t, find.text('Settings for all KLPT churches'));
    expect(find.text('KLPT churches'), findsOneWidget);
  });

  testWidgets('verify one church, decline another with a reason', (t) async {
    await show(t, VerifyChurchesScreen.routePath);
    expect(find.text('KLPT Tegeta'), findsOneWidget);
    final newOrg = find.textContaining('A new independent church or ministry');
    await t.scrollUntilVisible(newOrg, 200,
        scrollable: find.byType(Scrollable).first);
    expect(newOrg, findsOneWidget);

    await tap(t, find.text('Verify'));
    expect(find.text('KLPT Tegeta'), findsNothing);

    await tap(t, find.text('Decline'));
    await t.enterText(find.byType(TextField), 'Please send the pastor\'s ID');
    await tap(t, find.widgetWithText(FilledButton, 'Decline'));
    expect(find.text('Living Waters Fellowship'), findsNothing);
    expect(find.text('Nothing waiting.'), findsOneWidget);
  });

  testWidgets('the team takes on a request and opens a module to VCC',
      (t) async {
    await show(t, TeamScreen.routePath);
    expect(find.text('Something new: Choir rota'), findsOneWidget);
    await tap(t, find.text('Take it on'));
    expect(find.text('Something new: Choir rota'), findsNothing);

    expect(find.textContaining('Made for KLPT'), findsOneWidget);
    await tap(t, find.text('Open to…'));
    await tap(t, find.text('VCC'));
    expect(find.textContaining('also VCC'), findsOneWidget);
  });

  testWidgets('the team gives an organisation with no admin its first admin',
      (t) async {
    await show(t, OrganisationsScreen.routePath);
    expect(find.text('No admin yet'), findsOneWidget);
    expect(find.text('3 churches waiting for an admin'), findsOneWidget);
    expect(find.text('Admins: Elias Kaaya, Anna Mushi'), findsOneWidget);

    await tap(t, find.text('Appoint admin'));
    await t.enterText(find.byType(TextField), 'pastor@tag.example');
    await tap(t, find.text('Make admin'));
    expect(find.text('No admin yet'), findsNothing);
    expect(find.text('Admins: Joseph Mwakyusa'), findsOneWidget);
  });

  testWidgets('remove an admin, then appoint a new one', (t) async {
    await show(t, OrganisationsScreen.routePath);
    await tap(t, find.text('Admins').last); // VCC, last in the list
    expect(find.text('VCC admins'), findsOneWidget);
    expect(find.text('Grace Massawe'), findsOneWidget);
    expect(find.text('grace@vcc.example'), findsOneWidget);

    await tap(t, find.byTooltip('Remove'));
    expect(find.text('Remove Grace Massawe?'), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Remove'));
    expect(find.text('Grace Massawe'), findsNothing);
    expect(find.textContaining('VCC has no admin'), findsOneWidget);

    await tap(t, find.text('Add admin'));
    await t.enterText(find.byType(TextField), '+255 713 000 555');
    await tap(t, find.text('Make admin'));
    expect(find.text('Joseph Mwakyusa'), findsOneWidget);
    expect(find.textContaining('VCC has no admin'), findsNothing);
  });

  testWidgets('an organisation admin steps down and is taken back to the hub',
      (t) async {
    await show(t, AdminHubScreen.routePath);
    await tap(t, find.text('KLPT admins'));
    expect(find.text('Anna Mushi (you)'), findsOneWidget);
    expect(find.text('Elias Kaaya'), findsOneWidget);

    await tap(t, find.byTooltip('Remove').last); // Anna, second
    expect(find.text('Stop being an admin of KLPT?'), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Remove'));
    // Back on the hub.
    expect(find.byType(AdminHubScreen), findsOneWidget);
    expect(
        find.text('Anna Mushi is no longer an admin of KLPT.'), findsOneWidget);
  });

  Future<void> scrollTo(WidgetTester t, Finder f) =>
      t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

  testWidgets('a church admin approves a family and a claim', (t) async {
    await show(t, ChurchPeopleScreen.routePath);
    expect(find.text('Waiting to join (1)'), findsOneWidget);
    expect(find.text('With: Neema Mrema'), findsOneWidget);
    expect(find.text('Grace Mollel says they are Grace Anna Mollel'),
        findsOneWidget);
    expect(find.text('Their date of birth matched.'), findsOneWidget);

    await tap(t, find.text('Approve'));
    expect(find.text('Juma Mrema is now a member.'), findsOneWidget);
    expect(find.text('Waiting to join (1)'), findsNothing);
    expect(find.text('Members (6)'), findsOneWidget);

    await tap(t, find.text("It's them"));
    expect(find.text('Grace Mollel now signs in as Grace Anna Mollel.'),
        findsOneWidget);

    // A member moving here from another KLPT church.
    expect(find.text('From KLPT Kinondoni'), findsOneWidget);
    await tap(t, find.text('Accept'));
    expect(
        find.text('Esther Wambura Njau is now a member here.'), findsOneWidget);
    expect(find.text('Nobody is waiting.'), findsOneWidget);
  });

  testWidgets('declining a request asks for a reason', (t) async {
    await show(t, ChurchPeopleScreen.routePath);
    // The Decline button on Juma's card (Esther, moving here, is above it).
    final jumaCard = find
        .ancestor(
            of: find.text('With: Neema Mrema'), matching: find.byType(Column))
        .first;
    await tap(t, find.descendant(of: jumaCard, matching: find.text('Decline')));
    expect(find.text('Decline Juma Mrema?'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Please come and see the pastor');
    await tap(t, find.widgetWithText(FilledButton, 'Decline'));
    expect(find.text("Juma Mrema's request was declined."), findsOneWidget);
  });

  testWidgets('make a member an admin, and remove another', (t) async {
    await show(t, ChurchPeopleScreen.routePath);
    await scrollTo(t, find.text('Peter Swai'));
    expect(find.text('Anna Mushi (you)'), findsOneWidget);
    expect(find.text("Doesn't use the app yet"), findsOneWidget);
    // Anna, Samson and Peter have options; Esther doesn't sign in.
    expect(find.byTooltip('Options'), findsNWidgets(3));

    await tap(t, find.byTooltip('Options').at(2));
    await tap(t, find.text('Make admin'));
    expect(find.text('Peter Swai is now an admin.'), findsOneWidget);

    await scrollTo(t, find.text('Samson Mollel'));
    await tap(t, find.byTooltip('Options').at(1));
    await tap(t, find.text('Remove as admin'));
    expect(find.text('Remove Samson Mollel as admin?'), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Remove'));
    expect(find.text('Samson Mollel is no longer an admin.'), findsOneWidget);
  });

  test('ChurchFleva staff go to the Admin hub, not "Find your church"', () {
    const staff = OnboardingState(personId: 'p', isStaff: true);
    expect(nextOnboardingRoute(staff, OnboardingIntent.joinChurch),
        AdminHubScreen.routeName);
    const member = OnboardingState(personId: 'p');
    expect(nextOnboardingRoute(member, OnboardingIntent.joinChurch),
        isNot(AdminHubScreen.routeName));
  });
}
