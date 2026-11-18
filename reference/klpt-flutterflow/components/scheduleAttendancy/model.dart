import '/backend/schema/structs/index.dart';
import '/components/empty_listsimple_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/schedule/schedule_permission_reason/schedule_permission_reason_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'schedule_attendancy_widget.dart' show ScheduleAttendancyWidget;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ScheduleAttendancyModel
    extends FlutterFlowModel<ScheduleAttendancyWidget> {
  ///  Local state fields for this component.

  List<String> participants = [];
  void addToParticipants(String item) => participants.add(item);
  void removeFromParticipants(String item) => participants.remove(item);
  void removeAtIndexFromParticipants(int index) => participants.removeAt(index);
  void insertAtIndexInParticipants(int index, String item) =>
      participants.insert(index, item);
  void updateParticipantsAtIndex(int index, Function(String) updateFn) =>
      participants[index] = updateFn(participants[index]);

  List<String> usersID = [];
  void addToUsersID(String item) => usersID.add(item);
  void removeFromUsersID(String item) => usersID.remove(item);
  void removeAtIndexFromUsersID(int index) => usersID.removeAt(index);
  void insertAtIndexInUsersID(int index, String item) =>
      usersID.insert(index, item);
  void updateUsersIDAtIndex(int index, Function(String) updateFn) =>
      usersID[index] = updateFn(usersID[index]);

  ///  State fields for stateful widgets in this component.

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

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    tabBarController?.dispose();
  }
}
