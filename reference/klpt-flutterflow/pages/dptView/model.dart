import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'dpt_view_widget.dart' show DptViewWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DptViewModel extends FlutterFlowModel<DptViewWidget> {
  ///  Local state fields for this page.

  DepartmentsStruct? dpt;
  void updateDptStruct(Function(DepartmentsStruct) updateFn) {
    updateFn(dpt ??= DepartmentsStruct());
  }

  List<String> userDepartment = [];
  void addToUserDepartment(String item) => userDepartment.add(item);
  void removeFromUserDepartment(String item) => userDepartment.remove(item);
  void removeAtIndexFromUserDepartment(int index) =>
      userDepartment.removeAt(index);
  void insertAtIndexInUserDepartment(int index, String item) =>
      userDepartment.insert(index, item);
  void updateUserDepartmentAtIndex(int index, Function(String) updateFn) =>
      userDepartment[index] = updateFn(userDepartment[index]);

  ///  State fields for stateful widgets in this page.

  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // State field(s) for SearchField widget.
  FocusNode? searchFieldFocusNode;
  TextEditingController? searchFieldTextController;
  String? Function(BuildContext, String?)? searchFieldTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    tabBarController?.dispose();
    searchFieldFocusNode?.dispose();
    searchFieldTextController?.dispose();
  }
}
