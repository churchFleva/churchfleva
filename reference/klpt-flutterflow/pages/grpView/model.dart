import '/backend/schema/structs/index.dart';
import '/components/empty_listsimple_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'grp_view_widget.dart' show GrpViewWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class GrpViewModel extends FlutterFlowModel<GrpViewWidget> {
  ///  Local state fields for this page.

  GroupsStruct? grp;
  void updateGrpStruct(Function(GroupsStruct) updateFn) {
    updateFn(grp ??= GroupsStruct());
  }

  List<String> userGroups = [];
  void addToUserGroups(String item) => userGroups.add(item);
  void removeFromUserGroups(String item) => userGroups.remove(item);
  void removeAtIndexFromUserGroups(int index) => userGroups.removeAt(index);
  void insertAtIndexInUserGroups(int index, String item) =>
      userGroups.insert(index, item);
  void updateUserGroupsAtIndex(int index, Function(String) updateFn) =>
      userGroups[index] = updateFn(userGroups[index]);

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
