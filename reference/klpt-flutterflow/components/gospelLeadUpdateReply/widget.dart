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

import 'gospel_lead_update_reply_model.dart';
export 'gospel_lead_update_reply_model.dart';

class GospelLeadUpdateReplyWidget extends StatefulWidget {
  const GospelLeadUpdateReplyWidget({
    super.key,
    required this.updateId,
  });

  final int? updateId;

  @override
  State<GospelLeadUpdateReplyWidget> createState() =>
      _GospelLeadUpdateReplyWidgetState();
}

class _GospelLeadUpdateReplyWidgetState
    extends State<GospelLeadUpdateReplyWidget> with TickerProviderStateMixin {
  late GospelLeadUpdateReplyModel _model;

  final animationsMap = <String, AnimationInfo>{};

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => GospelLeadUpdateReplyModel());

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
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 5,
          sigmaY: 4,
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Color(0x7F111827),
          ),
          child: SingleChildScrollView(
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
                              color: FlutterFlowTheme.of(context).secondaryText,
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
                        child: custom_widgets.EmojedTextField(
                          width: double.infinity,
                          height: 100,
                          hintText: FFLocalizations.of(context).getText(
                            'zp58651h' /* Write comment here */,
                          ),
                          inputTextColor:
                              FlutterFlowTheme.of(context).primaryText,
                          hintTextColor: FlutterFlowTheme.of(context).offblack,
                          buttonIconColor: FlutterFlowTheme.of(context).primary,
                          iconColor: FlutterFlowTheme.of(context).primary,
                          showSendButton: true,
                          maxLines: 5,
                          borderColor:
                              FlutterFlowTheme.of(context).primaryBackground,
                          containerBackgroundColor:
                              FlutterFlowTheme.of(context).primaryBackground,
                          textFieldFillColor:
                              FlutterFlowTheme.of(context).secondaryBackground,
                          focusedBorderColor:
                              FlutterFlowTheme.of(context).primary,
                          padding: 12.0,
                          onChangedAction: (text) async {
                            _model.text = text;
                            safeSetState(() {});
                          },
                          onSendAction: (text) async {
                            if (_model.text != null && _model.text != '') {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Comment added',
                                    style: TextStyle(
                                      color:
                                          FlutterFlowTheme.of(context).success,
                                    ),
                                  ),
                                  duration: Duration(milliseconds: 4000),
                                  backgroundColor: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Reply is empty',
                                    style: TextStyle(
                                      color: FlutterFlowTheme.of(context).error,
                                    ),
                                  ),
                                  duration: Duration(milliseconds: 4000),
                                  backgroundColor: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animateOnPageLoad(animationsMap['containerOnPageLoadAnimation']!),
      ),
    );
  }
}
