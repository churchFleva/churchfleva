import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'text_input_field_model.dart';
export 'text_input_field_model.dart';

class TextInputFieldWidget extends StatefulWidget {
  const TextInputFieldWidget({
    super.key,
    this.newsID,
    this.sendNewsComment,
    this.sendNewsCommentReplies,
    required this.isAddingNewsComment,
    required this.isAddingNewsCommentReply,
    this.commentId,
    required this.isAddingLivestreamComment,
    this.sendLiveStreamComments,
    this.streamId,
  });

  final int? newsID;
  final Future Function(int newsId, String comment)? sendNewsComment;
  final Future Function(int newsID, int commentID, String reply)?
      sendNewsCommentReplies;
  final bool? isAddingNewsComment;
  final bool? isAddingNewsCommentReply;
  final int? commentId;
  final bool? isAddingLivestreamComment;
  final Future Function(int streamId, String comment)? sendLiveStreamComments;
  final int? streamId;

  @override
  State<TextInputFieldWidget> createState() => _TextInputFieldWidgetState();
}

class _TextInputFieldWidgetState extends State<TextInputFieldWidget>
    with TickerProviderStateMixin {
  late TextInputFieldModel _model;

  final animationsMap = <String, AnimationInfo>{};

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => TextInputFieldModel());

    animationsMap.addAll({
      'containerOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          VisibilityEffect(duration: 200.ms),
          FadeEffect(
            curve: Curves.easeInOut,
            delay: 200.0.ms,
            duration: 600.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
        ],
      ),
    });
    setupAnimations(
      animationsMap.values.where((anim) =>
          anim.trigger == AnimationTrigger.onActionTrigger ||
          !anim.applyInitialState),
      this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional(0, 1),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 5,
            sigmaY: 4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SafeArea(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(0, 60, 0, 0),
                        child: Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            maxWidth: 770,
                          ),
                          decoration: BoxDecoration(),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                FlutterFlowIconButton(
                                  borderColor: Colors.transparent,
                                  borderRadius: 30,
                                  borderWidth: 1,
                                  buttonSize: 44,
                                  fillColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color:
                                        FlutterFlowTheme.of(context).offblack,
                                    size: 24,
                                  ),
                                  onPressed: () async {
                                    Navigator.pop(context);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional(0, 0),
                                child: custom_widgets.EmojedTextField(
                                  width: double.infinity,
                                  height: 100,
                                  hintText: FFLocalizations.of(context).getText(
                                    '4m0x7jdn' /* Write comment here */,
                                  ),
                                  inputTextColor:
                                      FlutterFlowTheme.of(context).primaryText,
                                  hintTextColor:
                                      FlutterFlowTheme.of(context).offblack,
                                  buttonIconColor:
                                      FlutterFlowTheme.of(context).primary,
                                  iconColor:
                                      FlutterFlowTheme.of(context).primary,
                                  dialogBackgroundColor:
                                      FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                  showSendButton: true,
                                  maxLines: 5,
                                  borderColor: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  containerBackgroundColor:
                                      FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                  textFieldFillColor:
                                      FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                  focusedBorderColor:
                                      FlutterFlowTheme.of(context).primary,
                                  padding: 12.0,
                                  minLines: 1,
                                  onChangedAction: (text) async {
                                    _model.text = text;
                                    safeSetState(() {});
                                  },
                                  onSendAction: (text) async {
                                    if (_model.text != null &&
                                        _model.text != '') {
                                      if (widget!.isAddingNewsComment == true) {
                                        await widget.sendNewsComment?.call(
                                          widget!.newsID!,
                                          _model.text!,
                                        );
                                      } else if (widget!
                                              .isAddingNewsCommentReply ==
                                          true) {
                                        await widget.sendNewsCommentReplies
                                            ?.call(
                                          widget!.newsID!,
                                          widget!.commentId!,
                                          _model.text!,
                                        );
                                      } else if (widget!
                                              .isAddingLivestreamComment ==
                                          true) {
                                        await widget.sendLiveStreamComments
                                            ?.call(
                                          widget!.streamId!,
                                          _model.text!,
                                        );
                                      }
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Comment is empty',
                                            style: TextStyle(
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .error,
                                            ),
                                          ),
                                          duration:
                                              Duration(milliseconds: 4000),
                                          backgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ).animateOnPageLoad(
                  animationsMap['containerOnPageLoadAnimation']!),
            ],
          ),
        ),
      ),
    );
  }
}
