import '/backend/schema/structs/index.dart';
import '/components/edit_depart_ment_name_widget.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/leadership/leadership_position/leadership_position_widget.dart';
import '/leadership/select_leader/select_leader_widget.dart';
import 'dart:ui';
import 'create_state_widget.dart' show CreateStateWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CreateStateModel extends FlutterFlowModel<CreateStateWidget> {
  ///  Local state fields for this page.

  int indexExecutive = 0;

  int indexExecutive2 = 0;

  int? familyID;

  int? cellID;

  int? grpID;

  int? dptID;

  List<LeadershipPositionsStruct> stateExecutivePosition = [];
  void addToStateExecutivePosition(LeadershipPositionsStruct item) =>
      stateExecutivePosition.add(item);
  void removeFromStateExecutivePosition(LeadershipPositionsStruct item) =>
      stateExecutivePosition.remove(item);
  void removeAtIndexFromStateExecutivePosition(int index) =>
      stateExecutivePosition.removeAt(index);
  void insertAtIndexInStateExecutivePosition(
          int index, LeadershipPositionsStruct item) =>
      stateExecutivePosition.insert(index, item);
  void updateStateExecutivePositionAtIndex(
          int index, Function(LeadershipPositionsStruct) updateFn) =>
      stateExecutivePosition[index] = updateFn(stateExecutivePosition[index]);

  List<SelectedLeaderStruct> stateExecutiveLeaders = [];
  void addToStateExecutiveLeaders(SelectedLeaderStruct item) =>
      stateExecutiveLeaders.add(item);
  void removeFromStateExecutiveLeaders(SelectedLeaderStruct item) =>
      stateExecutiveLeaders.remove(item);
  void removeAtIndexFromStateExecutiveLeaders(int index) =>
      stateExecutiveLeaders.removeAt(index);
  void insertAtIndexInStateExecutiveLeaders(
          int index, SelectedLeaderStruct item) =>
      stateExecutiveLeaders.insert(index, item);
  void updateStateExecutiveLeadersAtIndex(
          int index, Function(SelectedLeaderStruct) updateFn) =>
      stateExecutiveLeaders[index] = updateFn(stateExecutiveLeaders[index]);

  List<DepartmentsStruct> stateDpt = [];
  void addToStateDpt(DepartmentsStruct item) => stateDpt.add(item);
  void removeFromStateDpt(DepartmentsStruct item) => stateDpt.remove(item);
  void removeAtIndexFromStateDpt(int index) => stateDpt.removeAt(index);
  void insertAtIndexInStateDpt(int index, DepartmentsStruct item) =>
      stateDpt.insert(index, item);
  void updateStateDptAtIndex(int index, Function(DepartmentsStruct) updateFn) =>
      stateDpt[index] = updateFn(stateDpt[index]);

  List<LeadershipPositionsStruct> stateDptLeadershipPositions = [];
  void addToStateDptLeadershipPositions(LeadershipPositionsStruct item) =>
      stateDptLeadershipPositions.add(item);
  void removeFromStateDptLeadershipPositions(LeadershipPositionsStruct item) =>
      stateDptLeadershipPositions.remove(item);
  void removeAtIndexFromStateDptLeadershipPositions(int index) =>
      stateDptLeadershipPositions.removeAt(index);
  void insertAtIndexInStateDptLeadershipPositions(
          int index, LeadershipPositionsStruct item) =>
      stateDptLeadershipPositions.insert(index, item);
  void updateStateDptLeadershipPositionsAtIndex(
          int index, Function(LeadershipPositionsStruct) updateFn) =>
      stateDptLeadershipPositions[index] =
          updateFn(stateDptLeadershipPositions[index]);

  List<SelectedLeaderStruct> stateDptLeaders = [];
  void addToStateDptLeaders(SelectedLeaderStruct item) =>
      stateDptLeaders.add(item);
  void removeFromStateDptLeaders(SelectedLeaderStruct item) =>
      stateDptLeaders.remove(item);
  void removeAtIndexFromStateDptLeaders(int index) =>
      stateDptLeaders.removeAt(index);
  void insertAtIndexInStateDptLeaders(int index, SelectedLeaderStruct item) =>
      stateDptLeaders.insert(index, item);
  void updateStateDptLeadersAtIndex(
          int index, Function(SelectedLeaderStruct) updateFn) =>
      stateDptLeaders[index] = updateFn(stateDptLeaders[index]);

  bool? addDpt;

  bool? editDpt;

  int stateId = 0;

  int indexDptLeaders1A = 0;

  int indexDptLeaders2A = 0;

  int indexDpt = 0;

  int indexDptLeaders1B = 0;

  int indexDptLeaders2B = 0;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for stateName widget.
  FocusNode? stateNameFocusNode;
  TextEditingController? stateNameTextController;
  String? Function(BuildContext, String?)? stateNameTextControllerValidator;
  String? _stateNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'rlhr8hj4' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // Stores action output result for [Validate Form] action in IconButton widget.
  bool? validateName;
  // State field(s) for dptName widget.
  FocusNode? dptNameFocusNode;
  TextEditingController? dptNameTextController;
  String? Function(BuildContext, String?)? dptNameTextControllerValidator;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController1;

  // Stores action output result for [Validate Form] action in Icon widget.
  bool? validateNameCopy;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController3;

  // Stores action output result for [Validate Form] action in IconButton widget.
  bool? validateStateName;
  // Stores action output result for [Validate Form] action in Icon widget.
  bool? validateNameState;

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
