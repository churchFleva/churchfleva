import '/auth/custom_auth/auth_util.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/select_region_or_city_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'sign_in_sign_up_options_widget.dart' show SignInSignUpOptionsWidget;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SignInSignUpOptionsModel
    extends FlutterFlowModel<SignInSignUpOptionsWidget> {
  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Query Rows] action in signInSignUpOptions widget.
  List<PermissionsRow>? listOfPermission;
  // Stores action output result for [Custom Action - googleSignIn] action in Container widget.
  GoogleAuthStruct? googleAuthentication;
  // Stores action output result for [Backend Call - Insert Row] action in Container widget.
  UsersRow? createUserWithGoogle;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
