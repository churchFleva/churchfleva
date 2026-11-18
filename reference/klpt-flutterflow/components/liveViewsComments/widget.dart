import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'live_views_comments_model.dart';
export 'live_views_comments_model.dart';

class LiveViewsCommentsWidget extends StatefulWidget {
  const LiveViewsCommentsWidget({
    super.key,
    this.userId,
    this.comment,
  });

  final String? userId;
  final String? comment;

  @override
  State<LiveViewsCommentsWidget> createState() =>
      _LiveViewsCommentsWidgetState();
}

class _LiveViewsCommentsWidgetState extends State<LiveViewsCommentsWidget> {
  late LiveViewsCommentsModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LiveViewsCommentsModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: Image.network(
            valueOrDefault<String>(
              FFAppState()
                  .users
                  .where((e) => e.id == widget!.userId)
                  .toList()
                  .firstOrNull
                  ?.visitorId,
              '  https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                FFAppState()
                                    .users
                                    .where((e) => e.id == widget!.userId)
                                    .toList()
                                    .firstOrNull!
                                    .previousChurchId
                                    .toString(),
                                style: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      font: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w500,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .paleOffBlack,
                                      fontSize: 14,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w500,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  if (FFAppState()
                                          .users
                                          .where((e) => e.id == widget!.userId)
                                          .toList()
                                          .firstOrNull
                                          ?.isSeniorPastor ==
                                      true)
                                    Icon(
                                      Icons.verified_user,
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      size: 13,
                                    ),
                                  if (FFAppState()
                                          .users
                                          .where((e) => e.id == widget!.userId)
                                          .toList()
                                          .firstOrNull
                                          ?.visitorBeliefStatus ==
                                      'true')
                                    Icon(
                                      Icons.verified,
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      size: 13,
                                    ),
                                ],
                              ),
                            ].divide(SizedBox(width: 5)),
                          ),
                        ].divide(SizedBox(width: 5)),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: Text(
                              widget!.comment!,
                              style: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                                    color:
                                        FlutterFlowTheme.of(context).whiteAll,
                                    letterSpacing: 0.0,
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontStyle,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ].divide(SizedBox(height: 5)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
