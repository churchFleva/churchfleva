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

import 'captioin_model.dart';
export 'captioin_model.dart';

class CaptioinWidget extends StatefulWidget {
  const CaptioinWidget({
    super.key,
    required this.mediaType,
    required this.file,
  });

  final String? mediaType;
  final List<FFUploadedFile>? file;

  @override
  State<CaptioinWidget> createState() => _CaptioinWidgetState();
}

class _CaptioinWidgetState extends State<CaptioinWidget>
    with TickerProviderStateMixin {
  late CaptioinModel _model;

  final animationsMap = <String, AnimationInfo>{};

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CaptioinModel());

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
    return Stack(
      children: [
        Column(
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
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: custom_widgets.EmojedTextField(
                              width: double.infinity,
                              height: 100,
                              hintText: FFLocalizations.of(context).getText(
                                '056yi0nh' /* Add a caption */,
                              ),
                              inputTextColor:
                                  FlutterFlowTheme.of(context).primaryText,
                              hintTextColor:
                                  FlutterFlowTheme.of(context).offblack,
                              buttonIconColor:
                                  FlutterFlowTheme.of(context).primary,
                              iconColor: FlutterFlowTheme.of(context).primary,
                              dialogBackgroundColor:
                                  FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                              showSendButton: false,
                              maxLines: 5,
                              borderColor: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              containerBackgroundColor:
                                  FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                              textFieldFillColor: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              focusedBorderColor:
                                  FlutterFlowTheme.of(context).primary,
                              padding: 12.0,
                              minLines: 1,
                              onChangedAction: (text) async {
                                _model.text = text;
                                safeSetState(() {});
                              },
                              onSendAction: (text) async {},
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Material(
                            color: Colors.transparent,
                            elevation: 3,
                            shape: const CircleBorder(),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: FlutterFlowIconButton(
                                borderRadius: 20,
                                buttonSize: 40,
                                fillColor: FlutterFlowTheme.of(context).primary,
                                icon: Icon(
                                  Icons.send,
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  size: 20,
                                ),
                                onPressed: () {
                                  print('IconButton pressed ...');
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ].divide(SizedBox(height: 12)),
                ),
              ),
            ).animateOnPageLoad(animationsMap['containerOnPageLoadAnimation']!),
          ],
        ),
      ],
    );
  }
}
