import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/actions/actions.dart' as action_blocks;
import '/backend/schema/structs/index.dart';
import '/index.dart';
import 'test_widget.dart' show TestWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class TestModel extends FlutterFlowModel<TestWidget> {
  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (states)] action in Button widget.
  ApiCallResponse? states;
  // Stores action output result for [Backend Call - API (churches)] action in Button widget.
  ApiCallResponse? churches;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
