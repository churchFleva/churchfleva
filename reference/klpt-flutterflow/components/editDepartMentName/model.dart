import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'edit_depart_ment_name_widget.dart' show EditDepartMentNameWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditDepartMentNameModel
    extends FlutterFlowModel<EditDepartMentNameWidget> {
  ///  State fields for stateful widgets in this component.

  // State field(s) for editDptName widget.
  FocusNode? editDptNameFocusNode;
  TextEditingController? editDptNameTextController;
  String? Function(BuildContext, String?)? editDptNameTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    editDptNameFocusNode?.dispose();
    editDptNameTextController?.dispose();
  }
}
