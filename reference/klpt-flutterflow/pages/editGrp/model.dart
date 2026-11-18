import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import 'edit_grp_widget.dart' show EditGrpWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditGrpModel extends FlutterFlowModel<EditGrpWidget> {
  ///  Local state fields for this page.

  String? image;

  int? familyId;

  int? grpId;

  int? dptId;

  int? cellID;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_grpmageUpdate = false;
  FFUploadedFile uploadedLocalFile_grpmageUpdate =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_grpmageUpdate = '';

  // State field(s) for CellName widget.
  FocusNode? cellNameFocusNode;
  TextEditingController? cellNameTextController;
  String? Function(BuildContext, String?)? cellNameTextControllerValidator;
  String? _cellNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'oc1uacsd' /* Field is required */,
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

  // Stores action output result for [Backend Call - API (allLeaders)] action in Icon widget.
  ApiCallResponse? getAllLeadersGrp;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? validateForm;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<CellsRow>? editGrp;

  @override
  void initState(BuildContext context) {
    cellNameTextControllerValidator = _cellNameTextControllerValidator;
  }

  @override
  void dispose() {
    cellNameFocusNode?.dispose();
    cellNameTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    expandableExpandableController.dispose();
  }
}
