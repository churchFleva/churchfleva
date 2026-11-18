import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_button_tabbar.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/news/shimmer_broadcasted_news/shimmer_broadcasted_news_widget.dart';
import '/news/shimmer_local_church_news/shimmer_local_church_news_widget.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'news_home_widget.dart' show NewsHomeWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

class NewsHomeModel extends FlutterFlowModel<NewsHomeWidget> {
  ///  Local state fields for this page.

  bool? isLoading;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (news)] action in NewsHome widget.
  ApiCallResponse? getNews;
  // Stores action output result for [Backend Call - API (newsComments)] action in NewsHome widget.
  ApiCallResponse? newsComments;
  // Stores action output result for [Backend Call - API (newsCommentsReplies)] action in NewsHome widget.
  ApiCallResponse? commentReplies;
  // Stores action output result for [Backend Call - Query Rows] action in NewsHome widget.
  List<NewsViewersRow>? getviewers;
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

  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<NewsRow>? deleteNewslocal;
  // Stores action output result for [Backend Call - API (news)] action in Container widget.
  ApiCallResponse? updatedNews;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for shimmerLocalChurchNews component.
  late ShimmerLocalChurchNewsModel shimmerLocalChurchNewsModel;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<NewsRow>? deleteNewsCopy;
  // Stores action output result for [Backend Call - API (news)] action in Container widget.
  ApiCallResponse? updatedNewsBroad;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for shimmerBroadcastedNews component.
  late ShimmerBroadcastedNewsModel shimmerBroadcastedNewsModel;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmerLocalChurchNewsModel =
        createModel(context, () => ShimmerLocalChurchNewsModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    shimmerBroadcastedNewsModel =
        createModel(context, () => ShimmerBroadcastedNewsModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    tabBarController?.dispose();
    emptyStateDynamicModel1.dispose();
    shimmerLocalChurchNewsModel.dispose();
    emptyStateDynamicModel2.dispose();
    shimmerBroadcastedNewsModel.dispose();
  }
}
