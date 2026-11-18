import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'leadership_position_widget.dart' show LeadershipPositionWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LeadershipPositionModel
    extends FlutterFlowModel<LeadershipPositionWidget> {
  ///  State fields for stateful widgets in this component.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Stores action output result for [Backend Call - API (leadershipPositions)] action in Button widget.
  ApiCallResponse? leadershipPositionInserted;
  // Stores action output result for [Backend Call - API (leadershipPositions)] action in Button widget.
  ApiCallResponse? leadershipPositionUpdated;
  // Stores action output result for [Backend Call - API (leadershipPositions)] action in Button widget.
  ApiCallResponse? leadershipPositionInserted2;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }
}
