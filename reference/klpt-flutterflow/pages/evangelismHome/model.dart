import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/assign_church_member_widget.dart';
import '/components/gospel_leads_shimmering_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'evangelism_home_widget.dart' show EvangelismHomeWidget;
import 'package:styled_divider/styled_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class EvangelismHomeModel extends FlutterFlowModel<EvangelismHomeWidget> {
  ///  Local state fields for this page.

  int? programmeId;

  int? commitmentStatusId;

  DateTime? startDate;

  DateTime? endDate;

  int? subProgrammeId;

  int? stateid;

  int? churchId;

  int? programmeCategory;

  int? genderId;

  int? maritalStatusId;

  int? ageGroupId;

  bool? gospelLeadLoaded;

  bool? filterisOn;

  bool? showFilterButton;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (gospelLeads)] action in evangelismHome widget.
  ApiCallResponse? getGospelLeads;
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

  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for gospelLeadsShimmering component.
  late GospelLeadsShimmeringModel gospelLeadsShimmeringModel1;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for gospelLeadsShimmering component.
  late GospelLeadsShimmeringModel gospelLeadsShimmeringModel2;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel3;
  // Model for gospelLeadsShimmering component.
  late GospelLeadsShimmeringModel gospelLeadsShimmeringModel3;
  // Stores action output result for [Custom Action - getfilteredGospelLeads] action in Container widget.
  List<GospelLeadsStruct>? filteredUser;
  // State field(s) for Programmes widget.
  String? programmesValue;
  FormFieldController<String>? programmesValueController;
  // State field(s) for subProgrammes widget.
  String? subProgrammesValue;
  FormFieldController<String>? subProgrammesValueController;
  // State field(s) for commitmentStausID widget.
  String? commitmentStausIDValue;
  FormFieldController<String>? commitmentStausIDValueController;
  Stream<List<EvangelismCommitmentStatusRow>>? commitmentStausIDSupabaseStream;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    gospelLeadsShimmeringModel1 =
        createModel(context, () => GospelLeadsShimmeringModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    gospelLeadsShimmeringModel2 =
        createModel(context, () => GospelLeadsShimmeringModel());
    emptyStateDynamicModel3 =
        createModel(context, () => EmptyStateDynamicModel());
    gospelLeadsShimmeringModel3 =
        createModel(context, () => GospelLeadsShimmeringModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    tabBarController?.dispose();
    emptyStateDynamicModel1.dispose();
    gospelLeadsShimmeringModel1.dispose();
    emptyStateDynamicModel2.dispose();
    gospelLeadsShimmeringModel2.dispose();
    emptyStateDynamicModel3.dispose();
    gospelLeadsShimmeringModel3.dispose();
  }
}
