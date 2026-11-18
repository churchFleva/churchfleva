import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_timer.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import 'check_in_widget.dart' show CheckInWidget;
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CheckInModel extends FlutterFlowModel<CheckInWidget> {
  ///  Local state fields for this component.

  int? startTimeDifference;

  int? endTimeDifference;

  int calculatedDistance = 0;

  ScheduleAttendancyStruct? userAttendacy;
  void updateUserAttendacyStruct(Function(ScheduleAttendancyStruct) updateFn) {
    updateFn(userAttendacy ??= ScheduleAttendancyStruct());
  }

  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Custom Action - getDistance] action in CheckIn widget.
  int? distance;
  // State field(s) for Timer widget.
  final timerInitialTimeMs = 0;
  int timerMilliseconds = 0;
  String timerValue = StopWatchTimer.getDisplayTime(0, milliSecond: false);
  FlutterFlowTimerController timerController =
      FlutterFlowTimerController(StopWatchTimer(mode: StopWatchMode.countDown));

  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  ScheduleAttendanceRow? addAttendancy;
  // Stores action output result for [Backend Call - API (scheduleAttendancy)] action in Button widget.
  ApiCallResponse? updatedAttendance;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    timerController.dispose();
  }
}
