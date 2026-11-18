import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/request_manager.dart';

import '/index.dart';
import 'edit_gospel_lead_widget.dart' show EditGospelLeadWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditGospelLeadModel extends FlutterFlowModel<EditGospelLeadWidget> {
  ///  Local state fields for this page.

  String? photo;

  List<String> occupations = [];
  void addToOccupations(String item) => occupations.add(item);
  void removeFromOccupations(String item) => occupations.remove(item);
  void removeAtIndexFromOccupations(int index) => occupations.removeAt(index);
  void insertAtIndexInOccupations(int index, String item) =>
      occupations.insert(index, item);
  void updateOccupationsAtIndex(int index, Function(String) updateFn) =>
      occupations[index] = updateFn(occupations[index]);

  int index = 0;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_uploadDataEbuu = false;
  FFUploadedFile uploadedLocalFile_uploadDataEbuu =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataEbuu = '';

  // State field(s) for fname widget.
  FocusNode? fnameFocusNode;
  TextEditingController? fnameTextController;
  String? Function(BuildContext, String?)? fnameTextControllerValidator;
  String? _fnameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        '12afprgq' /* Please enter an age for the pa... */,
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
  // State field(s) for phoneNumber widget.
  FocusNode? phoneNumberFocusNode;
  TextEditingController? phoneNumberTextController;
  String? Function(BuildContext, String?)? phoneNumberTextControllerValidator;
  // State field(s) for email widget.
  FocusNode? emailFocusNode;
  TextEditingController? emailTextController;
  String? Function(BuildContext, String?)? emailTextControllerValidator;
  // State field(s) for address widget.
  FocusNode? addressFocusNode;
  TextEditingController? addressTextController;
  String? Function(BuildContext, String?)? addressTextControllerValidator;
  // State field(s) for gender widget.
  String? genderValue;
  FormFieldController<String>? genderValueController;
  // State field(s) for ageGroup widget.
  int? ageGroupValue;
  FormFieldController<int>? ageGroupValueController;
  // State field(s) for Occupation widget.
  List<String>? occupationValue;
  FormFieldController<List<String>>? occupationValueController;
  // State field(s) for otherOccupation widget.
  FocusNode? otherOccupationFocusNode;
  TextEditingController? otherOccupationTextController;
  String? Function(BuildContext, String?)?
      otherOccupationTextControllerValidator;
  // State field(s) for MaritalStatus widget.
  int? maritalStatusValue;
  FormFieldController<int>? maritalStatusValueController;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // State field(s) for commitmentStatus widget.
  int? commitmentStatusValue;
  FormFieldController<int>? commitmentStatusValueController;
  // State field(s) for programme widget.
  int? programmeValue;
  FormFieldController<int>? programmeValueController;
  // State field(s) for subprogramme widget.
  int? subprogrammeValue;
  FormFieldController<int>? subprogrammeValueController;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? validteFormGospelContact;
  // Stores action output result for [Backend Call - Query Rows] action in Button widget.
  List<EvangelismProgrammesRow>? getProgrammeCategoryID;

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

    emailFocusNode?.dispose();
    emailTextController?.dispose();

    addressFocusNode?.dispose();
    addressTextController?.dispose();

    otherOccupationFocusNode?.dispose();
    otherOccupationTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    /// Dispose query cache managers for this widget.

    clearMaritalStatusCache();
  }
}
