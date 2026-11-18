import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'select_leader_widget.dart' show SelectLeaderWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SelectLeaderModel extends FlutterFlowModel<SelectLeaderWidget> {
  ///  Local state fields for this component.

  int checkedIndex = -1;

  String? selectedUserID;

  ///  State fields for stateful widgets in this component.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // State field(s) for activeCheckbox widget.
  Map<UsersStruct, bool> activeCheckboxValueMap = {};
  List<UsersStruct> get activeCheckboxCheckedItems =>
      activeCheckboxValueMap.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

  // State field(s) for inactiveCheckbox widget.
  Map<UsersStruct, bool> inactiveCheckboxValueMap = {};
  List<UsersStruct> get inactiveCheckboxCheckedItems =>
      inactiveCheckboxValueMap.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

  // Stores action output result for [Backend Call - API (allLeaders)] action in Button widget.
  ApiCallResponse? getAllLeadersUpdated;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }
}
