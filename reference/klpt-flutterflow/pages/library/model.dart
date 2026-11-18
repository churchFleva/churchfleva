import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/rectangle_shimmerring_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/library/library_shimmering/library_shimmering_widget.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'library_widget.dart' show LibraryWidget;
import 'package:badges/badges.dart' as badges;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

class LibraryModel extends FlutterFlowModel<LibraryWidget> {
  ///  Local state fields for this page.

  List<UserDptGrpCellFamStruct> membersCellGrpDpt = [];
  void addToMembersCellGrpDpt(UserDptGrpCellFamStruct item) =>
      membersCellGrpDpt.add(item);
  void removeFromMembersCellGrpDpt(UserDptGrpCellFamStruct item) =>
      membersCellGrpDpt.remove(item);
  void removeAtIndexFromMembersCellGrpDpt(int index) =>
      membersCellGrpDpt.removeAt(index);
  void insertAtIndexInMembersCellGrpDpt(
          int index, UserDptGrpCellFamStruct item) =>
      membersCellGrpDpt.insert(index, item);
  void updateMembersCellGrpDptAtIndex(
          int index, Function(UserDptGrpCellFamStruct) updateFn) =>
      membersCellGrpDpt[index] = updateFn(membersCellGrpDpt[index]);

  List<String> partipants = [];
  void addToPartipants(String item) => partipants.add(item);
  void removeFromPartipants(String item) => partipants.remove(item);
  void removeAtIndexFromPartipants(int index) => partipants.removeAt(index);
  void insertAtIndexInPartipants(int index, String item) =>
      partipants.insert(index, item);
  void updatePartipantsAtIndex(int index, Function(String) updateFn) =>
      partipants[index] = updateFn(partipants[index]);

  bool? isLoaded = false;

  ChurchSchedules? scheduleType = ChurchSchedules.today;

  Library? library = Library.book;

  IsBroadcasted? isBroadcasted = IsBroadcasted.no;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (library)] action in library widget.
  ApiCallResponse? getLibraryItems;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in library widget.
  ApiCallResponse? getLibraryUserAccess;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems5B;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess5B;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for libraryShimmering component.
  late LibraryShimmeringModel libraryShimmeringModel1;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems3B;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess3B;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for rectangleShimmerring component.
  late RectangleShimmerringModel rectangleShimmerringModel1;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems1B;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess1B;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel3;
  // Model for libraryShimmering component.
  late LibraryShimmeringModel libraryShimmeringModel2;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems2B;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess2B;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel4;
  // Model for rectangleShimmerring component.
  late RectangleShimmerringModel rectangleShimmerringModel2;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems4B;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess4B;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel5;
  // Model for libraryShimmering component.
  late LibraryShimmeringModel libraryShimmeringModel3;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems1L;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess1L;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel6;
  // Model for libraryShimmering component.
  late LibraryShimmeringModel libraryShimmeringModel4;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems2L;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess2L;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel7;
  // Model for rectangleShimmerring component.
  late RectangleShimmerringModel rectangleShimmerringModel3;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems3L;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess3L;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel8;
  // Model for libraryShimmering component.
  late LibraryShimmeringModel libraryShimmeringModel5;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems4L;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess4L;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel9;
  // Model for rectangleShimmerring component.
  late RectangleShimmerringModel rectangleShimmerringModel4;
  // Stores action output result for [Backend Call - API (library)] action in Container widget.
  ApiCallResponse? getLibraryItems5L;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Container widget.
  ApiCallResponse? getLibraryUserAccess5L;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel10;
  // Model for libraryShimmering component.
  late LibraryShimmeringModel libraryShimmeringModel6;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryShimmeringModel1 =
        createModel(context, () => LibraryShimmeringModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    rectangleShimmerringModel1 =
        createModel(context, () => RectangleShimmerringModel());
    emptyStateDynamicModel3 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryShimmeringModel2 =
        createModel(context, () => LibraryShimmeringModel());
    emptyStateDynamicModel4 =
        createModel(context, () => EmptyStateDynamicModel());
    rectangleShimmerringModel2 =
        createModel(context, () => RectangleShimmerringModel());
    emptyStateDynamicModel5 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryShimmeringModel3 =
        createModel(context, () => LibraryShimmeringModel());
    emptyStateDynamicModel6 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryShimmeringModel4 =
        createModel(context, () => LibraryShimmeringModel());
    emptyStateDynamicModel7 =
        createModel(context, () => EmptyStateDynamicModel());
    rectangleShimmerringModel3 =
        createModel(context, () => RectangleShimmerringModel());
    emptyStateDynamicModel8 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryShimmeringModel5 =
        createModel(context, () => LibraryShimmeringModel());
    emptyStateDynamicModel9 =
        createModel(context, () => EmptyStateDynamicModel());
    rectangleShimmerringModel4 =
        createModel(context, () => RectangleShimmerringModel());
    emptyStateDynamicModel10 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryShimmeringModel6 =
        createModel(context, () => LibraryShimmeringModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    emptyStateDynamicModel1.dispose();
    libraryShimmeringModel1.dispose();
    emptyStateDynamicModel2.dispose();
    rectangleShimmerringModel1.dispose();
    emptyStateDynamicModel3.dispose();
    libraryShimmeringModel2.dispose();
    emptyStateDynamicModel4.dispose();
    rectangleShimmerringModel2.dispose();
    emptyStateDynamicModel5.dispose();
    libraryShimmeringModel3.dispose();
    emptyStateDynamicModel6.dispose();
    libraryShimmeringModel4.dispose();
    emptyStateDynamicModel7.dispose();
    rectangleShimmerringModel3.dispose();
    emptyStateDynamicModel8.dispose();
    libraryShimmeringModel5.dispose();
    emptyStateDynamicModel9.dispose();
    rectangleShimmerringModel4.dispose();
    emptyStateDynamicModel10.dispose();
    libraryShimmeringModel6.dispose();
  }
}
