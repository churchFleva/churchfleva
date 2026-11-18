import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/edit_depart_ment_name_widget.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'edit_h_q_widget.dart' show EditHQWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditHQModel extends FlutterFlowModel<EditHQWidget> {
  ///  Local state fields for this page.

  int? familyID;

  int? cellID;

  int? grpID;

  int? dptID;

  bool? addDpt;

  bool? editDpt;

  int stateId = 0;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for stateName widget.
  FocusNode? stateNameFocusNode;
  TextEditingController? stateNameTextController;
  String? Function(BuildContext, String?)? stateNameTextControllerValidator;
  String? _stateNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'yp1adwkn' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // State field(s) for dptName widget.
  FocusNode? dptNameFocusNode;
  TextEditingController? dptNameTextController;
  String? Function(BuildContext, String?)? dptNameTextControllerValidator;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController1;

  // Stores action output result for [Backend Call - API (allLeaders)] action in Icon widget.
  ApiCallResponse? getAllLeadersHqLeadersExecutives;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController3;

  Stream<List<DepartmentsRow>>? textSupabaseStream;
  Stream<List<DepartmentsRow>>? columnSupabaseStream;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Icon widget.
  List<DepartmentsRow>? deleteStateDepartment;
  // Stores action output result for [Backend Call - Update Row(s)] action in editDepartmentNamee widget.
  List<DepartmentsRow>? updateDepartmentName;
  // Stores action output result for [Backend Call - API (allLeaders)] action in Icon widget.
  ApiCallResponse? getAllLeadersHQdpt;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? validateForm;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<HqRow>? editHQDetail;

  @override
  void initState(BuildContext context) {
    stateNameTextControllerValidator = _stateNameTextControllerValidator;
  }

  @override
  void dispose() {
    stateNameFocusNode?.dispose();
    stateNameTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    dptNameFocusNode?.dispose();
    dptNameTextController?.dispose();

    expandableExpandableController1.dispose();
    expandableExpandableController3.dispose();
  }
}
