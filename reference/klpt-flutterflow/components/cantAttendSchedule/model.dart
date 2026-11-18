import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'cant_attend_schedule_widget.dart' show CantAttendScheduleWidget;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CantAttendScheduleModel
    extends FlutterFlowModel<CantAttendScheduleWidget> {
  ///  State fields for stateful widgets in this component.

  // State field(s) for permission widget.
  FocusNode? permissionFocusNode;
  TextEditingController? permissionTextController;
  String? Function(BuildContext, String?)? permissionTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  ScheduleAttendanceRow? addPermissionNote;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    permissionFocusNode?.dispose();
    permissionTextController?.dispose();
  }
}
