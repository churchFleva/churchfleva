import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/atendancyresponce_widget.dart';
import '/components/filled_permission_note_widget.dart';
import '/components/marked_attendancy_responce_widget.dart';
import '/components/permission_note_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'mark_attendancy_widget.dart' show MarkAttendancyWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MarkAttendancyModel extends FlutterFlowModel<MarkAttendancyWidget> {
  ///  Local state fields for this component.

  List<String> participants = [];
  void addToParticipants(String item) => participants.add(item);
  void removeFromParticipants(String item) => participants.remove(item);
  void removeAtIndexFromParticipants(int index) => participants.removeAt(index);
  void insertAtIndexInParticipants(int index, String item) =>
      participants.insert(index, item);
  void updateParticipantsAtIndex(int index, Function(String) updateFn) =>
      participants[index] = updateFn(participants[index]);

  bool? allParticipants;

  List<ScheduleAttendancyStruct> attendancy = [];
  void addToAttendancy(ScheduleAttendancyStruct item) => attendancy.add(item);
  void removeFromAttendancy(ScheduleAttendancyStruct item) =>
      attendancy.remove(item);
  void removeAtIndexFromAttendancy(int index) => attendancy.removeAt(index);
  void insertAtIndexInAttendancy(int index, ScheduleAttendancyStruct item) =>
      attendancy.insert(index, item);
  void updateAttendancyAtIndex(
          int index, Function(ScheduleAttendancyStruct) updateFn) =>
      attendancy[index] = updateFn(attendancy[index]);

  List<String> requiredMembers = [];
  void addToRequiredMembers(String item) => requiredMembers.add(item);
  void removeFromRequiredMembers(String item) => requiredMembers.remove(item);
  void removeAtIndexFromRequiredMembers(int index) =>
      requiredMembers.removeAt(index);
  void insertAtIndexInRequiredMembers(int index, String item) =>
      requiredMembers.insert(index, item);
  void updateRequiredMembersAtIndex(int index, Function(String) updateFn) =>
      requiredMembers[index] = updateFn(requiredMembers[index]);

  List<UserDptGrpCellFamStruct> membersDptCellGrps = [];
  void addToMembersDptCellGrps(UserDptGrpCellFamStruct item) =>
      membersDptCellGrps.add(item);
  void removeFromMembersDptCellGrps(UserDptGrpCellFamStruct item) =>
      membersDptCellGrps.remove(item);
  void removeAtIndexFromMembersDptCellGrps(int index) =>
      membersDptCellGrps.removeAt(index);
  void insertAtIndexInMembersDptCellGrps(
          int index, UserDptGrpCellFamStruct item) =>
      membersDptCellGrps.insert(index, item);
  void updateMembersDptCellGrpsAtIndex(
          int index, Function(UserDptGrpCellFamStruct) updateFn) =>
      membersDptCellGrps[index] = updateFn(membersDptCellGrps[index]);

  int index = 0;

  List<String> userIDs = [];
  void addToUserIDs(String item) => userIDs.add(item);
  void removeFromUserIDs(String item) => userIDs.remove(item);
  void removeAtIndexFromUserIDs(int index) => userIDs.removeAt(index);
  void insertAtIndexInUserIDs(int index, String item) =>
      userIDs.insert(index, item);
  void updateUserIDsAtIndex(int index, Function(String) updateFn) =>
      userIDs[index] = updateFn(userIDs[index]);

  List<String> marking = [];
  void addToMarking(String item) => marking.add(item);
  void removeFromMarking(String item) => marking.remove(item);
  void removeAtIndexFromMarking(int index) => marking.removeAt(index);
  void insertAtIndexInMarking(int index, String item) =>
      marking.insert(index, item);
  void updateMarkingAtIndex(int index, Function(String) updateFn) =>
      marking[index] = updateFn(marking[index]);

  List<ScheduleAttendancyStruct> filledAttendancy = [];
  void addToFilledAttendancy(ScheduleAttendancyStruct item) =>
      filledAttendancy.add(item);
  void removeFromFilledAttendancy(ScheduleAttendancyStruct item) =>
      filledAttendancy.remove(item);
  void removeAtIndexFromFilledAttendancy(int index) =>
      filledAttendancy.removeAt(index);
  void insertAtIndexInFilledAttendancy(
          int index, ScheduleAttendancyStruct item) =>
      filledAttendancy.insert(index, item);
  void updateFilledAttendancyAtIndex(
          int index, Function(ScheduleAttendancyStruct) updateFn) =>
      filledAttendancy[index] = updateFn(filledAttendancy[index]);

  ///  State fields for stateful widgets in this component.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Models for atendancyresponce dynamic component.
  late FlutterFlowDynamicModels<AtendancyresponceModel> atendancyresponceModels;
  // Models for permissionNote dynamic component.
  late FlutterFlowDynamicModels<PermissionNoteModel> permissionNoteModels;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  ScheduleAttendanceRow? markAttendancy;

  @override
  void initState(BuildContext context) {
    atendancyresponceModels =
        FlutterFlowDynamicModels(() => AtendancyresponceModel());
    permissionNoteModels =
        FlutterFlowDynamicModels(() => PermissionNoteModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    atendancyresponceModels.dispose();
    permissionNoteModels.dispose();
  }
}
