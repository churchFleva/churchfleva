import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/library_request_shimmering_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/library/reject_reasons_library/reject_reasons_library_widget.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'library_access_request_widget.dart' show LibraryAccessRequestWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class LibraryAccessRequestModel
    extends FlutterFlowModel<LibraryAccessRequestWidget> {
  ///  Local state fields for this page.

  Responce? responce = Responce.Pending;

  bool isLoaded = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (libraryAccessRequests)] action in libraryAccessRequest widget.
  ApiCallResponse? userAccessRequests;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for LibraryRequestShimmering component.
  late LibraryRequestShimmeringModel libraryRequestShimmeringModel1;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<LibraryAccessRequestsRow>? acceptRequest;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryUserAccessRow? addUserToAccess;
  // Stores action output result for [Backend Call - API (libraryAccessRequests)] action in Button widget.
  ApiCallResponse? userAccessRequests1s;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel2;
  // Model for LibraryRequestShimmering component.
  late LibraryRequestShimmeringModel libraryRequestShimmeringModel2;

  @override
  void initState(BuildContext context) {
    emptyStateDynamicModel1 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryRequestShimmeringModel1 =
        createModel(context, () => LibraryRequestShimmeringModel());
    emptyStateDynamicModel2 =
        createModel(context, () => EmptyStateDynamicModel());
    libraryRequestShimmeringModel2 =
        createModel(context, () => LibraryRequestShimmeringModel());
  }

  @override
  void dispose() {
    emptyStateDynamicModel1.dispose();
    libraryRequestShimmeringModel1.dispose();
    emptyStateDynamicModel2.dispose();
    libraryRequestShimmeringModel2.dispose();
  }
}
