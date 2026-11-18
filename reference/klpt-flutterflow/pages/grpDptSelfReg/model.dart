import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import '/leadership/leadership_position/leadership_position_widget.dart';
import '/leadership/select_leader/select_leader_widget.dart';
import 'dart:ui';
import 'grp_dpt_self_reg_widget.dart' show GrpDptSelfRegWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class GrpDptSelfRegModel extends FlutterFlowModel<GrpDptSelfRegWidget> {
  ///  Local state fields for this page.

  List<LeadershipPositionsStruct> leadershipPositions = [];
  void addToLeadershipPositions(LeadershipPositionsStruct item) =>
      leadershipPositions.add(item);
  void removeFromLeadershipPositions(LeadershipPositionsStruct item) =>
      leadershipPositions.remove(item);
  void removeAtIndexFromLeadershipPositions(int index) =>
      leadershipPositions.removeAt(index);
  void insertAtIndexInLeadershipPositions(
          int index, LeadershipPositionsStruct item) =>
      leadershipPositions.insert(index, item);
  void updateLeadershipPositionsAtIndex(
          int index, Function(LeadershipPositionsStruct) updateFn) =>
      leadershipPositions[index] = updateFn(leadershipPositions[index]);

  List<SelectedLeaderStruct> selectedUsers = [];
  void addToSelectedUsers(SelectedLeaderStruct item) => selectedUsers.add(item);
  void removeFromSelectedUsers(SelectedLeaderStruct item) =>
      selectedUsers.remove(item);
  void removeAtIndexFromSelectedUsers(int index) =>
      selectedUsers.removeAt(index);
  void insertAtIndexInSelectedUsers(int index, SelectedLeaderStruct item) =>
      selectedUsers.insert(index, item);
  void updateSelectedUsersAtIndex(
          int index, Function(SelectedLeaderStruct) updateFn) =>
      selectedUsers[index] = updateFn(selectedUsers[index]);

  int index = 0;

  int index2 = 0;

  bool? isGrp;

  bool? isDpt;

  int? familyID;

  int? cellID;

  int? dptID;

  int? grpID;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_grpDptlImage = false;
  FFUploadedFile uploadedLocalFile_grpDptlImage =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_grpDptlImage = '';

  // State field(s) for dptGrpName widget.
  FocusNode? dptGrpNameFocusNode;
  TextEditingController? dptGrpNameTextController;
  String? Function(BuildContext, String?)? dptGrpNameTextControllerValidator;
  String? _dptGrpNameTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'ldo7pt3m' /* Field is required */,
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
  // Stores action output result for [Validate Form] action in Icon widget.
  bool? validateNameCopy;

  @override
  void initState(BuildContext context) {
    dptGrpNameTextControllerValidator = _dptGrpNameTextControllerValidator;
  }

  @override
  void dispose() {
    dptGrpNameFocusNode?.dispose();
    dptGrpNameTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();
  }
}
