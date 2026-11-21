import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/members/member_screens.dart';
import 'package:church_f_leva/members/members_repository.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Members management with sample data: the viewer runs KLPT Bethelehemu
/// Boko. Grace is a record the church keeps; Peter uses the app.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleMembersRepository.shared.reset();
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
      r(MemberScreen.routeName, MemberScreen.routePath, const MemberScreen()),
      r(MemberFormScreen.routeName, MemberFormScreen.routePath,
          const MemberFormScreen()),
      r(PrivacyScreen.routeName, PrivacyScreen.routePath,
          const PrivacyScreen()),
      r(
          OrganisationTransfersScreen.routeName,
          OrganisationTransfersScreen.routePath,
          const OrganisationTransfersScreen()),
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

  Finder field(String label) => find.widgetWithText(TextField, label);

  const grace = '${MemberScreen.routePath}?person=p-grace';

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('member screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        grace,
        '${MemberScreen.routePath}?person=p-peter',
        MemberFormScreen.routePath,
        '${MemberFormScreen.routePath}?person=p-grace',
        PrivacyScreen.routePath,
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets('register someone without the app', (t) async {
    await show(t, MemberFormScreen.routePath);
    await t.enterText(field('First name'), 'Bahati');
    await t.enterText(field('Surname'), 'Kweka');
    await tap(t, find.text('Female'));
    await tap(t, find.widgetWithText(FilledButton, 'Add member'));
    expect(find.text('Bahati Kweka is now a member.'), findsOneWidget);
    expect(find.text('Bahati Kweka'), findsOneWidget); // their page
  });

  testWidgets('someone who looks like a member asks first', (t) async {
    await show(t, MemberFormScreen.routePath);
    await t.enterText(field('First name'), 'Grace');
    await t.enterText(field('Middle name (optional)'), 'Anna');
    await t.enterText(field('Surname'), 'Mollel');
    await tap(t, find.widgetWithText(FilledButton, 'Add member'));
    expect(find.text('Already a member?'), findsOneWidget);
    await tap(t, find.text('Add anyway'));
    expect(find.text('Grace Anna Mollel is now a member.'), findsOneWidget);
  });

  testWidgets('add a child from a parent', (t) async {
    await show(t, grace);
    await t.scrollUntilVisible(find.text('Add a child'), 200,
        scrollable: find.byType(Scrollable).first);
    await tap(t, find.text('Add a child'));
    expect(find.text('Joins the Mollel family as child.'), findsOneWidget);
    await t.enterText(field('First name'), 'Neema');
    await tap(t, find.widgetWithText(FilledButton, 'Add member'));
    expect(find.text('Neema Mollel is now a member.'), findsOneWidget);
  });

  testWidgets('teams, suspend and reinstate', (t) async {
    await show(t, grace);
    await tap(t, find.text('Youth'));
    expect(find.text('Added to Youth.'), findsOneWidget);

    await tap(t, find.text('Suspend'));
    await t.enterText(find.byType(TextField).last, 'Asked to step back');
    await tap(t, find.text('Continue'));
    expect(find.text('Grace Anna Mollel is suspended.'), findsOneWidget);
    expect(find.text('Suspend'), findsNothing);

    await tap(t, find.text('Reinstate'));
    expect(find.text('Grace Anna Mollel is a member again.'), findsOneWidget);
  });

  testWidgets('unverify sends them back to waiting', (t) async {
    await show(t, grace);
    await tap(t, find.text('Unverify'));
    await tap(t, find.widgetWithText(FilledButton, 'Unverify'));
    expect(find.text('Grace Anna Mollel is waiting to be verified again.'),
        findsOneWidget);
  });

  testWidgets('transfer to another church, then cancel', (t) async {
    await show(t, grace);
    await tap(t, find.text('Transfer'));
    await tap(t, find.text('KLPT Kinondoni'));
    await t.enterText(
        find.byType(TextField).last, 'Moving to Kinondoni for work');
    await tap(t, find.text('Continue'));
    expect(find.text('Sent to KLPT Kinondoni.'), findsOneWidget);
    // The pending transfer shows at the top of the page.
    await t.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await settle(t);
    await tap(t, find.text('Cancel transfer'));
    expect(find.text('Transfer cancelled.'), findsOneWidget);
  });

  testWidgets('someone who uses the app keeps their own profile', (t) async {
    await show(t, '${MemberFormScreen.routePath}?person=p-peter');
    expect(find.textContaining('They use the app'), findsOneWidget);
    final first = t.widget<TextField>(field('First name'));
    expect(first.enabled, isFalse);
  });

  testWidgets('choose who sees my phone', (t) async {
    await show(t, PrivacyScreen.routePath);
    expect(find.text('Phone and WhatsApp'), findsOneWidget);
    await tap(t, find.text('My church').first);
    await tap(t, find.text('Only me').last);
    expect(find.text('Only me'), findsOneWidget);
  });

  testWidgets(
      'the organisation accepts an overdue transfer and overrides a decline',
      (t) async {
    await show(
        t, '${OrganisationTransfersScreen.routePath}?domain=preview&name=KLPT');
    expect(find.text('Waiting more than 48 hours'), findsOneWidget);
    expect(find.text('Waiting 3 days'), findsOneWidget);
    await tap(t, find.text('Accept'));
    expect(find.text('Halima Juma is now a member of KLPT Kibaha.'),
        findsOneWidget);

    expect(find.textContaining('We have no space this month'), findsOneWidget);
    await tap(t, find.text('Override'));
    await tap(t, find.text('Continue'));
    expect(find.text('Peter Swai is now a member of KLPT Mbezi Beach.'),
        findsOneWidget);
    expect(find.text('Nothing needs you.'), findsOneWidget);
  });
}
