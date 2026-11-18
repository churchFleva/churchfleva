import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/select_region_or_city_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_language_selector.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'login_widget.dart' show LoginWidget;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LoginModel extends FlutterFlowModel<LoginWidget> {
  ///  Local state fields for this page.

  String? phoneNumber;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // State field(s) for passwordPhone widget.
  late FocusNode passwordPhonePasswordVisibilityFocusNode;
  FocusNode? passwordPhoneFocusNode;
  TextEditingController? passwordPhoneTextController;
  late bool passwordPhoneVisibility;
  String? Function(BuildContext, String?)? passwordPhoneTextControllerValidator;
  // Stores action output result for [Backend Call - API (phoneSignin)] action in Button widget.
  ApiCallResponse? signinWithPhone;
  // Stores action output result for [Custom Action - googleSignIn] action in Container widget.
  GoogleAuthStruct? googleAuthentication2;
  // Stores action output result for [Backend Call - Query Rows] action in Container widget.
  List<UsersRow>? checkIfUserExistWithGoogle2;
  // State field(s) for emailAddress widget.
  FocusNode? emailAddressFocusNode;
  TextEditingController? emailAddressTextController;
  String? Function(BuildContext, String?)? emailAddressTextControllerValidator;
  String? _emailAddressTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'vogvmvnx' /* Email is required */,
      );
    }

    return null;
  }

  // State field(s) for password widget.
  late FocusNode passwordPasswordVisibilityFocusNode;
  FocusNode? passwordFocusNode;
  TextEditingController? passwordTextController;
  late bool passwordVisibility;
  String? Function(BuildContext, String?)? passwordTextControllerValidator;
  String? _passwordTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        '0fum2o69' /* Password is required */,
      );
    }

    return null;
  }

  // Stores action output result for [Validate Form] action in Button widget.
  bool? validateEmailAuth;
  // Stores action output result for [Backend Call - API (emailSignin)] action in Button widget.
  ApiCallResponse? emailSignin;
  // Stores action output result for [Custom Action - googleSignIn] action in Container widget.
  GoogleAuthStruct? googleAuthentication1;
  // Stores action output result for [Backend Call - Query Rows] action in Container widget.
  List<UsersRow>? checkIfUserExistWithGoogle1;

  @override
  void initState(BuildContext context) {
    passwordPhonePasswordVisibilityFocusNode = FocusNode();
    passwordPhoneVisibility = false;
    emailAddressTextControllerValidator = _emailAddressTextControllerValidator;
    passwordPasswordVisibilityFocusNode = FocusNode();
    passwordVisibility = false;
    passwordTextControllerValidator = _passwordTextControllerValidator;
  }

  @override
  void dispose() {
    tabBarController?.dispose();
    passwordPhoneFocusNode?.dispose();
    passwordPhoneTextController?.dispose();
    passwordPhonePasswordVisibilityFocusNode.dispose();
    emailAddressFocusNode?.dispose();
    emailAddressTextController?.dispose();

    passwordFocusNode?.dispose();
    passwordTextController?.dispose();
    passwordPasswordVisibilityFocusNode.dispose();
  }
}
