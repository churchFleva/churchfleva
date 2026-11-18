import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/share_story_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'home_chat_widget.dart' show HomeChatWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class HomeChatModel extends FlutterFlowModel<HomeChatWidget> {
  ///  Local state fields for this page.

  bool isSeerchOn = true;

  bool? implemented = true;

  String? searchQuery;

  ChatFilter? activeFilter = ChatFilter.all;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (userStoriesModel)] action in homeChat widget.
  ApiCallResponse? getStoriesModal;
  // Stores action output result for [Backend Call - API (userStoryItem)] action in homeChat widget.
  ApiCallResponse? getUserStoriesItems;
  // Stores action output result for [Backend Call - API (chatRooms)] action in homeChat widget.
  ApiCallResponse? getChatsRooms;
  bool isDataUploading_uploadDataTez = false;
  FFUploadedFile uploadedLocalFile_uploadDataTez =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataTez = '';

  // State field(s) for seach widget.
  FocusNode? seachFocusNode;
  TextEditingController? seachTextController;
  String? Function(BuildContext, String?)? seachTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    seachFocusNode?.dispose();
    seachTextController?.dispose();
  }
}
