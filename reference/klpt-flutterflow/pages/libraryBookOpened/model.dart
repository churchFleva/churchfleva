import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/library/record_transaction_library/record_transaction_library_widget.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'library_book_opened_widget.dart' show LibraryBookOpenedWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

class LibraryBookOpenedModel extends FlutterFlowModel<LibraryBookOpenedWidget> {
  ///  Local state fields for this page.

  bool? readOnline;

  bool? isDownloading;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Query Rows] action in libraryBookOpened widget.
  List<LibraryAccessRequestsRow>? getUserAccessRequest;
  // Stores action output result for [Backend Call - Query Rows] action in libraryBookOpened widget.
  List<LibraryUserAccessRow>? itemAccess;
  // Model for userProfileWithoutRoles component.
  late UserProfileWithoutRolesModel userProfileWithoutRolesModel;
  // State field(s) for CheckboxOnline widget.
  bool? checkboxOnlineValue;
  // State field(s) for CheckboxDownload widget.
  bool? checkboxDownloadValue;

  @override
  void initState(BuildContext context) {
    userProfileWithoutRolesModel =
        createModel(context, () => UserProfileWithoutRolesModel());
  }

  @override
  void dispose() {
    userProfileWithoutRolesModel.dispose();
  }
}
