import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/complete_church_setup_widget.dart';
import '/components/complete_profile_widget.dart';
import '/components/daily_message_shimmering_widget.dart';
import '/components/edit_daily_message_widget.dart';
import '/components/empty_daily_message_widget.dart';
import '/components/empty_sermons_widget.dart';
import '/components/sermon_shimmering_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/components/user_with_just_username_widget.dart';
import '/daily_message/daily_message_opened/daily_message_opened_widget.dart';
import '/daily_message/daily_message_views/daily_message_views_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_language_selector.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/sermons/sermon_views/sermon_views_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'guest_home_page_widget.dart' show GuestHomePageWidget;
import 'package:badges/badges.dart' as badges;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:styled_divider/styled_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class GuestHomePageModel extends FlutterFlowModel<GuestHomePageWidget> {
  ///  Local state fields for this page.

  List<UsersStruct> hh = [];
  void addToHh(UsersStruct item) => hh.add(item);
  void removeFromHh(UsersStruct item) => hh.remove(item);
  void removeAtIndexFromHh(int index) => hh.removeAt(index);
  void insertAtIndexInHh(int index, UsersStruct item) => hh.insert(index, item);
  void updateHhAtIndex(int index, Function(UsersStruct) updateFn) =>
      hh[index] = updateFn(hh[index]);

  bool? dailyMessagesNotLoaded;

  List<DailyMessagesStruct> todaysDailyMessages = [];
  void addToTodaysDailyMessages(DailyMessagesStruct item) =>
      todaysDailyMessages.add(item);
  void removeFromTodaysDailyMessages(DailyMessagesStruct item) =>
      todaysDailyMessages.remove(item);
  void removeAtIndexFromTodaysDailyMessages(int index) =>
      todaysDailyMessages.removeAt(index);
  void insertAtIndexInTodaysDailyMessages(
          int index, DailyMessagesStruct item) =>
      todaysDailyMessages.insert(index, item);
  void updateTodaysDailyMessagesAtIndex(
          int index, Function(DailyMessagesStruct) updateFn) =>
      todaysDailyMessages[index] = updateFn(todaysDailyMessages[index]);

  bool? sermonViewsNotLoaded;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (churches)] action in guestHomePage widget.
  ApiCallResponse? allChurches;
  // Stores action output result for [Backend Call - API (allLeaders)] action in guestHomePage widget.
  ApiCallResponse? getAllLeaders;
  // Stores action output result for [Backend Call - API (Sermons)] action in guestHomePage widget.
  ApiCallResponse? getSermons;
  // Stores action output result for [Backend Call - API (SermonViewSlider)] action in guestHomePage widget.
  ApiCallResponse? sermonSlider;
  // Stores action output result for [Backend Call - API (sermonsViews)] action in guestHomePage widget.
  ApiCallResponse? sermonsViews;
  // Stores action output result for [Backend Call - API (dailyMessages)] action in guestHomePage widget.
  ApiCallResponse? dailyMessagesApi;
  // Stores action output result for [Backend Call - API (dailyMessageView)] action in guestHomePage widget.
  ApiCallResponse? messageView;
  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController1;
  int carouselCurrentIndex1 = 1;

  // Stores action output result for [Backend Call - Query Rows] action in Container widget.
  List<SermonViewsRow>? isUserViewed;
  // Stores action output result for [Backend Call - Insert Row] action in Container widget.
  SermonViewsRow? addViewer;
  // Model for sermonShimmering component.
  late SermonShimmeringModel sermonShimmeringModel;
  // Model for emptySermons component.
  late EmptySermonsModel emptySermonsModel;
  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController2;
  int carouselCurrentIndex2 = 1;

  // Stores action output result for [Backend Call - Query Rows] action in Column widget.
  List<DailyMessagesViewsRow>? messageViews;
  // Stores action output result for [Backend Call - Insert Row] action in Column widget.
  DailyMessagesViewsRow? addViewer2;
  // Stores action output result for [Backend Call - API (dailyMessageView)] action in Column widget.
  ApiCallResponse? dailyMessageViewer;
  // Model for emptyDailyMessage component.
  late EmptyDailyMessageModel emptyDailyMessageModel;
  // Model for dailyMessageShimmering component.
  late DailyMessageShimmeringModel dailyMessageShimmeringModel;
  // Model for userProfileWithoutRoles component.
  late UserProfileWithoutRolesModel userProfileWithoutRolesModel;

  @override
  void initState(BuildContext context) {
    sermonShimmeringModel = createModel(context, () => SermonShimmeringModel());
    emptySermonsModel = createModel(context, () => EmptySermonsModel());
    emptyDailyMessageModel =
        createModel(context, () => EmptyDailyMessageModel());
    dailyMessageShimmeringModel =
        createModel(context, () => DailyMessageShimmeringModel());
    userProfileWithoutRolesModel =
        createModel(context, () => UserProfileWithoutRolesModel());
  }

  @override
  void dispose() {
    sermonShimmeringModel.dispose();
    emptySermonsModel.dispose();
    emptyDailyMessageModel.dispose();
    dailyMessageShimmeringModel.dispose();
    userProfileWithoutRolesModel.dispose();
  }
}
