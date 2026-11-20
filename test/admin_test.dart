import 'package:church_f_leva/admin/admin_repository.dart';
import 'package:church_f_leva/admin/admin_screens.dart';
import 'package:church_f_leva/app/router.dart';
import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/modules/church_modules_screen.dart';
import 'package:church_f_leva/modules/modules_repository.dart';
import 'package:church_f_leva/modules/organisation_modules_screen.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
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
      r(AdminHubScreen.routeName, AdminHubScreen.routePath, const AdminHubScreen()),
      r(VerifyChurchesScreen.routeName, VerifyChurchesScreen.routePath,
          const VerifyChurchesScreen()),
      r(TeamScreen.routeName, TeamScreen.routePath, const TeamScreen()),
      r(ChurchModulesScreen.routeName, ChurchModulesScreen.routePath,
          const ChurchModulesScreen()),
      r(OrganisationModulesScreen.routeName, OrganisationModulesScreen.routePath,
          const OrganisationModulesScreen()),
    ]);
    await t.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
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
    expect(find.text('2 waiting'), findsOneWidget);
    expect(find.text('Settings for all KLPT churches'), findsOneWidget);
    expect(find.text('ChurchFleva team'), findsOneWidget);

    await tap(t, find.text('Settings for all KLPT churches'));
    expect(find.text('KLPT churches'), findsOneWidget);
  });

  testWidgets('verify one church, decline another with a reason', (t) async {
    await show(t, VerifyChurchesScreen.routePath);
    expect(find.text('KLPT Tegeta'), findsOneWidget);
    expect(find.textContaining('A new independent church or ministry'),
        findsOneWidget);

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
}
