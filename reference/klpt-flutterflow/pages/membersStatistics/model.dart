import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/chart_before_loading_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'members_statistics_widget.dart' show MembersStatisticsWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MembersStatisticsModel extends FlutterFlowModel<MembersStatisticsWidget> {
  ///  Local state fields for this page.

  int localChurchVsNationalTrends = 1;

  bool? localChurchfiltersOpened;

  List<ChartDataStruct> allCategoryLocalChurch = [];
  void addToAllCategoryLocalChurch(ChartDataStruct item) =>
      allCategoryLocalChurch.add(item);
  void removeFromAllCategoryLocalChurch(ChartDataStruct item) =>
      allCategoryLocalChurch.remove(item);
  void removeAtIndexFromAllCategoryLocalChurch(int index) =>
      allCategoryLocalChurch.removeAt(index);
  void insertAtIndexInAllCategoryLocalChurch(int index, ChartDataStruct item) =>
      allCategoryLocalChurch.insert(index, item);
  void updateAllCategoryLocalChurchAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      allCategoryLocalChurch[index] = updateFn(allCategoryLocalChurch[index]);

  List<ChartDataStruct> allCategoryNationalTrends = [];
  void addToAllCategoryNationalTrends(ChartDataStruct item) =>
      allCategoryNationalTrends.add(item);
  void removeFromAllCategoryNationalTrends(ChartDataStruct item) =>
      allCategoryNationalTrends.remove(item);
  void removeAtIndexFromAllCategoryNationalTrends(int index) =>
      allCategoryNationalTrends.removeAt(index);
  void insertAtIndexInAllCategoryNationalTrends(
          int index, ChartDataStruct item) =>
      allCategoryNationalTrends.insert(index, item);
  void updateAllCategoryNationalTrendsAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      allCategoryNationalTrends[index] =
          updateFn(allCategoryNationalTrends[index]);

  List<ChartDataStruct> ageGroupLocalChurchAllMembers = [];
  void addToAgeGroupLocalChurchAllMembers(ChartDataStruct item) =>
      ageGroupLocalChurchAllMembers.add(item);
  void removeFromAgeGroupLocalChurchAllMembers(ChartDataStruct item) =>
      ageGroupLocalChurchAllMembers.remove(item);
  void removeAtIndexFromAgeGroupLocalChurchAllMembers(int index) =>
      ageGroupLocalChurchAllMembers.removeAt(index);
  void insertAtIndexInAgeGroupLocalChurchAllMembers(
          int index, ChartDataStruct item) =>
      ageGroupLocalChurchAllMembers.insert(index, item);
  void updateAgeGroupLocalChurchAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      ageGroupLocalChurchAllMembers[index] =
          updateFn(ageGroupLocalChurchAllMembers[index]);

  int numberOfUsers = 0;

  List<ChartDataStruct> ageGroupLocalChurchCategory = [];
  void addToAgeGroupLocalChurchCategory(ChartDataStruct item) =>
      ageGroupLocalChurchCategory.add(item);
  void removeFromAgeGroupLocalChurchCategory(ChartDataStruct item) =>
      ageGroupLocalChurchCategory.remove(item);
  void removeAtIndexFromAgeGroupLocalChurchCategory(int index) =>
      ageGroupLocalChurchCategory.removeAt(index);
  void insertAtIndexInAgeGroupLocalChurchCategory(
          int index, ChartDataStruct item) =>
      ageGroupLocalChurchCategory.insert(index, item);
  void updateAgeGroupLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      ageGroupLocalChurchCategory[index] =
          updateFn(ageGroupLocalChurchCategory[index]);

  bool forAllMembers = true;

  bool? forCategory;

  int index = 0;

  List<int> ageGroupsIds = [];
  void addToAgeGroupsIds(int item) => ageGroupsIds.add(item);
  void removeFromAgeGroupsIds(int item) => ageGroupsIds.remove(item);
  void removeAtIndexFromAgeGroupsIds(int index) => ageGroupsIds.removeAt(index);
  void insertAtIndexInAgeGroupsIds(int index, int item) =>
      ageGroupsIds.insert(index, item);
  void updateAgeGroupsIdsAtIndex(int index, Function(int) updateFn) =>
      ageGroupsIds[index] = updateFn(ageGroupsIds[index]);

  bool? ageGroupsLoaded;

  bool? mainLocalchurchChartLoaded;

  List<int> maritalStatusIds = [];
  void addToMaritalStatusIds(int item) => maritalStatusIds.add(item);
  void removeFromMaritalStatusIds(int item) => maritalStatusIds.remove(item);
  void removeAtIndexFromMaritalStatusIds(int index) =>
      maritalStatusIds.removeAt(index);
  void insertAtIndexInMaritalStatusIds(int index, int item) =>
      maritalStatusIds.insert(index, item);
  void updateMaritalStatusIdsAtIndex(int index, Function(int) updateFn) =>
      maritalStatusIds[index] = updateFn(maritalStatusIds[index]);

  List<ChartDataStruct> maritalStatusLocalChurchAllMembers = [];
  void addToMaritalStatusLocalChurchAllMembers(ChartDataStruct item) =>
      maritalStatusLocalChurchAllMembers.add(item);
  void removeFromMaritalStatusLocalChurchAllMembers(ChartDataStruct item) =>
      maritalStatusLocalChurchAllMembers.remove(item);
  void removeAtIndexFromMaritalStatusLocalChurchAllMembers(int index) =>
      maritalStatusLocalChurchAllMembers.removeAt(index);
  void insertAtIndexInMaritalStatusLocalChurchAllMembers(
          int index, ChartDataStruct item) =>
      maritalStatusLocalChurchAllMembers.insert(index, item);
  void updateMaritalStatusLocalChurchAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      maritalStatusLocalChurchAllMembers[index] =
          updateFn(maritalStatusLocalChurchAllMembers[index]);

  List<ChartDataStruct> maritalStatusLocalChurchCategory = [];
  void addToMaritalStatusLocalChurchCategory(ChartDataStruct item) =>
      maritalStatusLocalChurchCategory.add(item);
  void removeFromMaritalStatusLocalChurchCategory(ChartDataStruct item) =>
      maritalStatusLocalChurchCategory.remove(item);
  void removeAtIndexFromMaritalStatusLocalChurchCategory(int index) =>
      maritalStatusLocalChurchCategory.removeAt(index);
  void insertAtIndexInMaritalStatusLocalChurchCategory(
          int index, ChartDataStruct item) =>
      maritalStatusLocalChurchCategory.insert(index, item);
  void updateMaritalStatusLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      maritalStatusLocalChurchCategory[index] =
          updateFn(maritalStatusLocalChurchCategory[index]);

  bool? maritalStausLocalChurchLoaded;

  List<ChartDataStruct> educationLocalChurchAllMembers = [];
  void addToEducationLocalChurchAllMembers(ChartDataStruct item) =>
      educationLocalChurchAllMembers.add(item);
  void removeFromEducationLocalChurchAllMembers(ChartDataStruct item) =>
      educationLocalChurchAllMembers.remove(item);
  void removeAtIndexFromEducationLocalChurchAllMembers(int index) =>
      educationLocalChurchAllMembers.removeAt(index);
  void insertAtIndexInEducationLocalChurchAllMembers(
          int index, ChartDataStruct item) =>
      educationLocalChurchAllMembers.insert(index, item);
  void updateEducationLocalChurchAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      educationLocalChurchAllMembers[index] =
          updateFn(educationLocalChurchAllMembers[index]);

  List<ChartDataStruct> educationLocalChurchCategory = [];
  void addToEducationLocalChurchCategory(ChartDataStruct item) =>
      educationLocalChurchCategory.add(item);
  void removeFromEducationLocalChurchCategory(ChartDataStruct item) =>
      educationLocalChurchCategory.remove(item);
  void removeAtIndexFromEducationLocalChurchCategory(int index) =>
      educationLocalChurchCategory.removeAt(index);
  void insertAtIndexInEducationLocalChurchCategory(
          int index, ChartDataStruct item) =>
      educationLocalChurchCategory.insert(index, item);
  void updateEducationLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      educationLocalChurchCategory[index] =
          updateFn(educationLocalChurchCategory[index]);

  bool? educationLocalChurchLoaded;

  List<int> educationalIds = [];
  void addToEducationalIds(int item) => educationalIds.add(item);
  void removeFromEducationalIds(int item) => educationalIds.remove(item);
  void removeAtIndexFromEducationalIds(int index) =>
      educationalIds.removeAt(index);
  void insertAtIndexInEducationalIds(int index, int item) =>
      educationalIds.insert(index, item);
  void updateEducationalIdsAtIndex(int index, Function(int) updateFn) =>
      educationalIds[index] = updateFn(educationalIds[index]);

  List<int> employmentIds = [];
  void addToEmploymentIds(int item) => employmentIds.add(item);
  void removeFromEmploymentIds(int item) => employmentIds.remove(item);
  void removeAtIndexFromEmploymentIds(int index) =>
      employmentIds.removeAt(index);
  void insertAtIndexInEmploymentIds(int index, int item) =>
      employmentIds.insert(index, item);
  void updateEmploymentIdsAtIndex(int index, Function(int) updateFn) =>
      employmentIds[index] = updateFn(employmentIds[index]);

  List<ChartDataStruct> employmentLocalChurchAllMembers = [];
  void addToEmploymentLocalChurchAllMembers(ChartDataStruct item) =>
      employmentLocalChurchAllMembers.add(item);
  void removeFromEmploymentLocalChurchAllMembers(ChartDataStruct item) =>
      employmentLocalChurchAllMembers.remove(item);
  void removeAtIndexFromEmploymentLocalChurchAllMembers(int index) =>
      employmentLocalChurchAllMembers.removeAt(index);
  void insertAtIndexInEmploymentLocalChurchAllMembers(
          int index, ChartDataStruct item) =>
      employmentLocalChurchAllMembers.insert(index, item);
  void updateEmploymentLocalChurchAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      employmentLocalChurchAllMembers[index] =
          updateFn(employmentLocalChurchAllMembers[index]);

  List<ChartDataStruct> employmentLocalChurchCategory = [];
  void addToEmploymentLocalChurchCategory(ChartDataStruct item) =>
      employmentLocalChurchCategory.add(item);
  void removeFromEmploymentLocalChurchCategory(ChartDataStruct item) =>
      employmentLocalChurchCategory.remove(item);
  void removeAtIndexFromEmploymentLocalChurchCategory(int index) =>
      employmentLocalChurchCategory.removeAt(index);
  void insertAtIndexInEmploymentLocalChurchCategory(
          int index, ChartDataStruct item) =>
      employmentLocalChurchCategory.insert(index, item);
  void updateEmploymentLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      employmentLocalChurchCategory[index] =
          updateFn(employmentLocalChurchCategory[index]);

  bool? employmentLocalChurchLoaded;

  int? states;

  int? perishes;

  int? branches;

  int? cells;

  bool? statesFilterOn;

  List<ChartDataStruct> ageGroupNationalAllMembers = [];
  void addToAgeGroupNationalAllMembers(ChartDataStruct item) =>
      ageGroupNationalAllMembers.add(item);
  void removeFromAgeGroupNationalAllMembers(ChartDataStruct item) =>
      ageGroupNationalAllMembers.remove(item);
  void removeAtIndexFromAgeGroupNationalAllMembers(int index) =>
      ageGroupNationalAllMembers.removeAt(index);
  void insertAtIndexInAgeGroupNationalAllMembers(
          int index, ChartDataStruct item) =>
      ageGroupNationalAllMembers.insert(index, item);
  void updateAgeGroupNationalAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      ageGroupNationalAllMembers[index] =
          updateFn(ageGroupNationalAllMembers[index]);

  List<ChartDataStruct> ageGroupNationalCategory = [];
  void addToAgeGroupNationalCategory(ChartDataStruct item) =>
      ageGroupNationalCategory.add(item);
  void removeFromAgeGroupNationalCategory(ChartDataStruct item) =>
      ageGroupNationalCategory.remove(item);
  void removeAtIndexFromAgeGroupNationalCategory(int index) =>
      ageGroupNationalCategory.removeAt(index);
  void insertAtIndexInAgeGroupNationalCategory(
          int index, ChartDataStruct item) =>
      ageGroupNationalCategory.insert(index, item);
  void updateAgeGroupNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      ageGroupNationalCategory[index] =
          updateFn(ageGroupNationalCategory[index]);

  List<int> ageGroupIdsNational = [];
  void addToAgeGroupIdsNational(int item) => ageGroupIdsNational.add(item);
  void removeFromAgeGroupIdsNational(int item) =>
      ageGroupIdsNational.remove(item);
  void removeAtIndexFromAgeGroupIdsNational(int index) =>
      ageGroupIdsNational.removeAt(index);
  void insertAtIndexInAgeGroupIdsNational(int index, int item) =>
      ageGroupIdsNational.insert(index, item);
  void updateAgeGroupIdsNationalAtIndex(int index, Function(int) updateFn) =>
      ageGroupIdsNational[index] = updateFn(ageGroupIdsNational[index]);

  bool? ageGroupsNationalLoaded;

  bool? mainNationalChartLoaded;

  List<ChartDataStruct> maritalStatusNationalAllMembers = [];
  void addToMaritalStatusNationalAllMembers(ChartDataStruct item) =>
      maritalStatusNationalAllMembers.add(item);
  void removeFromMaritalStatusNationalAllMembers(ChartDataStruct item) =>
      maritalStatusNationalAllMembers.remove(item);
  void removeAtIndexFromMaritalStatusNationalAllMembers(int index) =>
      maritalStatusNationalAllMembers.removeAt(index);
  void insertAtIndexInMaritalStatusNationalAllMembers(
          int index, ChartDataStruct item) =>
      maritalStatusNationalAllMembers.insert(index, item);
  void updateMaritalStatusNationalAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      maritalStatusNationalAllMembers[index] =
          updateFn(maritalStatusNationalAllMembers[index]);

  List<ChartDataStruct> maritalStatusNationalCategory = [];
  void addToMaritalStatusNationalCategory(ChartDataStruct item) =>
      maritalStatusNationalCategory.add(item);
  void removeFromMaritalStatusNationalCategory(ChartDataStruct item) =>
      maritalStatusNationalCategory.remove(item);
  void removeAtIndexFromMaritalStatusNationalCategory(int index) =>
      maritalStatusNationalCategory.removeAt(index);
  void insertAtIndexInMaritalStatusNationalCategory(
          int index, ChartDataStruct item) =>
      maritalStatusNationalCategory.insert(index, item);
  void updateMaritalStatusNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      maritalStatusNationalCategory[index] =
          updateFn(maritalStatusNationalCategory[index]);

  List<int> maritalStatusIdsNational = [];
  void addToMaritalStatusIdsNational(int item) =>
      maritalStatusIdsNational.add(item);
  void removeFromMaritalStatusIdsNational(int item) =>
      maritalStatusIdsNational.remove(item);
  void removeAtIndexFromMaritalStatusIdsNational(int index) =>
      maritalStatusIdsNational.removeAt(index);
  void insertAtIndexInMaritalStatusIdsNational(int index, int item) =>
      maritalStatusIdsNational.insert(index, item);
  void updateMaritalStatusIdsNationalAtIndex(
          int index, Function(int) updateFn) =>
      maritalStatusIdsNational[index] =
          updateFn(maritalStatusIdsNational[index]);

  bool? maritalStatusNationalLoaded;

  List<ChartDataStruct> educationNationalAllMembers = [];
  void addToEducationNationalAllMembers(ChartDataStruct item) =>
      educationNationalAllMembers.add(item);
  void removeFromEducationNationalAllMembers(ChartDataStruct item) =>
      educationNationalAllMembers.remove(item);
  void removeAtIndexFromEducationNationalAllMembers(int index) =>
      educationNationalAllMembers.removeAt(index);
  void insertAtIndexInEducationNationalAllMembers(
          int index, ChartDataStruct item) =>
      educationNationalAllMembers.insert(index, item);
  void updateEducationNationalAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      educationNationalAllMembers[index] =
          updateFn(educationNationalAllMembers[index]);

  List<ChartDataStruct> educationNationalCategory = [];
  void addToEducationNationalCategory(ChartDataStruct item) =>
      educationNationalCategory.add(item);
  void removeFromEducationNationalCategory(ChartDataStruct item) =>
      educationNationalCategory.remove(item);
  void removeAtIndexFromEducationNationalCategory(int index) =>
      educationNationalCategory.removeAt(index);
  void insertAtIndexInEducationNationalCategory(
          int index, ChartDataStruct item) =>
      educationNationalCategory.insert(index, item);
  void updateEducationNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      educationNationalCategory[index] =
          updateFn(educationNationalCategory[index]);

  bool? educationaNationalLoaded;

  List<int> educationIdsNational = [];
  void addToEducationIdsNational(int item) => educationIdsNational.add(item);
  void removeFromEducationIdsNational(int item) =>
      educationIdsNational.remove(item);
  void removeAtIndexFromEducationIdsNational(int index) =>
      educationIdsNational.removeAt(index);
  void insertAtIndexInEducationIdsNational(int index, int item) =>
      educationIdsNational.insert(index, item);
  void updateEducationIdsNationalAtIndex(int index, Function(int) updateFn) =>
      educationIdsNational[index] = updateFn(educationIdsNational[index]);

  List<ChartDataStruct> employmentNationalAllMembers = [];
  void addToEmploymentNationalAllMembers(ChartDataStruct item) =>
      employmentNationalAllMembers.add(item);
  void removeFromEmploymentNationalAllMembers(ChartDataStruct item) =>
      employmentNationalAllMembers.remove(item);
  void removeAtIndexFromEmploymentNationalAllMembers(int index) =>
      employmentNationalAllMembers.removeAt(index);
  void insertAtIndexInEmploymentNationalAllMembers(
          int index, ChartDataStruct item) =>
      employmentNationalAllMembers.insert(index, item);
  void updateEmploymentNationalAllMembersAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      employmentNationalAllMembers[index] =
          updateFn(employmentNationalAllMembers[index]);

  List<ChartDataStruct> employmentNationalCategory = [];
  void addToEmploymentNationalCategory(ChartDataStruct item) =>
      employmentNationalCategory.add(item);
  void removeFromEmploymentNationalCategory(ChartDataStruct item) =>
      employmentNationalCategory.remove(item);
  void removeAtIndexFromEmploymentNationalCategory(int index) =>
      employmentNationalCategory.removeAt(index);
  void insertAtIndexInEmploymentNationalCategory(
          int index, ChartDataStruct item) =>
      employmentNationalCategory.insert(index, item);
  void updateEmploymentNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      employmentNationalCategory[index] =
          updateFn(employmentNationalCategory[index]);

  List<int> employementIdsNational = [];
  void addToEmployementIdsNational(int item) =>
      employementIdsNational.add(item);
  void removeFromEmployementIdsNational(int item) =>
      employementIdsNational.remove(item);
  void removeAtIndexFromEmployementIdsNational(int index) =>
      employementIdsNational.removeAt(index);
  void insertAtIndexInEmployementIdsNational(int index, int item) =>
      employementIdsNational.insert(index, item);
  void updateEmployementIdsNationalAtIndex(int index, Function(int) updateFn) =>
      employementIdsNational[index] = updateFn(employementIdsNational[index]);

  bool? employmentNationalLoaded;

  int? members;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (departments)] action in membersStatistics widget.
  ApiCallResponse? getDpts;
  // Stores action output result for [Backend Call - API (groups)] action in membersStatistics widget.
  ApiCallResponse? getGrps;
  // Stores action output result for [Backend Call - API (cell)] action in membersStatistics widget.
  ApiCallResponse? getCells;
  // Stores action output result for [Backend Call - API (families)] action in membersStatistics widget.
  ApiCallResponse? getFamilies;
  // Stores action output result for [Backend Call - Query Rows] action in membersStatistics widget.
  List<StatesRow>? getStates;
  // State field(s) for TabBar widget.
  TabController? tabBarController1;
  int get tabBarCurrentIndex1 =>
      tabBarController1 != null ? tabBarController1!.index : 0;
  int get tabBarPreviousIndex1 =>
      tabBarController1 != null ? tabBarController1!.previousIndex : 0;

  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel1;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel2;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel3;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel4;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel5;
  // State field(s) for statesFilters widget.
  String? statesFiltersValue;
  FormFieldController<String>? statesFiltersValueController;
  // State field(s) for TabBar widget.
  TabController? tabBarController2;
  int get tabBarCurrentIndex2 =>
      tabBarController2 != null ? tabBarController2!.index : 0;
  int get tabBarPreviousIndex2 =>
      tabBarController2 != null ? tabBarController2!.previousIndex : 0;

  // Stores action output result for [Backend Call - Query Rows] action in Tab widget.
  List<AgeGroupsRow>? ageGroupsIdsNational;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel6;
  // Stores action output result for [Backend Call - Query Rows] action in Tab widget.
  List<MaritalStatusRow>? getMaritalStatusIdsNational;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel7;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel8;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel9;

  @override
  void initState(BuildContext context) {
    chartBeforeLoadingModel1 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel2 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel3 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel4 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel5 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel6 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel7 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel8 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel9 =
        createModel(context, () => ChartBeforeLoadingModel());
  }

  @override
  void dispose() {
    tabBarController1?.dispose();
    chartBeforeLoadingModel1.dispose();
    chartBeforeLoadingModel2.dispose();
    chartBeforeLoadingModel3.dispose();
    chartBeforeLoadingModel4.dispose();
    chartBeforeLoadingModel5.dispose();
    tabBarController2?.dispose();
    chartBeforeLoadingModel6.dispose();
    chartBeforeLoadingModel7.dispose();
    chartBeforeLoadingModel8.dispose();
    chartBeforeLoadingModel9.dispose();
  }
}
