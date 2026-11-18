import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import 'edit_cell_widget.dart' show EditCellWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditCellModel extends FlutterFlowModel<EditCellWidget> {
  ///  Local state fields for this page.

  String? image;

  int? familyId;

  int? grpId;

  int? dptId;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_cellImageUpdate = false;
  FFUploadedFile uploadedLocalFile_cellImageUpdate =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_cellImageUpdate = '';

  // State field(s) for CellName widget.
  FocusNode? cellNameFocusNode;
  TextEditingController? cellNameTextController;
  String? Function(BuildContext, String?)? cellNameTextControllerValidator;
  String? _cellNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'gzjpct7q' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController;

  // Model for userProfileWithoutRoles component.
  late UserProfileWithoutRolesModel userProfileWithoutRolesModel;
  // Stores action output result for [Backend Call - API (allLeaders)] action in Icon widget.
  ApiCallResponse? getAllLeadersCell;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? validateForm;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<CellsRow>? editCelll;

  @override
  void initState(BuildContext context) {
    cellNameTextControllerValidator = _cellNameTextControllerValidator;
    userProfileWithoutRolesModel =
        createModel(context, () => UserProfileWithoutRolesModel());
  }

  @override
  void dispose() {
    cellNameFocusNode?.dispose();
    cellNameTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    expandableExpandableController.dispose();
    userProfileWithoutRolesModel.dispose();
  }
}
