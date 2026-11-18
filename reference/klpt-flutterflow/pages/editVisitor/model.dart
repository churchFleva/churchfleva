import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_radio_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/request_manager.dart';

import 'edit_visitor_widget.dart' show EditVisitorWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditVisitorModel extends FlutterFlowModel<EditVisitorWidget> {
  ///  Local state fields for this page.

  DateTime? birthdate;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_guestImage = false;
  FFUploadedFile uploadedLocalFile_guestImage =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_guestImage = '';

  // State field(s) for RadioButton widget.
  FormFieldController<String>? radioButtonValueController;
  // State field(s) for fname widget.
  FocusNode? fnameFocusNode;
  TextEditingController? fnameTextController;
  String? Function(BuildContext, String?)? fnameTextControllerValidator;
  String? _fnameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'wqo8g4rf' /* Please enter an age for the pa... */,
      );
    }

    return null;
  }

  // State field(s) for middleName widget.
  FocusNode? middleNameFocusNode;
  TextEditingController? middleNameTextController;
  String? Function(BuildContext, String?)? middleNameTextControllerValidator;
  // State field(s) for lname widget.
  FocusNode? lnameFocusNode;
  TextEditingController? lnameTextController;
  String? Function(BuildContext, String?)? lnameTextControllerValidator;
  // State field(s) for age widget.
  FocusNode? ageFocusNode;
  TextEditingController? ageTextController;
  String? Function(BuildContext, String?)? ageTextControllerValidator;
  // State field(s) for gender widget.
  String? genderValue;
  FormFieldController<String>? genderValueController;
  // State field(s) for phoneNumber widget.
  FocusNode? phoneNumberFocusNode;
  TextEditingController? phoneNumberTextController;
  String? Function(BuildContext, String?)? phoneNumberTextControllerValidator;
  // State field(s) for address widget.
  FocusNode? addressFocusNode;
  TextEditingController? addressTextController;
  String? Function(BuildContext, String?)? addressTextControllerValidator;
  DateTime? datePicked;
  // State field(s) for Occupation widget.
  List<String>? occupationValue;
  FormFieldController<List<String>>? occupationValueController;
  // State field(s) for otherOccupation widget.
  FocusNode? otherOccupationFocusNode;
  TextEditingController? otherOccupationTextController;
  String? Function(BuildContext, String?)?
      otherOccupationTextControllerValidator;
  // State field(s) for MaritalStatus widget.
  String? maritalStatusValue;
  FormFieldController<String>? maritalStatusValueController;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;

  /// Query cache managers for this widget.

  final _maritalStatusManager = FutureRequestManager<List<MaritalStatusRow>>();
  Future<List<MaritalStatusRow>> maritalStatus({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<MaritalStatusRow>> Function() requestFn,
  }) =>
      _maritalStatusManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearMaritalStatusCache() => _maritalStatusManager.clear();
  void clearMaritalStatusCacheKey(String? uniqueKey) =>
      _maritalStatusManager.clearRequest(uniqueKey);

  @override
  void initState(BuildContext context) {
    fnameTextControllerValidator = _fnameTextControllerValidator;
  }

  @override
  void dispose() {
    fnameFocusNode?.dispose();
    fnameTextController?.dispose();

    middleNameFocusNode?.dispose();
    middleNameTextController?.dispose();

    lnameFocusNode?.dispose();
    lnameTextController?.dispose();

    ageFocusNode?.dispose();
    ageTextController?.dispose();

    phoneNumberFocusNode?.dispose();
    phoneNumberTextController?.dispose();

    addressFocusNode?.dispose();
    addressTextController?.dispose();

    otherOccupationFocusNode?.dispose();
    otherOccupationTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    /// Dispose query cache managers for this widget.

    clearMaritalStatusCache();
  }

  /// Additional helper methods.
  String? get radioButtonValue => radioButtonValueController?.value;
}
