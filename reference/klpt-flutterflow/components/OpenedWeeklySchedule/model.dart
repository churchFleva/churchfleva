import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/schedule/schedule_time_table/schedule_time_table_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'opened_weekly_schedule_widget.dart' show OpenedWeeklyScheduleWidget;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class OpenedWeeklyScheduleModel
    extends FlutterFlowModel<OpenedWeeklyScheduleWidget> {
  ///  Local state fields for this component.

  List<SchedulesStruct> schedules = [];
  void addToSchedules(SchedulesStruct item) => schedules.add(item);
  void removeFromSchedules(SchedulesStruct item) => schedules.remove(item);
  void removeAtIndexFromSchedules(int index) => schedules.removeAt(index);
  void insertAtIndexInSchedules(int index, SchedulesStruct item) =>
      schedules.insert(index, item);
  void updateSchedulesAtIndex(int index, Function(SchedulesStruct) updateFn) =>
      schedules[index] = updateFn(schedules[index]);

  List<ScheduleTimetableStruct> scheduleTimeTable = [];
  void addToScheduleTimeTable(ScheduleTimetableStruct item) =>
      scheduleTimeTable.add(item);
  void removeFromScheduleTimeTable(ScheduleTimetableStruct item) =>
      scheduleTimeTable.remove(item);
  void removeAtIndexFromScheduleTimeTable(int index) =>
      scheduleTimeTable.removeAt(index);
  void insertAtIndexInScheduleTimeTable(
          int index, ScheduleTimetableStruct item) =>
      scheduleTimeTable.insert(index, item);
  void updateScheduleTimeTableAtIndex(
          int index, Function(ScheduleTimetableStruct) updateFn) =>
      scheduleTimeTable[index] = updateFn(scheduleTimeTable[index]);

  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Backend Call - Delete Row(s)] action in edit widget.
  List<SchedulesRow>? deletingSchedule;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
