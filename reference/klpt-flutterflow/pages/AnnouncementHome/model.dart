import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/library_request_shimmering_widget.dart';
import '/components/user_with_just_username_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'announcement_home_widget.dart' show AnnouncementHomeWidget;
import 'package:styled_divider/styled_divider.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class AnnouncementHomeModel extends FlutterFlowModel<AnnouncementHomeWidget> {
  ///  Local state fields for this page.

  bool? isLoaded = false;

  IsBroadcasted? isBroadcasted = IsBroadcasted.no;

  DaysRange? daysRange = DaysRange.all;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (announcements)] action in AnnouncementHome widget.
  ApiCallResponse? getAnnouncements;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  Stream<List<AnnouncementViewsRow>>? textSupabaseStream1;
  // Stores action output result for [Backend Call - Query Rows] action in CustomReadMoreText widget.
  List<AnnouncementViewsRow>? checkIfUserViewedAnnouncemnetLocal;
  // Stores action output result for [Backend Call - Insert Row] action in CustomReadMoreText widget.
  AnnouncementViewsRow? insertAnnouncementViewLocal;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<AnnouncementsRow>? deleteAnnouncement;
  // Stores action output result for [Backend Call - API (announcements)] action in Container widget.
  ApiCallResponse? getAnnouncements1b;
  // Model for empty_state_Dynamic component.
  late EmptyStateDynamicModel emptyStateDynamicModel1;
  // Model for LibraryRequestShimmering component.
  late LibraryRequestShimmeringModel libraryRequestShimmeringModel1;
  Stream<List<AnnouncementViewsRow>>? textSupabaseStream2;
  // Stores action output result for [Backend Call - Query Rows] action in CustomReadMoreText widget.
  List<AnnouncementViewsRow>? checkIfUserViewedAnnouncemnet1;
  // Stores action output result for [Backend Call - Insert Row] action in CustomReadMoreText widget.
  AnnouncementViewsRow? insertAnnouncementView;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Container widget.
  List<AnnouncementsRow>? deleteAnnouncementLocal;
  // Stores action output result for [Backend Call - API (announcements)] action in Container widget.
  ApiCallResponse? getAnnouncements1l;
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
    textFieldFocusNode?.dispose();
    textController?.dispose();

    emptyStateDynamicModel1.dispose();
    libraryRequestShimmeringModel1.dispose();
    emptyStateDynamicModel2.dispose();
    libraryRequestShimmeringModel2.dispose();
  }
}
