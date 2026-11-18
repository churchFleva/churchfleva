import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'video_edit_widget.dart' show VideoEditWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class VideoEditModel extends FlutterFlowModel<VideoEditWidget> {
  ///  State fields for stateful widgets in this component.

  bool isDataUploading_uploadEditedViDEO = false;
  FFUploadedFile uploadedLocalFile_uploadEditedViDEO =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadEditedViDEO = '';

  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetUrl] action in videoEditor widget.
  String? uploadThumbnail;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
