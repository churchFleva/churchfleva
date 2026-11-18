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
import 'member_self_reg_widget.dart' show MemberSelfRegWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MemberSelfRegModel extends FlutterFlowModel<MemberSelfRegWidget> {
  ///  Local state fields for this page.

  DateTime? birthdate;

  DateTime? annivessaryDate;

  bool? isPastor;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_memberImage2 = false;
  FFUploadedFile uploadedLocalFile_memberImage2 =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_memberImage2 = '';

  // State field(s) for username widget.
  FocusNode? usernameFocusNode;
  TextEditingController? usernameTextController;
  String? Function(BuildContext, String?)? usernameTextControllerValidator;
  String? _usernameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        '2qgvlqwo' /* Please enter an age for the pa... */,
      );
    }

    return null;
  }

  // State field(s) for FirstName widget.
  FocusNode? firstNameFocusNode;
  TextEditingController? firstNameTextController;
  String? Function(BuildContext, String?)? firstNameTextControllerValidator;
  String? _firstNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'mgbtv2dl' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for MiddleName widget.
  FocusNode? middleNameFocusNode;
  TextEditingController? middleNameTextController;
  String? Function(BuildContext, String?)? middleNameTextControllerValidator;
  // State field(s) for SurName widget.
  FocusNode? surNameFocusNode;
  TextEditingController? surNameTextController;
  String? Function(BuildContext, String?)? surNameTextControllerValidator;
  String? _surNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'malyd5ff' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for age widget.
  FocusNode? ageFocusNode;
  TextEditingController? ageTextController;
  String? Function(BuildContext, String?)? ageTextControllerValidator;
  // State field(s) for ageGroup widget.
  String? ageGroupValue;
  FormFieldController<String>? ageGroupValueController;
  Stream<List<AgeGroupsRow>>? ageGroupSupabaseStream;
  // State field(s) for Gender widget.
  String? genderValue;
  FormFieldController<String>? genderValueController;
  // State field(s) for phoneNumber widget.
  FocusNode? phoneNumberFocusNode;
  TextEditingController? phoneNumberTextController;
  String? Function(BuildContext, String?)? phoneNumberTextControllerValidator;
  String? _phoneNumberTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

  // State field(s) for Email widget.
  FocusNode? emailFocusNode;
  TextEditingController? emailTextController;
  String? Function(BuildContext, String?)? emailTextControllerValidator;
  // State field(s) for Address widget.
  FocusNode? addressFocusNode;
  TextEditingController? addressTextController;
  String? Function(BuildContext, String?)? addressTextControllerValidator;
  String? _addressTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        '1pdq8aa7' /* Field is required */,
      );
    }

    return null;
  }

  DateTime? datePicked1;
  // State field(s) for viewMaritalStatus widget.
  int? viewMaritalStatusValue;
  FormFieldController<int>? viewMaritalStatusValueController;
  // State field(s) for maritalStatusDrop widget.
  String? maritalStatusDropValue;
  FormFieldController<String>? maritalStatusDropValueController;
  DateTime? datePicked2;
  // State field(s) for certifiedPastor widget.
  int? certifiedPastorValue;
  FormFieldController<int>? certifiedPastorValueController;
  // State field(s) for Family widget.
  String? familyValue;
  FormFieldController<String>? familyValueController;
  // State field(s) for viewEducationLevel widget.
  int? viewEducationLevelValue;
  FormFieldController<int>? viewEducationLevelValueController;
  // State field(s) for educationLevel widget.
  String? educationLevelValue;
  FormFieldController<String>? educationLevelValueController;
  // State field(s) for viewOccupation widget.
  int? viewOccupationValue;
  FormFieldController<int>? viewOccupationValueController;
  // State field(s) for Occupation widget.
  List<String>? occupationValue;
  FormFieldController<List<String>>? occupationValueController;
  // State field(s) for otherOccupation widget.
  FocusNode? otherOccupationFocusNode;
  TextEditingController? otherOccupationTextController;
  String? Function(BuildContext, String?)?
      otherOccupationTextControllerValidator;
  // State field(s) for viewEmploStatus widget.
  int? viewEmploStatusValue;
  FormFieldController<int>? viewEmploStatusValueController;
  // State field(s) for EmploymentStatus widget.
  String? employmentStatusValue;
  FormFieldController<String>? employmentStatusValueController;
  // State field(s) for Cell widget.
  String? cellValue1;
  FormFieldController<String>? cellValueController1;
  // State field(s) for Cell widget.
  String? cellValue2;
  FormFieldController<String>? cellValueController2;
  // State field(s) for Departments widget.
  List<String>? departmentsValue;
  FormFieldController<List<String>>? departmentsValueController;
  // State field(s) for Group widget.
  List<String>? groupValue;
  FormFieldController<List<String>>? groupValueController;
  // State field(s) for viewTalents widget.
  int? viewTalentsValue;
  FormFieldController<int>? viewTalentsValueController;
  // State field(s) for GiftsOrTalents widget.
  List<String>? giftsOrTalentsValue;
  FormFieldController<List<String>>? giftsOrTalentsValueController;
  // State field(s) for OtherTalents widget.
  FocusNode? otherTalentsFocusNode;
  TextEditingController? otherTalentsTextController;
  String? Function(BuildContext, String?)? otherTalentsTextControllerValidator;
  // State field(s) for viewHobbies widget.
  int? viewHobbiesValue;
  FormFieldController<int>? viewHobbiesValueController;
  // State field(s) for Hobbies widget.
  List<String>? hobbiesValue;
  FormFieldController<List<String>>? hobbiesValueController;
  // State field(s) for otherHobbies widget.
  FocusNode? otherHobbiesFocusNode;
  TextEditingController? otherHobbiesTextController;
  String? Function(BuildContext, String?)? otherHobbiesTextControllerValidator;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode1;
  TextEditingController? descriptionTextController1;
  String? Function(BuildContext, String?)? descriptionTextController1Validator;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode2;
  TextEditingController? descriptionTextController2;
  String? Function(BuildContext, String?)? descriptionTextController2Validator;

  /// Query cache managers for this widget.

  final _dptManager = FutureRequestManager<List<DepartmentsRow>>();
  Future<List<DepartmentsRow>> dpt({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<DepartmentsRow>> Function() requestFn,
  }) =>
      _dptManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearDptCache() => _dptManager.clear();
  void clearDptCacheKey(String? uniqueKey) =>
      _dptManager.clearRequest(uniqueKey);

  final _cellManager = FutureRequestManager<List<CellsRow>>();
  Future<List<CellsRow>> cell({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<CellsRow>> Function() requestFn,
  }) =>
      _cellManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearCellCache() => _cellManager.clear();
  void clearCellCacheKey(String? uniqueKey) =>
      _cellManager.clearRequest(uniqueKey);

  final _emploStatusManager = FutureRequestManager<List<EmploymentStatusRow>>();
  Future<List<EmploymentStatusRow>> emploStatus({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<EmploymentStatusRow>> Function() requestFn,
  }) =>
      _emploStatusManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearEmploStatusCache() => _emploStatusManager.clear();
  void clearEmploStatusCacheKey(String? uniqueKey) =>
      _emploStatusManager.clearRequest(uniqueKey);

  final _grpManager = FutureRequestManager<List<GroupsRow>>();
  Future<List<GroupsRow>> grp({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<GroupsRow>> Function() requestFn,
  }) =>
      _grpManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearGrpCache() => _grpManager.clear();
  void clearGrpCacheKey(String? uniqueKey) =>
      _grpManager.clearRequest(uniqueKey);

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

  final _hobbiesQueryManager = FutureRequestManager<List<HobbiesRow>>();
  Future<List<HobbiesRow>> hobbiesQuery({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<HobbiesRow>> Function() requestFn,
  }) =>
      _hobbiesQueryManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearHobbiesQueryCache() => _hobbiesQueryManager.clear();
  void clearHobbiesQueryCacheKey(String? uniqueKey) =>
      _hobbiesQueryManager.clearRequest(uniqueKey);

  @override
  void initState(BuildContext context) {
    usernameTextControllerValidator = _usernameTextControllerValidator;
    firstNameTextControllerValidator = _firstNameTextControllerValidator;
    surNameTextControllerValidator = _surNameTextControllerValidator;
    phoneNumberTextControllerValidator = _phoneNumberTextControllerValidator;
    addressTextControllerValidator = _addressTextControllerValidator;
  }

  @override
  void dispose() {
    usernameFocusNode?.dispose();
    usernameTextController?.dispose();

    firstNameFocusNode?.dispose();
    firstNameTextController?.dispose();

    middleNameFocusNode?.dispose();
    middleNameTextController?.dispose();

    surNameFocusNode?.dispose();
    surNameTextController?.dispose();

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

    otherTalentsFocusNode?.dispose();
    otherTalentsTextController?.dispose();

    otherHobbiesFocusNode?.dispose();
    otherHobbiesTextController?.dispose();

    descriptionFocusNode1?.dispose();
    descriptionTextController1?.dispose();

    descriptionFocusNode2?.dispose();
    descriptionTextController2?.dispose();

    /// Dispose query cache managers for this widget.

    clearDptCache();

    clearCellCache();

    clearEmploStatusCache();

    clearGrpCache();

    clearMaritalStatusCache();

    clearHobbiesQueryCache();
  }
}
