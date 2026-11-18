import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empt_roles_widget.dart';
import '/components/empty_listsimple_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/sermons/sermon_views/sermon_views_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'sermons_home_widget.dart' show SermonsHomeWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SermonsHomeModel extends FlutterFlowModel<SermonsHomeWidget> {
  ///  Local state fields for this page.

  List<String> view = [];
  void addToView(String item) => view.add(item);
  void removeFromView(String item) => view.remove(item);
  void removeAtIndexFromView(int index) => view.removeAt(index);
  void insertAtIndexInView(int index, String item) => view.insert(index, item);
  void updateViewAtIndex(int index, Function(String) updateFn) =>
      view[index] = updateFn(view[index]);

  bool? isBroadcasted;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (Sermons)] action in SermonsHome widget.
  ApiCallResponse? allSermons;
  // Stores action output result for [Backend Call - API (sermonsViews)] action in SermonsHome widget.
  ApiCallResponse? sermonsViewers;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // State field(s) for localChurch widget.
  TabController? localChurchController;
  int get localChurchCurrentIndex =>
      localChurchController != null ? localChurchController!.index : 0;
  int get localChurchPreviousIndex =>
      localChurchController != null ? localChurchController!.previousIndex : 0;

  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon;
  // Stores action output result for [Backend Call - API (Sermons)] action in IconButton widget.
  ApiCallResponse? allSermons1;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed2;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer2;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon2;
  // Stores action output result for [Backend Call - API (Sermons)] action in IconButton widget.
  ApiCallResponse? allSermons2;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed3;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer3;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon3;
  // Stores action output result for [Backend Call - API (Sermons)] action in IconButton widget.
  ApiCallResponse? allSermons3;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed5;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer5;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon5;
  // Stores action output result for [Backend Call - API (Sermons)] action in IconButton widget.
  ApiCallResponse? allSermons5;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed4;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer4;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon4;
  // Stores action output result for [Backend Call - API (Sermons)] action in IconButton widget.
  ApiCallResponse? allSermons4;
  // State field(s) for BroadcastedSermons widget.
  TabController? broadcastedSermonsController;
  int get broadcastedSermonsCurrentIndex => broadcastedSermonsController != null
      ? broadcastedSermonsController!.index
      : 0;
  int get broadcastedSermonsPreviousIndex =>
      broadcastedSermonsController != null
          ? broadcastedSermonsController!.previousIndex
          : 0;

  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewedBroadccasted;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewerBroadcasted;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermonBrooadcasted;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed2BroadCasted;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer2BroadCasted;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon2Broadcasted;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed3Broadcasted;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer3Broadcasted;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon3Broadcasted;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed5Broadcasted;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer5Broadcasted;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon5Broadcasted;
  // Stores action output result for [Backend Call - Query Rows] action in Row widget.
  List<SermonViewsRow>? isUserViewed4Broadcasted;
  // Stores action output result for [Backend Call - Insert Row] action in Row widget.
  SermonViewsRow? addViewer4Broadcasted;
  // Stores action output result for [Backend Call - Delete Row(s)] action in IconButton widget.
  List<SermonsRow>? deleteSermon4Broadcasted;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    localChurchController?.dispose();
    broadcastedSermonsController?.dispose();
  }
}
