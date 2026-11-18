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
import 'evangelism_statistics_filters_widget.dart'
    show EvangelismStatisticsFiltersWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EvangelismStatisticsFiltersModel
    extends FlutterFlowModel<EvangelismStatisticsFiltersWidget> {
  ///  Local state fields for this page.

  int? churchId;

  DateTime? startDateSelected;

  DateTime? endDateSelected;

  double? age;

  int? genderId;

  bool? dataFilterIsOn;

  List<ChartDataStruct> gospelLeadsData = [];
  void addToGospelLeadsData(ChartDataStruct item) => gospelLeadsData.add(item);
  void removeFromGospelLeadsData(ChartDataStruct item) =>
      gospelLeadsData.remove(item);
  void removeAtIndexFromGospelLeadsData(int index) =>
      gospelLeadsData.removeAt(index);
  void insertAtIndexInGospelLeadsData(int index, ChartDataStruct item) =>
      gospelLeadsData.insert(index, item);
  void updateGospelLeadsDataAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      gospelLeadsData[index] = updateFn(gospelLeadsData[index]);

  int index = 0;

  List<int> commitmentIdsList = [];
  void addToCommitmentIdsList(int item) => commitmentIdsList.add(item);
  void removeFromCommitmentIdsList(int item) => commitmentIdsList.remove(item);
  void removeAtIndexFromCommitmentIdsList(int index) =>
      commitmentIdsList.removeAt(index);
  void insertAtIndexInCommitmentIdsList(int index, int item) =>
      commitmentIdsList.insert(index, item);
  void updateCommitmentIdsListAtIndex(int index, Function(int) updateFn) =>
      commitmentIdsList[index] = updateFn(commitmentIdsList[index]);

  int? commitmentId;

  int? programeCategoryId;

  int? programmeId;

  int? subProgrammeId;

  int? ageGroupId;

  int? maritalStatusId;

  int? stateId;

  ///  State fields for stateful widgets in this page.

  // State field(s) for statesFilter widget.
  String? statesFilterValue;
  FormFieldController<String>? statesFilterValueController;
  // State field(s) for churches widget.
  String? churchesValue;
  FormFieldController<String>? churchesValueController;
  // State field(s) for evangelismCategory widget.
  String? evangelismCategoryValue;
  FormFieldController<String>? evangelismCategoryValueController;
  // State field(s) for programme widget.
  String? programmeValue;
  FormFieldController<String>? programmeValueController;
  // State field(s) for subPrograme widget.
  String? subProgrameValue;
  FormFieldController<String>? subProgrameValueController;
  // State field(s) for commitmentStatus widget.
  String? commitmentStatusValue;
  FormFieldController<String>? commitmentStatusValueController;
  // State field(s) for ageGroupFiltersL widget.
  String? ageGroupFiltersLValue;
  FormFieldController<String>? ageGroupFiltersLValueController;
  // State field(s) for maritalStatusFilterL widget.
  String? maritalStatusFilterLValue;
  FormFieldController<String>? maritalStatusFilterLValueController;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
