import 'package:flutter/material.dart';

import '/admin/admin_screens.dart';
import '/app/router.dart';
import '/routes/home_route.dart';
import 'l10n.dart';
import 'models.dart';
import 'onboarding_repository.dart';
import 'onboarding_routes.dart';
import 'onboarding_session.dart';

/// Runs a backend call for a screen. On failure it shows a short message
/// and returns null, so the screen can stop its spinner and stay put.
Future<T?> runGuarded<T>(
  BuildContext context,
  Future<T> Function() action,
) async {
  try {
    return await action();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(friendlyError(context, e))));
    }
    return null;
  }
}

/// A message people can act on for [error].
String friendlyError(BuildContext context, Object error) {
  final code = error is OnboardingException ? error.code : 'unknown';
  return switch (code) {
    'network' => tr(
        context,
        'No connection. Check your internet and try again.',
        'Hakuna mtandao. Angalia intaneti yako na ujaribu tena.'),
    'rate_limited' || 'too_many_requests' => tr(
        context,
        'Too many tries. Please wait a while and try again.',
        'Majaribio mengi mno. Tafadhali subiri kidogo kisha ujaribu tena.'),
    'not_signed_in' =>
      tr(context, 'Please sign in again.', 'Tafadhali ingia tena.'),
    'already_member' => tr(
        context,
        'You are already a member of another church. Ask for a transfer instead.',
        'Tayari wewe ni mshirika wa kanisa lingine. Omba uhamisho badala yake.'),
    'username_taken' => tr(context, 'That username is taken. Try another.',
        'Jina hilo la mtumiaji limeshachukuliwa. Jaribu lingine.'),
    'no_profile' => tr(context, 'Please finish your basic profile first.',
        'Tafadhali kamilisha wasifu wako wa msingi kwanza.'),
    'feature_locked' => tr(
        context,
        'Your organisation decides this one. You can ask them to unlock it.',
        'Hili linaamuliwa na uongozi wako. Unaweza kuwaomba walifungue.'),
    'already_requested' => tr(
        context, 'You have already asked for this.', 'Tayari umeshaomba hili.'),
    'not_allowed' => tr(context, "You don't have permission to do that.",
        'Huna ruhusa ya kufanya hivyo.'),
    'title_required' => tr(context, 'Give it a short name.', 'Lipe jina fupi.'),
    'person_not_found' => tr(
        context,
        'Nobody has signed in with that. Ask them to open the app and save '
            'their name first.',
        'Hakuna aliyeingia kwa hiyo. Mwombe afungue programu na ahifadhi '
            'jina lake kwanza.'),
    'person_ambiguous' => tr(
        context,
        'More than one person matches. Use their email instead.',
        'Zaidi ya mtu mmoja analingana. Tumia barua pepe yake.'),
    'already_admin' => tr(context, 'They are already an admin there.',
        'Tayari ni msimamizi hapo.'),
    'last_admin' => tr(
        context,
        'Every organisation needs an admin. Add another admin first.',
        'Kila shirika linahitaji msimamizi. Ongeza msimamizi mwingine kwanza.'),
    'not_admin' => tr(context, 'They are no longer an admin there.',
        'Si msimamizi tena hapo.'),
    'not_member' => tr(context, 'They are no longer a member of this church.',
        'Si mshirika wa kanisa hili tena.'),
    'no_login' => tr(
        context,
        "They don't sign in to the app yet, so they can't be an admin.",
        'Bado hawaingii kwenye programu, hivyo hawawezi kuwa msimamizi.'),
    'not_pending' =>
      tr(context, 'Someone has already decided this.', 'Mtu ameshaamua hili.'),
    'title_not_here' => tr(context, "That title can't be given here.",
        'Cheo hicho hakiwezi kutolewa hapa.'),
    'person_not_eligible' => tr(
        context,
        'That title must go to someone from the right church.',
        'Cheo hicho lazima kipewe mtu wa kanisa husika.'),
    'already_holds' => tr(context, 'They already hold that title here.',
        'Tayari wanashikilia cheo hicho hapa.'),
    'external_not_allowed' => tr(
        context,
        'Only officer titles can go to someone without an account.',
        'Vyeo vya maafisa pekee vinaweza kupewa mtu asiye na akaunti.'),
    'name_required' =>
      tr(context, 'Please enter their name.', 'Tafadhali andika jina lao.'),
    'person_required' =>
      tr(context, 'Choose someone first.', 'Chagua mtu kwanza.'),
    'not_current' =>
      tr(context, 'That term has already ended.', 'Muda huo umeshaisha.'),
    'title_exists' => tr(context, 'There is already a title with that name.',
        'Tayari kuna cheo chenye jina hilo.'),
    'title_in_use' => tr(
        context,
        'Someone holds this title. End their term before removing it.',
        'Kuna anayeshikilia cheo hiki. Maliza muda wake kabla ya kukiondoa.'),
    'category_required' => tr(context, 'Choose a category.', 'Chagua kundi.'),
    'not_for_cells' =>
      tr(context, 'A cell has a leader only.', 'Seli ina kiongozi tu.'),
    'possible_duplicate' => tr(
        context,
        'Someone like this is already a member.',
        'Tayari kuna mshirika kama huyu.'),
    'owns_profile' => tr(context, 'They keep their own profile in the app.',
        'Wanasasisha wasifu wao wenyewe kwenye programu.'),
    'team_leader' => tr(
        context,
        'They lead this team. Make someone else its leader first.',
        'Wao ni kiongozi wa timu hii. Weka kiongozi mwingine kwanza.'),
    'relationship_required' =>
      tr(context, 'Choose how they are related.', 'Chagua uhusiano wao.'),
    'status_required' || 'not_suspended' => tr(
        context,
        "That change isn't possible for this member.",
        'Mabadiliko hayo hayawezekani kwa mshirika huyu.'),
    'not_yourself' => tr(context, "You can't change your own membership here.",
        'Huwezi kubadilisha ushirika wako mwenyewe hapa.'),
    'is_admin' => tr(context, 'They are an admin. Remove them as admin first.',
        'Wao ni msimamizi. Waondoe kwenye usimamizi kwanza.'),
    'reason_required' =>
      tr(context, 'Please give a reason.', 'Tafadhali toa sababu.'),
    'join_closed' => tr(context, "This team's leaders add its members.",
        'Viongozi wa timu hii huongeza washirika wake.'),
    'leave_not_allowed' => tr(
        context,
        "This team's leaders take members out. Ask one of them.",
        'Viongozi wa timu hii huwatoa washirika. Muulize mmoja wao.'),
    'cells_in_churches' =>
      tr(context, 'A cell belongs to a church.', 'Seli ni ya kanisa.'),
    'name_taken' => tr(context, 'That name is already used here.',
        'Jina hilo tayari linatumika hapa.'),
    'members_required' =>
      tr(context, 'Choose who moves.', 'Chagua wanaohamia.'),
    'not_in_cell' => tr(
        context,
        'Only members of this cell, other than its leader, can move.',
        'Washirika wa seli hii pekee, isipokuwa kiongozi wake, wanaweza kuhamia.'),
    'leader_required' => tr(context, 'Choose their leader from those who move.',
        'Chagua kiongozi wao kati ya wanaohamia.'),
    'committee_closed' => tr(
        context,
        'This committee is closed. Reopen it first.',
        'Kamati hii imefungwa. Ifungue tena kwanza.'),
    'church_level' => tr(
        context,
        'Churches are added through a church request, not here.',
        'Makanisa yanaongezwa kwa ombi la kanisa, si hapa.'),
    'no_level_below' => tr(context, 'There is no level below this one.',
        'Hakuna ngazi chini ya hii.'),
    'has_units' => tr(context, 'Move or close what is below it first.',
        'Hamisha au funga vilivyo chini yake kwanza.'),
    'is_church' => tr(context, "A church can't be closed here.",
        'Kanisa haliwezi kufungwa hapa.'),
    'wrong_level' => tr(
        context,
        'It can only move under a unit at the level above it.',
        'Linaweza kuhamia chini ya ngazi iliyo juu yake tu.'),
    'unit_closed' =>
      tr(context, 'That unit is closed.', 'Ngazi hiyo imefungwa.'),
    'not_declined' => tr(context, 'Only a declined transfer can be overridden.',
        'Uhamisho uliokataliwa pekee unaweza kubatilishwa.'),
    'transfer_pending' => tr(
        context,
        'They are already being moved to another church.',
        'Tayari wanahamishwa kwenda kanisa jingine.'),
    'reason_too_short' => tr(
        context,
        'Please give a reason of at least 10 characters.',
        'Tafadhali toa sababu ya angalau herufi 10.'),
    'church_not_allowed' => tr(
        context,
        'They can only move to another church in your organisation.',
        'Wanaweza kuhamia kanisa jingine la shirika lenu tu.'),
    'login_already_linked' || 'record_already_linked' => tr(
        context,
        'This record or sign-in is already linked to someone else.',
        'Kumbukumbu hii au akaunti hii tayari imeunganishwa na mtu mwingine.'),
    'organisation_not_set_up' => tr(
        context,
        'This organisation has no structure yet. Set up its levels first.',
        'Shirika hili halina muundo bado. Weka ngazi zake kwanza.'),
    'contact_required' => tr(context, 'Enter their email or phone number.',
        'Andika barua pepe au namba ya simu yake.'),
    _ => tr(context, 'Something went wrong. Please try again.',
        'Kuna hitilafu. Tafadhali jaribu tena.'),
  };
}

