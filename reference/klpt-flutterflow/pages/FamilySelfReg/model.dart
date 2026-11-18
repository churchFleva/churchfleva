import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import '/leadership/select_leader/select_leader_widget.dart';
import 'dart:ui';
import 'family_self_reg_widget.dart' show FamilySelfRegWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class FamilySelfRegModel extends FlutterFlowModel<FamilySelfRegWidget> {
  ///  Local state fields for this page.

  List<SelectedLeaderStruct> selectedHeadOfFamily = [];
  void addToSelectedHeadOfFamily(SelectedLeaderStruct item) =>
      selectedHeadOfFamily.add(item);
  void removeFromSelectedHeadOfFamily(SelectedLeaderStruct item) =>
      selectedHeadOfFamily.remove(item);
  void removeAtIndexFromSelectedHeadOfFamily(int index) =>
      selectedHeadOfFamily.removeAt(index);
  void insertAtIndexInSelectedHeadOfFamily(
          int index, SelectedLeaderStruct item) =>
      selectedHeadOfFamily.insert(index, item);
  void updateSelectedHeadOfFamilyAtIndex(
          int index, Function(SelectedLeaderStruct) updateFn) =>
      selectedHeadOfFamily[index] = updateFn(selectedHeadOfFamily[index]);

  int index = 0;

  bool? isBeliever;

  String? outsiderMemberPhoto;

  int viewinactiveRadio = 0;

  ///  State fields for stateful widgets in this page.

  final formKey2 = GlobalKey<FormState>();
  final formKey1 = GlobalKey<FormState>();
  bool isDataUploading_uploadFamilyImage12 = false;
  FFUploadedFile uploadedLocalFile_uploadFamilyImage12 =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadFamilyImage12 = '';

  // State field(s) for familyName widget.
  FocusNode? familyNameFocusNode;
  TextEditingController? familyNameTextController;
  String? Function(BuildContext, String?)? familyNameTextControllerValidator;
  String? _familyNameTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'yufxnfp2' /* Field is required */,
      );
    }

    return null;
  }

  // Stores action output result for [Validate Form] action in Text widget.
  bool? validateForm1;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController1;

  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController2;

  // State field(s) for relationship widget.
  FocusNode? relationshipFocusNode;
  TextEditingController? relationshipTextController;
  String? Function(BuildContext, String?)? relationshipTextControllerValidator;
  String? _relationshipTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'gzfk67wp' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for fName widget.
  FocusNode? fNameFocusNode;
  TextEditingController? fNameTextController;
  String? Function(BuildContext, String?)? fNameTextControllerValidator;
  String? _fNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'ojbmge11' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for mName widget.
  FocusNode? mNameFocusNode;
  TextEditingController? mNameTextController;
  String? Function(BuildContext, String?)? mNameTextControllerValidator;
  // State field(s) for surName widget.
  FocusNode? surNameFocusNode;
  TextEditingController? surNameTextController;
  String? Function(BuildContext, String?)? surNameTextControllerValidator;
  String? _surNameTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'do4zwzgi' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for age widget.
  FocusNode? ageFocusNode;
  TextEditingController? ageTextController;
  String? Function(BuildContext, String?)? ageTextControllerValidator;
  // State field(s) for Gender widget.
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
  // State field(s) for OccupationSkills widget.
  List<String>? occupationSkillsValue;
  FormFieldController<List<String>>? occupationSkillsValueController;
  // State field(s) for MaritalStaus widget.
  String? maritalStausValue;
  FormFieldController<String>? maritalStausValueController;
  // State field(s) for descriptionForNonChurchMember widget.
  FocusNode? descriptionForNonChurchMemberFocusNode;
  TextEditingController? descriptionForNonChurchMemberTextController;
  String? Function(BuildContext, String?)?
      descriptionForNonChurchMemberTextControllerValidator;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? validateForm;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController3;

  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;

  @override
  void initState(BuildContext context) {
    familyNameTextControllerValidator = _familyNameTextControllerValidator;
    relationshipTextControllerValidator = _relationshipTextControllerValidator;
    fNameTextControllerValidator = _fNameTextControllerValidator;
    surNameTextControllerValidator = _surNameTextControllerValidator;
  }

  @override
  void dispose() {
    familyNameFocusNode?.dispose();
    familyNameTextController?.dispose();

    expandableExpandableController1.dispose();
    expandableExpandableController2.dispose();
    relationshipFocusNode?.dispose();
    relationshipTextController?.dispose();

    fNameFocusNode?.dispose();
    fNameTextController?.dispose();

    mNameFocusNode?.dispose();
    mNameTextController?.dispose();

    surNameFocusNode?.dispose();
    surNameTextController?.dispose();

    ageFocusNode?.dispose();
    ageTextController?.dispose();

    phoneNumberFocusNode?.dispose();
    phoneNumberTextController?.dispose();

    addressFocusNode?.dispose();
    addressTextController?.dispose();

    descriptionForNonChurchMemberFocusNode?.dispose();
    descriptionForNonChurchMemberTextController?.dispose();

    expandableExpandableController3.dispose();
    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();
  }
}
