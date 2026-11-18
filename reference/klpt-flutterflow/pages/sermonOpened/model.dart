import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empt_roles_widget.dart';
import '/components/empty_listsimple_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/sermons/episode_views/episode_views_widget.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'sermon_opened_widget.dart' show SermonOpenedWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SermonOpenedModel extends FlutterFlowModel<SermonOpenedWidget> {
  ///  Local state fields for this page.

  SermonStruct? sermon;
  void updateSermonStruct(Function(SermonStruct) updateFn) {
    updateFn(sermon ??= SermonStruct());
  }

  List<EpisodeStruct> episodes = [];
  void addToEpisodes(EpisodeStruct item) => episodes.add(item);
  void removeFromEpisodes(EpisodeStruct item) => episodes.remove(item);
  void removeAtIndexFromEpisodes(int index) => episodes.removeAt(index);
  void insertAtIndexInEpisodes(int index, EpisodeStruct item) =>
      episodes.insert(index, item);
  void updateEpisodesAtIndex(int index, Function(EpisodeStruct) updateFn) =>
      episodes[index] = updateFn(episodes[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (episodes)] action in sermonOpened widget.
  ApiCallResponse? eppisodes;
  // Stores action output result for [Backend Call - API (episodeView)] action in sermonOpened widget.
  ApiCallResponse? episodeViewers;
  // Stores action output result for [Backend Call - Query Rows] action in sermonOpened widget.
  List<SermonViewsRow>? isUserViewed4;
  // Stores action output result for [Backend Call - Insert Row] action in sermonOpened widget.
  SermonViewsRow? addViewer4;
  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController1;

  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController2;

  // State field(s) for DropDown widget.
  String? dropDownValue1;
  FormFieldController<String>? dropDownValueController1;
  // State field(s) for DropDown widget.
  String? dropDownValue2;
  FormFieldController<String>? dropDownValueController2;
  // State field(s) for PageView widget.
  PageController? pageViewController;

  int get pageViewCurrentIndex => pageViewController != null &&
          pageViewController!.hasClients &&
          pageViewController!.page != null
      ? pageViewController!.page!.round()
      : 0;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Stores action output result for [Backend Call - Query Rows] action in Container widget.
  List<EpisodeViewsRow>? isUserViewed;
  // Stores action output result for [Backend Call - Insert Row] action in Container widget.
  EpisodeViewsRow? addViewer;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<EpisodesRow>? deleteEpisodeCopy;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
  }

  @override
  void dispose() {
    tabBarController?.dispose();
    expandableExpandableController1.dispose();
    expandableExpandableController2.dispose();
    emptyStateDynamicModel1.dispose();
    textFieldFocusNode?.dispose();
    textController?.dispose();

    emptyStateDynamicModel2.dispose();
  }
}
