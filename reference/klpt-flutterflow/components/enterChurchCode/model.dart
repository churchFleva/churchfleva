import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'enter_church_code_widget.dart' show EnterChurchCodeWidget;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EnterChurchCodeModel extends FlutterFlowModel<EnterChurchCodeWidget> {
  ///  State fields for stateful widgets in this component.

  final formKey = GlobalKey<FormState>();
  // State field(s) for churchCode widget.
  FocusNode? churchCodeFocusNode;
  TextEditingController? churchCodeTextController;
  String? Function(BuildContext, String?)? churchCodeTextControllerValidator;
  String? _churchCodeTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'dekjcnjj' /* Enter church code here is requ... */,
      );
    }

    return null;
  }

  @override
  void initState(BuildContext context) {
    churchCodeTextControllerValidator = _churchCodeTextControllerValidator;
  }

  @override
  void dispose() {
    churchCodeFocusNode?.dispose();
    churchCodeTextController?.dispose();
  }
}
