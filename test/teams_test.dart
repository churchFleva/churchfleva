import 'package:church_f_leva/app/theme.dart';
import 'package:church_f_leva/onboarding/onboarding_repository.dart';
import 'package:church_f_leva/teams/team_screens.dart';
import 'package:church_f_leva/teams/teams_repository.dart';
import 'package:church_f_leva/teams/zones_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Teams with sample data: KLPT has a Youth ministry with teams at national
/// level and at Boko; the viewer runs Boko.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingRepository.useSampleData();
    SampleTeamsRepository.shared.reset();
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
      r(TeamsScreen.routeName, TeamsScreen.routePath, const TeamsScreen()),
      r(TeamDetailScreen.routeName, TeamDetailScreen.routePath,
          const TeamDetailScreen()),
      r(TeamFormScreen.routeName, TeamFormScreen.routePath,
          const TeamFormScreen()),
      r(MinistriesScreen.routeName, MinistriesScreen.routePath,
          const MinistriesScreen()),
      r(ZonesScreen.routeName, ZonesScreen.routePath, const ZonesScreen()),
      r(SplitCellScreen.routeName, SplitCellScreen.routePath,
          const SplitCellScreen()),
    ]);
    await t.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(f, 200,
          scrollable: find.byType(Scrollable).first);
    }
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await settle(t);
  }

  const bokoYouth = '${TeamDetailScreen.routePath}?kind=group&id=g-boko-youth';
  const nationalYouth =
      '${TeamDetailScreen.routePath}?kind=group&id=g-nat-youth';

  for (final size in const [Size(360, 720), Size(320, 568)]) {
    testWidgets('team screens fit ${size.width.toInt()}px', (t) async {
      for (final path in [
        '${TeamsScreen.routePath}?unit=u-boko',
        '${TeamsScreen.routePath}?unit=u-national',
        bokoYouth,
        '${TeamDetailScreen.routePath}?kind=department&id=d-ushering',
        '${TeamFormScreen.routePath}?unit=u-boko&kind=group&domain=preview',
        '${MinistriesScreen.routePath}?domain=preview',
        '${ZonesScreen.routePath}?church=c-boko',
        '${SplitCellScreen.routePath}?id=x-bethany',
        '${TeamDetailScreen.routePath}?kind=cell&id=x-bethany',
      ]) {
        await show(t, path, size: size);
        expect(t.takeException(), isNull, reason: path);
      }
    });
  }

  testWidgets("a church's teams, by kind", (t) async {
    await show(t, '${TeamsScreen.routePath}?unit=u-boko');
    expect(find.text('Departments'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Cells'), findsOneWidget);
    expect(
        find.text('Open'), findsWidgets); // Youth and Bethany take self-joins
  });

  testWidgets('join an open team, then leave it', (t) async {
    await show(t, bokoYouth);
    expect(find.text('Part of KLPT Tanzania Youth'), findsOneWidget);
    await tap(t, find.text('Join'));
    expect(find.text('You joined Youth.'), findsOneWidget);
    expect(find.text("You're a member."), findsOneWidget);
    await tap(t, find.text('Leave'));
    expect(find.text('You left Youth.'), findsOneWidget);
  });

  testWidgets('ask to join a team whose leaders approve, then withdraw',
      (t) async {
    await show(t, nationalYouth);
    expect(find.text('1 Youth team below'), findsOneWidget);
    await tap(t, find.text('Ask to join'));
    expect(find.text('You asked to join.'), findsOneWidget);
    await tap(t, find.text('Withdraw'));
    expect(find.text('Request withdrawn.'), findsOneWidget);
  });

  testWidgets("a department that doesn't take self-joins", (t) async {
    await show(
        t, '${TeamDetailScreen.routePath}?kind=department&id=d-ushering');
    expect(find.text('Join'), findsNothing);
    expect(find.text('Its leaders add members.'), findsOneWidget);
  });

  testWidgets('a leader accepts a request', (t) async {
    await show(t, bokoYouth);
    expect(find.text('Asking to join (1)'), findsOneWidget);
    await tap(t, find.byTooltip('Accept'));
    expect(find.text('Peter Swai is in.'), findsOneWidget);
  });

  testWidgets('create a department that members ask to join', (t) async {
    await show(t,
        '${TeamFormScreen.routePath}?unit=u-boko&kind=department&domain=preview');
    await t.enterText(find.widgetWithText(TextField, 'Name'), 'Hospitality');
    // Departments start closed; leaving is on by default.
    expect(find.text('Leaders approve each request'), findsNothing);
    await tap(t, find.text('Members can join themselves'));
    expect(find.text('Leaders approve each request'), findsOneWidget);
    await tap(t, find.text('Save'));
    expect(find.text('Hospitality'), findsOneWidget);
    await t.scrollUntilVisible(find.textContaining('Members ask to join'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(
        find.textContaining('Members can leave themselves.'), findsOneWidget);
  });

  testWidgets('add a ministry for the whole organisation', (t) async {
    await show(t, '${MinistriesScreen.routePath}?domain=preview');
    await tap(t, find.text('Add ministry'));
    await t.enterText(find.widgetWithText(TextField, 'Name'), 'Men');
    await tap(t, find.text('Save'));
    expect(find.text('Men'), findsOneWidget);
  });

  testWidgets('zones: a new zone, and a cell moved into it', (t) async {
    await show(t, '${ZonesScreen.routePath}?church=c-boko');
    expect(find.text('North'), findsOneWidget);
    expect(find.text('Led by Daudi Swai · 1 cell'), findsOneWidget);
    expect(find.text('In no zone'), findsOneWidget);

    await tap(t, find.text('New zone'));
    await t.enterText(find.byType(TextField), 'South');
    await tap(t, find.text('Save'));
    expect(find.text('South'), findsOneWidget);

    await tap(t, find.byTooltip('Move').last); // Morning Star, in no zone
    await tap(t, find.text('South').last);
    expect(find.text('In no zone'), findsNothing);
  });

  testWidgets("a cell's page shows its zone, and splits", (t) async {
    await show(t, '${TeamDetailScreen.routePath}?kind=cell&id=x-bethany');
    expect(find.text('Zone: North · led by Daudi Swai'), findsOneWidget);
    await tap(t, find.text('Split this cell'));
    await t.enterText(find.byType(TextField), 'Bethany 2');
    await tap(t, find.text('Ruth Mbwambo'));
    await tap(t, find.text('Frank Mollel'));
    await tap(t, find.text('Ruth Mbwambo').last); // their leader
    await tap(t, find.text('Split'));
    expect(
        find.text('Bethany 2 is a new cell with 2 members.'), findsOneWidget);
    expect(find.text('Bethany 2'), findsOneWidget);
  });
}
