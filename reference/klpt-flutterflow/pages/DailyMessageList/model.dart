import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/create_daily_message_widget.dart';
import '/components/edit_daily_message_widget.dart';
import '/daily_message/daily_message_opened/daily_message_opened_widget.dart';
import '/daily_message/daily_message_views/daily_message_views_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'daily_message_list_widget.dart' show DailyMessageListWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DailyMessageListModel extends FlutterFlowModel<DailyMessageListWidget> {
  ///  Local state fields for this page.

  int dailyMessagefilter = 0;

  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Stores action output result for [Backend Call - Query Rows] action in Column widget.
  List<DailyMessagesViewsRow>? messageViews2;
  // Stores action output result for [Backend Call - Insert Row] action in Column widget.
  DailyMessagesViewsRow? addViewer2;
  // Stores action output result for [Backend Call - API (dailyMessageView)] action in Column widget.
  ApiCallResponse? dailyMessageNew;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }
}
