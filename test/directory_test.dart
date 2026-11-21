import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/directory/directory_screens.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Directory with sample data: the viewer is a member of KLPT
/// Bethelehemu Boko.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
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
      r(DirectoryScreen.routeName, DirectoryScreen.routePath,
          const DirectoryScreen()),
      r(DirectoryUnitScreen.routeName, DirectoryUnitScreen.routePath,
          const DirectoryUnitScreen()),
      r(DirectoryMembersScreen.routeName, DirectoryMembersScreen.routePath,
          const DirectoryMembersScreen()),
      r(DirectoryPersonScreen.routeName, DirectoryPersonScreen.routePath,
          const DirectoryPersonScreen()),
      r(DirectoryLeadersScreen.routeName, DirectoryLeadersScreen.routePath,
          const DirectoryLeadersScreen()),
      r(DirectorySearchScreen.routeName, DirectorySearchScreen.routePath,
          const DirectorySearchScreen()),
    ]);
    await t.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> scrollTo(WidgetTester t, Finder f) =>
      t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await settle(t);
  }

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('directory screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        DirectoryScreen.routePath,
        '${DirectoryUnitScreen.routePath}?id=u-dar',
        '${DirectoryUnitScreen.routePath}?id=u-boko',
        '${DirectoryMembersScreen.routePath}?church=c-boko',
        '${DirectoryPersonScreen.routePath}?id=p-grace',
        '${DirectoryPersonScreen.routePath}?id=p-gideon',
        '${DirectoryLeadersScreen.routePath}?unit=u-national&kind=pastoral_position&name=KLPT Tanzania',
        DirectorySearchScreen.routePath,
        '${DirectorySearchScreen.routePath}?q=mollel',
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets('leaders: the church grouped, its teams, and the levels above',
      (t) async {
    await show(t, DirectoryScreen.routePath);
    expect(find.text('KLPT Bethelehemu Boko'), findsOneWidget);
    expect(find.text('Pastors'), findsOneWidget);
    expect(find.text('Samson Mollel'), findsOneWidget);
    expect(find.text('Senior Pastor'), findsOneWidget);
    expect(find.text('Elders'), findsOneWidget);

    await scrollTo(t, find.text('Worship & Music'));
    expect(find.text('Worship & Music'), findsOneWidget);
    await scrollTo(t, find.text('Tuesday 18:00'));
    expect(find.text('Boko, near the market'), findsOneWidget);

    await scrollTo(t, find.text('Above your church'));
    await tap(t, find.text('Dar es Salaam'));
    expect(find.text('Bishop'), findsOneWidget);
    expect(find.text('Elias Kaaya'), findsOneWidget);
  });

  testWidgets('members: search, then open a profile with family', (t) async {
    await show(t, DirectoryScreen.routePath);
    await tap(t, find.text('Members'));
    expect(find.text('Anna Mushi (you)'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'mollel');
    await t.pump();
    expect(find.text('3 of 11'), findsOneWidget); // Grace, Joseph, Samson

    await tap(t, find.text('Grace Anna Mollel'));
    // The header: her role, and ways to reach her.
    expect(find.text('Elder · KLPT Bethelehemu Boko'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    // About: personal details from her profile.
    await scrollTo(t, find.text('14 March'));
    await scrollTo(t, find.text('Nurse at Mwananyamala Hospital'));
    await scrollTo(t, find.text('Healing'));
    // Church: her family.
    await t.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await t.pumpAndSettle();
    await tap(t, find.text('Church'));
    await scrollTo(t, find.text('Zawadi Mollel'));
    expect(find.text('Family'), findsOneWidget);
  });

  testWidgets('churches: national, a province, then a church page', (t) async {
    await show(t, DirectoryScreen.routePath);
    await tap(t, find.text('Churches'));
    expect(find.text('Presiding Bishop'), findsOneWidget);
    expect(find.text('3 churches'), findsOneWidget);

    await tap(t, find.text('Dar es Salaam'));
    expect(
        find.text('Daniel Mushi · Kinondoni, Dar es Salaam'), findsOneWidget);

    await tap(t, find.text('KLPT Bethelehemu Boko'));
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Sunday 08:00\nSunday 10:30\nWednesday 18:00'),
        findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    // A member: no join button.
    expect(find.text('Request to join'), findsNothing);
    await scrollTo(t, find.text('412 members').last);
    await tap(t, find.text('Members').last);
    expect(find.text('Samson Mollel'), findsOneWidget);
  });

  testWidgets('a private profile says how much is hidden', (t) async {
    await show(t, '${DirectoryPersonScreen.routePath}?id=p-peter');
    await scrollTo(t, find.text('3 details are private.'));
    expect(find.text('Call'), findsNothing);
    await t.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await t.pumpAndSettle();
    await tap(t, find.text('Church'));
    expect(find.text('Cornerstone (cell)'), findsOneWidget);
  });

  testWidgets('churches nearest first, from where the phone is', (t) async {
    // Standing at Mbezi Beach.
    directoryPosition = () async => const LatLng(-6.7210, 39.2205);
    addTearDown(() => directoryPosition = () async => null);
    await show(t, '${DirectoryUnitScreen.routePath}?id=u-dar');
    await tap(t, find.text('Nearest first'));
    final rows = [
      for (final name in [
        'KLPT Mbezi Beach',
        'KLPT Kinondoni',
        'KLPT Bethelehemu Boko'
      ])
        t.getTopLeft(find.text(name)).dy
    ];
    expect(rows[0] < rows[1] && rows[1] < rows[2], isTrue);
    expect(find.textContaining('m away · Ruth Kimaro'), findsOneWidget);
    expect(find.text('By name'), findsOneWidget);
  });

  testWidgets('location off: says so, keeps the order', (t) async {
    directoryPosition = () async => null;
    await show(t, '${DirectoryUnitScreen.routePath}?id=u-dar');
    await tap(t, find.text('Nearest first'));
    expect(
        find.text("Your location is off or wasn't allowed."), findsOneWidget);
    expect(find.text('Nearest first'), findsOneWidget);
  });

  testWidgets('every pastor in the organisation, by where they serve',
      (t) async {
    await show(t, '${DirectoryUnitScreen.routePath}?id=u-national');
    await scrollTo(t, find.text('Pastors'));
    await tap(t, find.text('Pastors'));
    expect(find.text('Pastors in KLPT Tanzania'), findsOneWidget);
    expect(find.text('2 people'), findsOneWidget);
    expect(find.text('KLPT Bethelehemu Boko'), findsOneWidget);
    expect(find.text('Samson Mollel'), findsOneWidget);

    await tap(t, find.text('Bishops'));
    expect(find.text('Gideon Mwakalinga'), findsOneWidget);
    expect(find.text('Elias Kaaya'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'dar');
    await t.pumpAndSettle();
    expect(find.text('Gideon Mwakalinga'), findsNothing);
    expect(find.text('Elias Kaaya'), findsOneWidget);
  });

  Future<void> search(WidgetTester t, String q) async {
    await t.enterText(find.byKey(const Key('directorySearchField')), q);
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
  }

  testWidgets('search from the Directory: a church, then open it', (t) async {
    await show(t, DirectoryScreen.routePath);
    await tap(t, find.text('Search churches, places and people'));
    expect(find.text('Try'), findsOneWidget);
    await search(t, 'boko');
    expect(find.text('Churches'), findsOneWidget);
    expect(find.text('KLPT Bethelehemu Boko'), findsOneWidget);
    await tap(t, find.text('KLPT Bethelehemu Boko'));
    expect(find.text('Church · KLPT'), findsOneWidget); // its page
  });

  testWidgets('search: words in any order, leaders by title and place',
      (t) async {
    await show(t, DirectorySearchScreen.routePath);
    await search(t, 'pastor boko');
    expect(find.text('Leaders'), findsOneWidget);
    expect(find.text('Samson Mollel'), findsOneWidget);
    expect(find.text('Ruth Mbwambo'), findsOneWidget);
    expect(find.text('Gideon Mwakalinga'), findsNothing);

    await search(t, 'mollel grace');
    expect(find.text('Grace Anna Mollel'), findsOneWidget);
    expect(find.text('Elder · KLPT Bethelehemu Boko'), findsOneWidget);
  });

  testWidgets('search: places, your own church first, and its members',
      (t) async {
    await show(t, DirectorySearchScreen.routePath);
    await tap(t, find.text('Dar es Salaam'));
    expect(find.text('Places'), findsOneWidget);
    expect(find.text('Province · KLPT Tanzania'), findsOneWidget);
    expect(find.text('Your church · Boko, Dar es Salaam'), findsOneWidget);

    await search(t, 'peter');
    expect(find.text('In your church'), findsOneWidget);
    expect(find.text('Peter Swai'), findsOneWidget);

    await search(t, 'zzz');
    expect(find.text('Nothing matches "zzz".'), findsOneWidget);
  });
}
