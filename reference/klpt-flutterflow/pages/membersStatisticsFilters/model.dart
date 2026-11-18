import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import 'members_statistics_filters_widget.dart'
    show MembersStatisticsFiltersWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MembersStatisticsFiltersModel
    extends FlutterFlowModel<MembersStatisticsFiltersWidget> {
  ///  Local state fields for this page.

  bool? isSeniorPastor;

  bool? verified;

  bool? hasApp;

  List<ChartDataStruct> usersData = [];
  void addToUsersData(ChartDataStruct item) => usersData.add(item);
  void removeFromUsersData(ChartDataStruct item) => usersData.remove(item);
  void removeAtIndexFromUsersData(int index) => usersData.removeAt(index);
  void insertAtIndexInUsersData(int index, ChartDataStruct item) =>
      usersData.insert(index, item);
  void updateUsersDataAtIndex(int index, Function(ChartDataStruct) updateFn) =>
      usersData[index] = updateFn(usersData[index]);

  int? churchId;

  DateTime? startDateSelected;

  DateTime? endDateSelected;

  double? age;

  int? genderId;

  bool? dataFilterIsOn;

  ///  State fields for stateful widgets in this page.

  // State field(s) for localchurchSlider widget.
  double? localchurchSliderValue;
  // State field(s) for isSeniourL widget.
  bool? isSeniourLValue;
  // State field(s) for isPastor widget.
  bool? isPastorValue;
  // State field(s) for verifiedL widget.
  bool? verifiedLValue;
  // State field(s) for statesFilter widget.
  String? statesFilterValue;
  FormFieldController<String>? statesFilterValueController;
  // State field(s) for churches widget.
  String? churchesValue;
  FormFieldController<String>? churchesValueController;
  // State field(s) for ageGroupFiltersL widget.
  String? ageGroupFiltersLValue;
  FormFieldController<String>? ageGroupFiltersLValueController;
  // State field(s) for maritalStatusFilterL widget.
  String? maritalStatusFilterLValue;
  FormFieldController<String>? maritalStatusFilterLValueController;
  // State field(s) for DepartmentFilter widget.
  String? departmentFilterValue;
  FormFieldController<String>? departmentFilterValueController;
  // State field(s) for churchgroups widget.
  String? churchgroupsValue;
  FormFieldController<String>? churchgroupsValueController;
  // State field(s) for cellFilter widget.
  String? cellFilterValue;
  FormFieldController<String>? cellFilterValueController;
  // State field(s) for families widget.
  String? familiesValue;
  FormFieldController<String>? familiesValueController;
  // State field(s) for educationLevelFilterL widget.
  String? educationLevelFilterLValue;
  FormFieldController<String>? educationLevelFilterLValueController;
  // State field(s) for employmentStatusFilterL widget.
  String? employmentStatusFilterLValue;
  FormFieldController<String>? employmentStatusFilterLValueController;
  // State field(s) for occupationFiltersL widget.
  String? occupationFiltersLValue;
  FormFieldController<String>? occupationFiltersLValueController;
  // State field(s) for talentsGiftsFiltersL widget.
  String? talentsGiftsFiltersLValue;
  FormFieldController<String>? talentsGiftsFiltersLValueController;
  // State field(s) for hobbiesFiltersL widget.
  String? hobbiesFiltersLValue;
  FormFieldController<String>? hobbiesFiltersLValueController;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
