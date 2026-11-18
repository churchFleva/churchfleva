import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_data_table.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'edit_schedule_instance_widget.dart' show EditScheduleInstanceWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditScheduleInstanceModel
    extends FlutterFlowModel<EditScheduleInstanceWidget> {
  ///  Local state fields for this page.

  List<String> participants = [];
  void addToParticipants(String item) => participants.add(item);
  void removeFromParticipants(String item) => participants.remove(item);
  void removeAtIndexFromParticipants(int index) => participants.removeAt(index);
  void insertAtIndexInParticipants(int index, String item) =>
      participants.insert(index, item);
  void updateParticipantsAtIndex(int index, Function(String) updateFn) =>
      participants[index] = updateFn(participants[index]);

  List<ScheduleInstanceTimetableStruct> timetable = [];
  void addToTimetable(ScheduleInstanceTimetableStruct item) =>
      timetable.add(item);
  void removeFromTimetable(ScheduleInstanceTimetableStruct item) =>
      timetable.remove(item);
  void removeAtIndexFromTimetable(int index) => timetable.removeAt(index);
  void insertAtIndexInTimetable(
          int index, ScheduleInstanceTimetableStruct item) =>
      timetable.insert(index, item);
  void updateTimetableAtIndex(
          int index, Function(ScheduleInstanceTimetableStruct) updateFn) =>
      timetable[index] = updateFn(timetable[index]);

  DateTime? sheduleStartTime;

  DateTime? sheduleEndTime;

  DateTime? timeTableStart;

  DateTime? timetableEnd;

  DateTime? scheduleDate;

  int index = 0;

  int? showParticipants = 0;

  double? lat;

  double? lng;

  List<int> oldTimetablesIds = [];
  void addToOldTimetablesIds(int item) => oldTimetablesIds.add(item);
  void removeFromOldTimetablesIds(int item) => oldTimetablesIds.remove(item);
  void removeAtIndexFromOldTimetablesIds(int index) =>
      oldTimetablesIds.removeAt(index);
  void insertAtIndexInOldTimetablesIds(int index, int item) =>
      oldTimetablesIds.insert(index, item);
  void updateOldTimetablesIdsAtIndex(int index, Function(int) updateFn) =>
      oldTimetablesIds[index] = updateFn(oldTimetablesIds[index]);

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // Stores action output result for [Backend Call - API (departments)] action in editScheduleInstance widget.
  ApiCallResponse? getDepartment;
  // Stores action output result for [Backend Call - API (groups)] action in editScheduleInstance widget.
  ApiCallResponse? getGroups;
  // Stores action output result for [Backend Call - API (cell)] action in editScheduleInstance widget.
  ApiCallResponse? getCelll;
  // State field(s) for scheduleType widget.
  int? scheduleTypeValue;
  FormFieldController<int>? scheduleTypeValueController;
  DateTime? datePicked1;
  // State field(s) for SelectDay widget.
  int? selectDayValue;
  FormFieldController<int>? selectDayValueController;
  // State field(s) for Schedulename widget.
  FocusNode? schedulenameFocusNode;
  TextEditingController? schedulenameTextController;
  String? Function(BuildContext, String?)? schedulenameTextControllerValidator;
  DateTime? datePicked2;
  DateTime? datePicked3;
  // State field(s) for isTimetableIncluded widget.
  bool? isTimetableIncludedValue;
  FormFieldController<bool>? isTimetableIncludedValueController;
  // State field(s) for PaginatedDataTable widget.
  final paginatedDataTableController =
      FlutterFlowDataTableController<ScheduleInstanceTimetableStruct>();
  // Stores action output result for [Backend Call - Delete Row(s)] action in Icon widget.
  List<ScheduleInstancesTimetableRow>? deleteInstanceTimeTable;
  DateTime? datePicked4;
  DateTime? datePicked5;
  // State field(s) for SessionName widget.
  FocusNode? sessionNameFocusNode;
  TextEditingController? sessionNameTextController;
  String? Function(BuildContext, String?)? sessionNameTextControllerValidator;
  // State field(s) for Characters widget.
  FocusNode? charactersFocusNode;
  TextEditingController? charactersTextController;
  String? Function(BuildContext, String?)? charactersTextControllerValidator;
  // State field(s) for selectParticipants widget.
  int? selectParticipantsValue;
  FormFieldController<int>? selectParticipantsValueController;
  // State field(s) for DptToParticipate widget.
  List<String>? dptToParticipateValue;
  FormFieldController<List<String>>? dptToParticipateValueController;
  // State field(s) for GroupsToParticipate widget.
  List<String>? groupsToParticipateValue;
  FormFieldController<List<String>>? groupsToParticipateValueController;
  // State field(s) for cellsToParticipate widget.
  List<String>? cellsToParticipateValue;
  FormFieldController<List<String>>? cellsToParticipateValueController;
  // State field(s) for isAttendancyTaken widget.
  bool? isAttendancyTakenValue;
  FormFieldController<bool>? isAttendancyTakenValueController;
  // State field(s) for attendancyLocation widget.
  int? attendancyLocationValue;
  FormFieldController<int>? attendancyLocationValueController;
  // State field(s) for attendancyDistance widget.
  FocusNode? attendancyDistanceFocusNode;
  TextEditingController? attendancyDistanceTextController;
  String? Function(BuildContext, String?)?
      attendancyDistanceTextControllerValidator;
  // Stores action output result for [Backend Call - Update Row(s)] action in createScheduleButton widget.
  List<SchedulesInstancesRow>? updatedScheduleInstances;
  // Stores action output result for [Backend Call - Update Row(s)] action in createScheduleButton widget.
  List<ScheduleInstancesTimetableRow>? updateTimetable;
  // Stores action output result for [Backend Call - Insert Row] action in createScheduleButton widget.
  ScheduleInstancesTimetableRow? createInstanceTimetable;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    schedulenameFocusNode?.dispose();
    schedulenameTextController?.dispose();

    paginatedDataTableController.dispose();
    sessionNameFocusNode?.dispose();
    sessionNameTextController?.dispose();

    charactersFocusNode?.dispose();
    charactersTextController?.dispose();

    attendancyDistanceFocusNode?.dispose();
    attendancyDistanceTextController?.dispose();
  }
}
