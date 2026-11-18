import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/cant_attend_schedule_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/schedule/check_in/check_in_widget.dart';
import '/schedule/mark_attendancy/mark_attendancy_widget.dart';
import '/schedule/opened_weekly_schedule/opened_weekly_schedule_widget.dart';
import '/schedule/schedule_attendancy/schedule_attendancy_widget.dart';
import '/schedule/schedule_instance_timetable/schedule_instance_timetable_widget.dart';
import '/schedule/schedule_time_table/schedule_time_table_widget.dart';
import '/schedule/schedules_shimmering/schedules_shimmering_widget.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'schedules_home_widget.dart' show SchedulesHomeWidget;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SchedulesHomeModel extends FlutterFlowModel<SchedulesHomeWidget> {
  ///  Local state fields for this page.

  List<UserDptGrpCellFamStruct> membersCellGrpDpt = [];
  void addToMembersCellGrpDpt(UserDptGrpCellFamStruct item) =>
      membersCellGrpDpt.add(item);
  void removeFromMembersCellGrpDpt(UserDptGrpCellFamStruct item) =>
      membersCellGrpDpt.remove(item);
  void removeAtIndexFromMembersCellGrpDpt(int index) =>
      membersCellGrpDpt.removeAt(index);
  void insertAtIndexInMembersCellGrpDpt(
          int index, UserDptGrpCellFamStruct item) =>
      membersCellGrpDpt.insert(index, item);
  void updateMembersCellGrpDptAtIndex(
          int index, Function(UserDptGrpCellFamStruct) updateFn) =>
      membersCellGrpDpt[index] = updateFn(membersCellGrpDpt[index]);

  List<String> partipants = [];
  void addToPartipants(String item) => partipants.add(item);
  void removeFromPartipants(String item) => partipants.remove(item);
  void removeAtIndexFromPartipants(int index) => partipants.removeAt(index);
  void insertAtIndexInPartipants(int index, String item) =>
      partipants.insert(index, item);
  void updatePartipantsAtIndex(int index, Function(String) updateFn) =>
      partipants[index] = updateFn(partipants[index]);

  bool? isLoaded;

  ChurchSchedules? scheduleType = ChurchSchedules.today;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (scheduleInstances)] action in schedulesHome widget.
  ApiCallResponse? scheduleInstances;
  // Stores action output result for [Backend Call - API (scheduleInstanceTimetable)] action in schedulesHome widget.
  ApiCallResponse? instanceTimetable;
  // Stores action output result for [Backend Call - API (scheduleAttendancy)] action in schedulesHome widget.
  ApiCallResponse? scheduleAttendancy;
  // Stores action output result for [Backend Call - API (schedules)] action in schedulesHome widget.
  ApiCallResponse? schedules;
  // Stores action output result for [Backend Call - API (scheduleTimetable)] action in schedulesHome widget.
  ApiCallResponse? scheduleTimetable;
  // Stores action output result for [Backend Call - API (userDeptGrpCellFam)] action in schedulesHome widget.
  ApiCallResponse? userdgcf;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for schedulesShimmering component.
  late SchedulesShimmeringModel schedulesShimmeringModel1;
  // Stores action output result for [Backend Call - Delete Row(s)] action in edit widget.
  List<SchedulesRow>? deletingSchedule;
  // Stores action output result for [Backend Call - API (schedules)] action in edit widget.
  ApiCallResponse? updatedSchedules;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for schedulesShimmering component.
  late SchedulesShimmeringModel schedulesShimmeringModel2;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel3;
  // Model for schedulesShimmering component.
  late SchedulesShimmeringModel schedulesShimmeringModel3;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel4;
  // Model for schedulesShimmering component.
  late SchedulesShimmeringModel schedulesShimmeringModel4;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    schedulesShimmeringModel1 =
        createModel(context, () => SchedulesShimmeringModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    schedulesShimmeringModel2 =
        createModel(context, () => SchedulesShimmeringModel());
    emptyStateDynamicModel3 =
        createModel(context, () => EmptyStateDynamicModel());
    schedulesShimmeringModel3 =
        createModel(context, () => SchedulesShimmeringModel());
    emptyStateDynamicModel4 =
        createModel(context, () => EmptyStateDynamicModel());
    schedulesShimmeringModel4 =
        createModel(context, () => SchedulesShimmeringModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    emptyStateDynamicModel1.dispose();
    schedulesShimmeringModel1.dispose();
    emptyStateDynamicModel2.dispose();
    schedulesShimmeringModel2.dispose();
    emptyStateDynamicModel3.dispose();
    schedulesShimmeringModel3.dispose();
    emptyStateDynamicModel4.dispose();
    schedulesShimmeringModel4.dispose();
  }
}
