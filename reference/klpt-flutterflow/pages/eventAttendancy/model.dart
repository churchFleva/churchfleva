import '/backend/schema/structs/index.dart';
import '/event/shimme_event_attendancy/shimme_event_attendancy_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'event_attendancy_widget.dart' show EventAttendancyWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EventAttendancyModel extends FlutterFlowModel<EventAttendancyWidget> {
  ///  State fields for stateful widgets in this page.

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

  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for shimmeEventAttendancy component.
  late ShimmeEventAttendancyModel shimmeEventAttendancyModel1;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for shimmeEventAttendancy component.
  late ShimmeEventAttendancyModel shimmeEventAttendancyModel2;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel3;
  // Model for shimmeEventAttendancy component.
  late ShimmeEventAttendancyModel shimmeEventAttendancyModel3;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmeEventAttendancyModel1 =
        createModel(context, () => ShimmeEventAttendancyModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmeEventAttendancyModel2 =
        createModel(context, () => ShimmeEventAttendancyModel());
    emptyStateDynamicModel3 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmeEventAttendancyModel3 =
        createModel(context, () => ShimmeEventAttendancyModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    tabBarController?.dispose();
    emptyStateDynamicModel1.dispose();
    shimmeEventAttendancyModel1.dispose();
    emptyStateDynamicModel2.dispose();
    shimmeEventAttendancyModel2.dispose();
    emptyStateDynamicModel3.dispose();
    shimmeEventAttendancyModel3.dispose();
  }
}
