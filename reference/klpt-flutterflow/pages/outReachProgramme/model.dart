import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/evangilism/edit_outreach_programme/edit_outreach_programme_widget.dart';
import '/evangilism/edit_outreach_subprogramme/edit_outreach_subprogramme_widget.dart';
import '/flutter_flow/flutter_flow_charts.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/statistics/commitment_staus/commitment_staus_widget.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'out_reach_programme_widget.dart' show OutReachProgrammeWidget;
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class OutReachProgrammeModel extends FlutterFlowModel<OutReachProgrammeWidget> {
  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (outreachProgrammes)] action in outReachProgramme widget.
  ApiCallResponse? getOutReachProgrammes;
  // Stores action output result for [Backend Call - API (outReachSubProgrammes)] action in outReachProgramme widget.
  ApiCallResponse? getOutReachSubProgrammes;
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

  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<EvangelismProgrammesRow>? deleteSubprogrammme;
  // Stores action output result for [Backend Call - API (outreachProgrammes)] action in IconButton widget.
  ApiCallResponse? updatedProgrammes;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<EvangelismSubProgrammesRow>? deletingsubprogramme;
  // Stores action output result for [Backend Call - API (outReachSubProgrammes)] action in IconButton widget.
  ApiCallResponse? updatedSubprogrammws;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    tabBarController?.dispose();
  }
}
