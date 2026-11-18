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
import 'edit_profile_widget.dart' show EditProfileWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditProfileModel extends FlutterFlowModel<EditProfileWidget> {
  ///  Local state fields for this page.

  DateTime? birthdate;

  DateTime? annivessaryDate;

  String? profileImage;

  bool? isPastor;

  String? profileImageHashed;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_memberImage1 = false;
  FFUploadedFile uploadedLocalFile_memberImage1 =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_memberImage1 = '';

  // State field(s) for username widget.
  FocusNode? usernameFocusNode;
  TextEditingController? usernameTextController;
  String? Function(BuildContext, String?)? usernameTextControllerValidator;
  // State field(s) for FirstName widget.
  FocusNode? firstNameFocusNode;
  TextEditingController? firstNameTextController;
  String? Function(BuildContext, String?)? firstNameTextControllerValidator;
  // State field(s) for MiddleName widget.
  FocusNode? middleNameFocusNode;
  TextEditingController? middleNameTextController;
  String? Function(BuildContext, String?)? middleNameTextControllerValidator;
  // State field(s) for SurName widget.
  FocusNode? surNameFocusNode;
  TextEditingController? surNameTextController;
  String? Function(BuildContext, String?)? surNameTextControllerValidator;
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
  // State field(s) for Email widget.
  FocusNode? emailFocusNode;
  TextEditingController? emailTextController;
  String? Function(BuildContext, String?)? emailTextControllerValidator;
  // State field(s) for Address widget.
  FocusNode? addressFocusNode;
  TextEditingController? addressTextController;
  String? Function(BuildContext, String?)? addressTextControllerValidator;
  DateTime? datePicked1;
  // State field(s) for certifiedPastor widget.
  int? certifiedPastorValue;
  FormFieldController<int>? certifiedPastorValueController;
  // State field(s) for viewMaritalStatus widget.
  String? viewMaritalStatusValue;
  FormFieldController<String>? viewMaritalStatusValueController;
  // State field(s) for MaritalStatus widget.
  String? maritalStatusValue;
  FormFieldController<String>? maritalStatusValueController;
  DateTime? datePicked2;
  // State field(s) for Family widget.
  String? familyValue;
  FormFieldController<String>? familyValueController;
  // State field(s) for viewEducationLevel widget.
  String? viewEducationLevelValue;
  FormFieldController<String>? viewEducationLevelValueController;
  // State field(s) for educationLevel widget.
  String? educationLevelValue;
  FormFieldController<String>? educationLevelValueController;
  // State field(s) for viewOccupation widget.
  String? viewOccupationValue;
  FormFieldController<String>? viewOccupationValueController;
  // State field(s) for Occupation widget.
  List<String>? occupationValue;
  FormFieldController<List<String>>? occupationValueController;
  // State field(s) for otherOccupation widget.
  FocusNode? otherOccupationFocusNode;
  TextEditingController? otherOccupationTextController;
  String? Function(BuildContext, String?)?
      otherOccupationTextControllerValidator;
  // State field(s) for viewEmploStatus widget.
  String? viewEmploStatusValue;
  FormFieldController<String>? viewEmploStatusValueController;
  // State field(s) for EmploymentStatus widget.
  String? employmentStatusValue;
  FormFieldController<String>? employmentStatusValueController;
  // State field(s) for Cell widget.
  String? cellValue;
  FormFieldController<String>? cellValueController;
  // State field(s) for Departments widget.
  List<String>? departmentsValue;
  FormFieldController<List<String>>? departmentsValueController;
  // State field(s) for Group widget.
  List<String>? groupValue;
  FormFieldController<List<String>>? groupValueController;
  // State field(s) for viewTalents widget.
  String? viewTalentsValue;
  FormFieldController<String>? viewTalentsValueController;
  // State field(s) for GiftsOrTalents widget.
  List<String>? giftsOrTalentsValue;
  FormFieldController<List<String>>? giftsOrTalentsValueController;
  // State field(s) for OtherTalents widget.
  FocusNode? otherTalentsFocusNode;
  TextEditingController? otherTalentsTextController;
  String? Function(BuildContext, String?)? otherTalentsTextControllerValidator;
  // State field(s) for viewHobbies widget.
  String? viewHobbiesValue;
  FormFieldController<String>? viewHobbiesValueController;
  // State field(s) for Hobbies widget.
  List<String>? hobbiesValue;
  FormFieldController<List<String>>? hobbiesValueController;
  // State field(s) for otherHobbies widget.
  FocusNode? otherHobbiesFocusNode;
  TextEditingController? otherHobbiesTextController;
  String? Function(BuildContext, String?)? otherHobbiesTextControllerValidator;
  // State field(s) for Instagram widget.
  FocusNode? instagramFocusNode;
  TextEditingController? instagramTextController;
  String? Function(BuildContext, String?)? instagramTextControllerValidator;
  // State field(s) for Facebook widget.
  FocusNode? facebookFocusNode;
  TextEditingController? facebookTextController;
  String? Function(BuildContext, String?)? facebookTextControllerValidator;
  // State field(s) for tiktok widget.
  FocusNode? tiktokFocusNode;
  TextEditingController? tiktokTextController;
  String? Function(BuildContext, String?)? tiktokTextControllerValidator;
  // State field(s) for xTwitter widget.
  FocusNode? xTwitterFocusNode;
  TextEditingController? xTwitterTextController;
  String? Function(BuildContext, String?)? xTwitterTextControllerValidator;
  // State field(s) for Youtube widget.
  FocusNode? youtubeFocusNode;
  TextEditingController? youtubeTextController;
  String? Function(BuildContext, String?)? youtubeTextControllerValidator;
  // State field(s) for whatsapp widget.
  FocusNode? whatsappFocusNode;
  TextEditingController? whatsappTextController;
  String? Function(BuildContext, String?)? whatsappTextControllerValidator;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode1;
  TextEditingController? descriptionTextController1;
  String? Function(BuildContext, String?)? descriptionTextController1Validator;
  // State field(s) for description widget.
  FocusNode? descriptionFocusNode2;
  TextEditingController? descriptionTextController2;
  String? Function(BuildContext, String?)? descriptionTextController2Validator;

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

  final _hobbiesManager = FutureRequestManager<List<HobbiesRow>>();
  Future<List<HobbiesRow>> hobbies({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<HobbiesRow>> Function() requestFn,
  }) =>
      _hobbiesManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearHobbiesCache() => _hobbiesManager.clear();
  void clearHobbiesCacheKey(String? uniqueKey) =>
      _hobbiesManager.clearRequest(uniqueKey);

  final _grpsManager = FutureRequestManager<List<GroupsRow>>();
  Future<List<GroupsRow>> grps({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<GroupsRow>> Function() requestFn,
  }) =>
      _grpsManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearGrpsCache() => _grpsManager.clear();
  void clearGrpsCacheKey(String? uniqueKey) =>
      _grpsManager.clearRequest(uniqueKey);

  @override
  void initState(BuildContext context) {}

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

    instagramFocusNode?.dispose();
    instagramTextController?.dispose();

    facebookFocusNode?.dispose();
    facebookTextController?.dispose();

    tiktokFocusNode?.dispose();
    tiktokTextController?.dispose();

    xTwitterFocusNode?.dispose();
    xTwitterTextController?.dispose();

    youtubeFocusNode?.dispose();
    youtubeTextController?.dispose();

    whatsappFocusNode?.dispose();
    whatsappTextController?.dispose();

    descriptionFocusNode1?.dispose();
    descriptionTextController1?.dispose();

    descriptionFocusNode2?.dispose();
    descriptionTextController2?.dispose();

    /// Dispose query cache managers for this widget.

    clearMaritalStatusCache();

    clearEmploStatusCache();

    clearCellCache();

    clearDptCache();

    clearHobbiesCache();

    clearGrpsCache();
  }
}
