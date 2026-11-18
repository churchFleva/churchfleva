import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'user_with_just_username_model.dart';
export 'user_with_just_username_model.dart';

class UserWithJustUsernameWidget extends StatefulWidget {
  const UserWithJustUsernameWidget({
    super.key,
    required this.userId,
  });

  final String? userId;

  @override
  State<UserWithJustUsernameWidget> createState() =>
      _UserWithJustUsernameWidgetState();
}

class _UserWithJustUsernameWidgetState
    extends State<UserWithJustUsernameWidget> {
  late UserWithJustUsernameModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UserWithJustUsernameModel());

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

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (responsiveVisibility(
              context: context,
              tabletLandscape: false,
              desktop: false,
            ))
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 0, 4, 0),
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: FlutterFlowTheme.of(context).secondary,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        valueOrDefault<String>(
                          FFAppState()
                              .users
                              .where((e) => e.id == widget!.userId)
                              .toList()
                              .firstOrNull
                              ?.visitorId,
                          'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                        ),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: Text(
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
                                  font: GoogleFonts.inter(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontStyle,
                                  ),
                                  color: FlutterFlowTheme.of(context).offblack,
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
                            color: FlutterFlowTheme.of(context).secondary,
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
                            Icons.verified_sharp,
                            color: FlutterFlowTheme.of(context).secondary,
                            size: 13,
                          ),
                      ].divide(SizedBox(width: 2)),
                    ),
                  ].divide(SizedBox(width: 3)),
                ),
              ].divide(SizedBox(height: 5)),
            ),
          ].divide(SizedBox(width: 5)),
        ),
      ),
    );
  }
}
