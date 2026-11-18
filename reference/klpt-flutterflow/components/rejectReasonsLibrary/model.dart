import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'reject_reasons_library_widget.dart' show RejectReasonsLibraryWidget;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RejectReasonsLibraryModel
    extends FlutterFlowModel<RejectReasonsLibraryWidget> {
  ///  State fields for stateful widgets in this component.

  final formKey = GlobalKey<FormState>();
  // State field(s) for rejectReasons widget.
  FocusNode? rejectReasonsFocusNode;
  TextEditingController? rejectReasonsTextController;
  String? Function(BuildContext, String?)? rejectReasonsTextControllerValidator;
  String? _rejectReasonsTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'npqfhre4' /* Write reasons here is required */,
      );
    }

    return null;
  }

  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<LibraryAccessRequestsRow>? rejectReasons;
  // Stores action output result for [Backend Call - API (libraryAccessRequests)] action in Button widget.
  ApiCallResponse? userAccessRequests2s;

  @override
  void initState(BuildContext context) {
    rejectReasonsTextControllerValidator =
        _rejectReasonsTextControllerValidator;
  }

  @override
  void dispose() {
    rejectReasonsFocusNode?.dispose();
    rejectReasonsTextController?.dispose();
  }
}
