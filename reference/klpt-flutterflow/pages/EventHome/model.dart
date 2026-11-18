import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/event/shimmer_local_church_events/shimmer_local_church_events_widget.dart';
import '/event/shimmering_broadcasted_events/shimmering_broadcasted_events_widget.dart';
import '/flutter_flow/flutter_flow_button_tabbar.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'event_home_widget.dart' show EventHomeWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

class EventHomeModel extends FlutterFlowModel<EventHomeWidget> {
  ///  Local state fields for this page.

  bool? isLoaded;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (events)] action in EventHome widget.
  ApiCallResponse? getAllEvents;
  // Stores action output result for [Backend Call - API (eventAttendancyResponce)] action in EventHome widget.
  ApiCallResponse? eventAttendancyResponce;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<EventsRow>? deleteEvent;
  // Stores action output result for [Backend Call - API (events)] action in Container widget.
  ApiCallResponse? getEventsAfterDeleting;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for shimmerLocalChurchEvents component.
  late ShimmerLocalChurchEventsModel shimmerLocalChurchEventsModel;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<EventsRow>? deleteBroadCastedEvent;
  // Stores action output result for [Backend Call - API (events)] action in Container widget.
  ApiCallResponse? getEVENTaFTEReVENT;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for shimmeringBroadcastedEvents component.
  late ShimmeringBroadcastedEventsModel shimmeringBroadcastedEventsModel;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmerLocalChurchEventsModel =
        createModel(context, () => ShimmerLocalChurchEventsModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmeringBroadcastedEventsModel =
        createModel(context, () => ShimmeringBroadcastedEventsModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    tabBarController?.dispose();
    emptyStateDynamicModel1.dispose();
    shimmerLocalChurchEventsModel.dispose();
    emptyStateDynamicModel2.dispose();
    shimmeringBroadcastedEventsModel.dispose();
  }
}
