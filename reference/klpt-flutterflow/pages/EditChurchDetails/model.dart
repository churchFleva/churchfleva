import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_radio_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'edit_church_details_widget.dart' show EditChurchDetailsWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditChurchDetailsModel extends FlutterFlowModel<EditChurchDetailsWidget> {
  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for ChurchName widget.
  FocusNode? churchNameFocusNode;
  TextEditingController? churchNameTextController;
  String? Function(BuildContext, String?)? churchNameTextControllerValidator;
  String? _churchNameTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        '2gsjdc7h' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for ChurchStatus widget.
  FormFieldController<String>? churchStatusValueController;
  // State field(s) for State widget.
  String? stateValue;
  FormFieldController<String>? stateValueController;
  // State field(s) for Address widget.
  FocusNode? addressFocusNode;
  TextEditingController? addressTextController;
  String? Function(BuildContext, String?)? addressTextControllerValidator;
  String? _addressTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'uytrwz3y' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for Geolocation widget.
  FocusNode? geolocationFocusNode;
  TextEditingController? geolocationTextController;
  String? Function(BuildContext, String?)? geolocationTextControllerValidator;
  String? _geolocationTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'k5on0b6b' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for DropDown widget.
  String? dropDownValue1;
  FormFieldController<String>? dropDownValueController1;
  // State field(s) for DropDown widget.
  String? dropDownValue2;
  FormFieldController<String>? dropDownValueController2;
  // State field(s) for AboutChurch widget.
  late ExpandableController aboutChurchExpandableController;

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController4;
  String? Function(BuildContext, String?)? textController4Validator;
  // State field(s) for cell widget.
  String? cellValue;
  FormFieldController<String>? cellValueController;
  // State field(s) for dpt widget.
  String? dptValue;
  FormFieldController<String>? dptValueController;
  // State field(s) for Grp widget.
  String? grpValue;
  FormFieldController<String>? grpValueController;
  // State field(s) for Families widget.
  String? familiesValue;
  FormFieldController<String>? familiesValueController;

  @override
  void initState(BuildContext context) {
    churchNameTextControllerValidator = _churchNameTextControllerValidator;
    addressTextControllerValidator = _addressTextControllerValidator;
    geolocationTextControllerValidator = _geolocationTextControllerValidator;
  }

  @override
  void dispose() {
    churchNameFocusNode?.dispose();
    churchNameTextController?.dispose();

    addressFocusNode?.dispose();
    addressTextController?.dispose();

    geolocationFocusNode?.dispose();
    geolocationTextController?.dispose();

    aboutChurchExpandableController.dispose();
    textFieldFocusNode?.dispose();
    textController4?.dispose();
  }

  /// Additional helper methods.
  String? get churchStatusValue => churchStatusValueController?.value;
}