/// After sign-in (or on launch), takes the person to where they left off.
/// Returns false when the server could not be reached; the caller then
/// stays where it is (Home works offline with what it has).
Future<bool> continueOnboarding(BuildContext context) async {
  final session = OnboardingSession.instance;
  final OnboardingState? state;
  try {
    state = await OnboardingRepository.instance.myState();
  } catch (_) {
    return false;
  }
  if (!context.mounted) return false;
  if (state == null) return false;
  session.applyState(state);

  final route = nextOnboardingRoute(state, session.intent);
  context.goNamed(route);
  return true;
}

/// Where someone in [state] continues. Pure, so it can be tested.
String nextOnboardingRoute(OnboardingState state, OnboardingIntent intent) {
  // A claim waiting (or just decided) before they have their own record.
  if (!state.hasProfile) {
    return state.linkStatus == null
        ? OnbRoutes.basicProfile
        : OnbRoutes.linkStatus;
  }
  // The ChurchFleva team stands outside every church: their home is the
  // Admin hub, not "Find your church".
  if (state.isStaff &&
      state.membershipStatus == null &&
      state.churchStatus == null) {
    return AdminHubScreen.routeName;
  }
  // A church they asked to register, still under review or rejected.
  if (state.churchStatus != null &&
      state.membershipStatus != RequestStatus.approved) {
    return OnbRoutes.churchStatus;
  }
  switch (state.membershipStatus) {
    case null:
      return intent == OnboardingIntent.registerChurch
          ? OnbRoutes.createChurch
          : OnbRoutes.findChurch;
    case RequestStatus.pending:
    case RequestStatus.declined:
      return OnbRoutes.membership;
    case RequestStatus.approved:
      // Complete profile can wait; Home keeps offering it.
      return HomeRoute.routeName;
  }
}
