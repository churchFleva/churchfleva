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
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'video_edit_model.dart';
export 'video_edit_model.dart';

class VideoEditWidget extends StatefulWidget {
  const VideoEditWidget({
    super.key,
    this.maxMinutes,
    this.maxMb,
    required this.socialOrmain,
  });

  final int? maxMinutes;
  final int? maxMb;
  final String? socialOrmain;

  @override
  State<VideoEditWidget> createState() => _VideoEditWidgetState();
}

class _VideoEditWidgetState extends State<VideoEditWidget> {
  late VideoEditModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => VideoEditModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 2,
                sigmaY: 2,
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SafeArea(
                  child: Container(
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: custom_widgets.VideoEditor(
                            width: double.infinity,
                            height: double.infinity,
                            primaryColor: FlutterFlowTheme.of(context).primary,
                            secondaryColor:
                                FlutterFlowTheme.of(context).whiteAll,
                            maxVideoSeconds: 30,
                            maxVideoSizeMB: 49,
                            maxVideos: 1,
                            videoSendIcon: Icon(
                              Icons.send,
                              color: FlutterFlowTheme.of(context).whiteAll,
                              size: 28,
                            ),
                            showCaptionField: true,
                            onSend: (videoFiles, thumbnails, blurhashes,
                                caption) async {
                              {
                                safeSetState(() => _model
                                    .isDataUploading_uploadEditedViDEO = true);
                                var selectedUploadedFiles = <FFUploadedFile>[];
                                var selectedFiles = <SelectedFile>[];
                                var downloadUrls = <String>[];
                                try {
                                  showUploadMessage(
                                    context,
                                    'Uploading file...',
                                    showLoading: true,
                                  );
                                  selectedUploadedFiles =
                                      videoFiles.firstOrNull!.bytes!.isNotEmpty
                                          ? [videoFiles.firstOrNull!]
                                          : <FFUploadedFile>[];
                                  selectedFiles =
                                      selectedFilesFromUploadedFiles(
                                    selectedUploadedFiles,
                                    storageFolderPath: 'pdfs',
                                  );
                                  downloadUrls =
                                      await uploadSupabaseStorageFiles(
                                    bucketName: 'sermon',
                                    selectedFiles: selectedFiles,
                                  );
                                } finally {
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();
                                  _model.isDataUploading_uploadEditedViDEO =
                                      false;
                                }
                                if (selectedUploadedFiles.length ==
                                        selectedFiles.length &&
                                    downloadUrls.length ==
                                        selectedFiles.length) {
                                  safeSetState(() {
                                    _model.uploadedLocalFile_uploadEditedViDEO =
                                        selectedUploadedFiles.first;
                                    _model.uploadedFileUrl_uploadEditedViDEO =
                                        downloadUrls.first;
                                  });
                                  showUploadMessage(
                                    context,
                                    'Success!',
                                  );
                                } else {
                                  safeSetState(() {});
                                  showUploadMessage(
                                    context,
                                    'Failed to upload file',
                                  );
                                  return;
                                }
                              }

                              _model.uploadThumbnail =
                                  await actions.uploadFileToSupabaseAndGetUrl(
                                'sermon',
                                'pdfs',
                                thumbnails?.firstOrNull,
                                FFAppConstants.supabaseUrl,
                                FFAppConstants.supabasePublicKey,
                              );

                              context.pushNamed(
                                BunnyWidget.routeName,
                                queryParameters: {
                                  'caption': serializeParam(
                                    caption,
                                    ParamType.String,
                                  ),
                                  'url': serializeParam(
                                    _model.uploadedFileUrl_uploadEditedViDEO,
                                    ParamType.String,
                                  ),
                                  'thumbnail': serializeParam(
                                    functions.imageUrlToImagePath(
                                        _model.uploadThumbnail),
                                    ParamType.String,
                                  ),
                                  'blurhash': serializeParam(
                                    blurhashes?.firstOrNull,
                                    ParamType.String,
                                  ),
                                }.withoutNulls,
                              );

                              safeSetState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
