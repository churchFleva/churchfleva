import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import 'edit_outreach_subprogramme_widget.dart'
    show EditOutreachSubprogrammeWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditOutreachSubprogrammeModel
    extends FlutterFlowModel<EditOutreachSubprogrammeWidget> {
  ///  Local state fields for this component.

  EvangelismProgrammeStruct? subProgramm;
  void updateSubProgrammStruct(Function(EvangelismProgrammeStruct) updateFn) {
    updateFn(subProgramm ??= EvangelismProgrammeStruct());
  }

  ///  State fields for stateful widgets in this component.

  final formKey = GlobalKey<FormState>();
  // State field(s) for subprogram widget.
  FocusNode? subprogramFocusNode;
  TextEditingController? subprogramTextController;
  String? Function(BuildContext, String?)? subprogramTextControllerValidator;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<EvangelismSubProgrammesRow>? updateOutreachSubprogramme;
  // Stores action output result for [Backend Call - API (outReachSubProgrammes)] action in Button widget.
  ApiCallResponse? updatedSubProgrammes;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    subprogramFocusNode?.dispose();
    subprogramTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();
  }
}
