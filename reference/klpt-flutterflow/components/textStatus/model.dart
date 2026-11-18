import '/components/text_status_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'text_status_widget.dart' show TextStatusWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class TextStatusModel extends FlutterFlowModel<TextStatusWidget> {
  ///  State fields for stateful widgets in this component.

  // Model for textStatus component.
  TextStatusModel? _textStatusModel1;
  TextStatusModel get textStatusModel1 =>
      _textStatusModel1 ??= TextStatusModel();

  // Model for textStatus component.
  TextStatusModel? _textStatusModel2;
  TextStatusModel get textStatusModel2 =>
      _textStatusModel2 ??= TextStatusModel();

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textStatusModel1.dispose();
    textStatusModel2.dispose();
  }
}
