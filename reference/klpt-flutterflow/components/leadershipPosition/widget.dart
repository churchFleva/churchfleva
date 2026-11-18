import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'leadership_position_model.dart';
export 'leadership_position_model.dart';

class LeadershipPositionWidget extends StatefulWidget {
  const LeadershipPositionWidget({
    super.key,
    this.leadershipPositions,
    this.actionToCreateOnPageState,
    required this.isEditingPageState,
    required this.isDbAction,
    this.leadershipaiandex,
    this.actionToUpdateOnPageState,
    this.actionCreateLeadershipPositionDB,
    this.leadershipId,
    this.leadershipPositionNme,
    required this.executeCellCreationPageActions,
    this.dbUpdateAction,
    this.dbInsertAction,
    this.updatePositionNameDb,
    required this.buttonTextAction,
  });

  final LeadershipPositionsStruct? leadershipPositions;
  final Future Function(LeadershipPositionsStruct leadershipPosition)?
      actionToCreateOnPageState;
  final bool? isEditingPageState;
  final bool? isDbAction;
  final int? leadershipaiandex;
  final Future Function(int index, String positionName)?
      actionToUpdateOnPageState;
  final Future Function(LeadershipPositionsStruct leadershipPosition)?
      actionCreateLeadershipPositionDB;
  final int? leadershipId;
  final String? leadershipPositionNme;
  final bool? executeCellCreationPageActions;
  final bool? dbUpdateAction;
  final bool? dbInsertAction;
  final Future Function(String positionName, int leadershipPositionId)?
      updatePositionNameDb;
  final String? buttonTextAction;

  @override
  State<LeadershipPositionWidget> createState() =>
      _LeadershipPositionWidgetState();
}

class _LeadershipPositionWidgetState extends State<LeadershipPositionWidget> {
  late LeadershipPositionModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LeadershipPositionModel());

    _model.textController ??=
        TextEditingController(text: widget!.leadershipPositionNme);
    _model.textFieldFocusNode ??= FocusNode();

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
      borderRadius: BorderRadius.circular(0),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 2,
          sigmaY: 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 5,
                      color: Color(0x3B1D2429),
                      offset: Offset(
                        0.0,
                        -3,
                      ),
                    )
                  ],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              FFLocalizations.of(context).getText(
                                '15g9w262' /* Name leadership position */,
                              ),
                              style: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FontWeight.normal,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                                    color:
                                        FlutterFlowTheme.of(context).offblack,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.normal,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontStyle,
                                  ),
                            ),
                            FlutterFlowIconButton(
                              borderColor:
                                  FlutterFlowTheme.of(context).lineColor,
                              borderRadius: 20,
                              borderWidth: 1,
                              buttonSize: 40,
                              fillColor: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                              hoverColor:
                                  FlutterFlowTheme.of(context).secondary,
                              hoverIconColor:
                                  FlutterFlowTheme.of(context).secondaryText,
                              icon: Icon(
                                Icons.close,
                                color: FlutterFlowTheme.of(context).primaryText,
                                size: 24,
                              ),
                              onPressed: () async {
                                context.safePop();
                              },
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _model.textController,
                              focusNode: _model.textFieldFocusNode,
                              onChanged: (_) => EasyDebounce.debounce(
                                '_model.textController',
                                Duration(milliseconds: 2000),
                                () => safeSetState(() {}),
                              ),
                              autofocus: false,
                              obscureText: false,
                              decoration: InputDecoration(
                                labelText: FFLocalizations.of(context).getText(
                                  'k37ma7s9' /* Position name */,
                                ),
                                labelStyle: FlutterFlowTheme.of(context)
                                    .labelMedium
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .lebelText,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontStyle,
                                    ),
                                hintText: FFLocalizations.of(context).getText(
                                  '39wxmgq3' /* Eg. Chairman */,
                                ),
                                hintStyle: FlutterFlowTheme.of(context)
                                    .labelMedium
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .lebelText,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontStyle,
                                    ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color:
                                        FlutterFlowTheme.of(context).lebelText,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FlutterFlowTheme.of(context).primary,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FlutterFlowTheme.of(context).error,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FlutterFlowTheme.of(context).error,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                suffixIcon: _model
                                        .textController!.text.isNotEmpty
                                    ? InkWell(
                                        onTap: () async {
                                          _model.textController?.clear();
                                          safeSetState(() {});
                                        },
                                        child: Icon(
                                          Icons.clear,
                                          color: FlutterFlowTheme.of(context)
                                              .lebelText,
                                          size: 18,
                                        ),
                                      )
                                    : null,
                              ),
                              style: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FontWeight.normal,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                                    color:
                                        FlutterFlowTheme.of(context).offblack,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.normal,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontStyle,
                                  ),
                              validator: _model.textControllerValidator
                                  .asValidator(context),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(0, 12, 0, 12),
                        child: FFButtonWidget(
                          onPressed: () async {
                            if (widget!.dbInsertAction == true) {
                              await widget.actionCreateLeadershipPositionDB
                                  ?.call(
                                LeadershipPositionsStruct(
                                  positionName: _model.textController.text,
                                  leadershipLevelId: widget!
                                      .leadershipPositions?.leadershipLevelId,
                                  isLocalChurch: widget!
                                      .leadershipPositions?.isLocalChurch,
                                  churchId:
                                      widget!.leadershipPositions?.churchId,
                                  stateId: widget!.leadershipPositions?.stateId,
                                  isStateExecutive: widget!
                                      .leadershipPositions?.isStateExecutive,
                                  isState: widget!.leadershipPositions?.isState,
                                  isNational:
                                      widget!.leadershipPositions?.isNational,
                                  isFamily:
                                      widget!.leadershipPositions?.isFamily,
                                  isCell: widget!.leadershipPositions?.isCell,
                                  isDpt: widget!.leadershipPositions?.isDpt,
                                  isGrp: widget!.leadershipPositions?.isGrp,
                                  cellId: widget!.leadershipPositions?.cellId,
                                  familyId:
                                      widget!.leadershipPositions?.familyId,
                                  dptId: widget!.leadershipPositions?.dptId,
                                  grpId: widget!.leadershipPositions?.grpId,
                                  isNationalExecutive: widget!
                                      .leadershipPositions?.isNationalExecutive,
                                ),
                              );
                              _model.leadershipPositionInserted =
                                  await LeadershipPositionsCall.call();

                              FFAppState().leadershipPositions = ((_model
                                                  .leadershipPositionInserted
                                                  ?.jsonBody ??
                                              '')
                                          .toList()
                                          .map<LeadershipPositionsStruct?>(
                                              LeadershipPositionsStruct
                                                  .maybeFromMap)
                                          .toList()
                                      as Iterable<LeadershipPositionsStruct?>)
                                  .withoutNulls
                                  .toList()
                                  .cast<LeadershipPositionsStruct>();
                              safeSetState(() {});
                            } else if (widget!.dbUpdateAction == true) {
                              await widget.updatePositionNameDb?.call(
                                _model.textController.text,
                                widget!.leadershipId!,
                              );
                              _model.leadershipPositionUpdated =
                                  await LeadershipPositionsCall.call();

                              FFAppState().leadershipPositions = ((_model
                                                  .leadershipPositionUpdated
                                                  ?.jsonBody ??
                                              '')
                                          .toList()
                                          .map<LeadershipPositionsStruct?>(
                                              LeadershipPositionsStruct
                                                  .maybeFromMap)
                                          .toList()
                                      as Iterable<LeadershipPositionsStruct?>)
                                  .withoutNulls
                                  .toList()
                                  .cast<LeadershipPositionsStruct>();
                              safeSetState(() {});
                            } else if (widget!.isEditingPageState == true) {
                              await widget.actionToUpdateOnPageState?.call(
                                widget!.leadershipaiandex!,
                                _model.textController.text,
                              );
                            } else {
                              await widget.actionToCreateOnPageState?.call(
                                LeadershipPositionsStruct(
                                  positionName: _model.textController.text,
                                  leadershipLevelId: widget!
                                      .leadershipPositions?.leadershipLevelId,
                                  isLocalChurch: widget!
                                      .leadershipPositions?.isLocalChurch,
                                  churchId:
                                      widget!.leadershipPositions?.churchId,
                                  stateId: widget!.leadershipPositions?.stateId,
                                  isStateExecutive: widget!
                                      .leadershipPositions?.isStateExecutive,
                                  isState: widget!.leadershipPositions?.isState,
                                  isNational:
                                      widget!.leadershipPositions?.isNational,
                                  isFamily:
                                      widget!.leadershipPositions?.isFamily,
                                  isCell: widget!.leadershipPositions?.isCell,
                                  isDpt: widget!.leadershipPositions?.isDpt,
                                  isGrp: widget!.leadershipPositions?.isGrp,
                                  dptId: widget!.leadershipPositions?.dptId,
                                  isNationalExecutive: widget!
                                      .leadershipPositions?.isNationalExecutive,
                                ),
                              );
                              _model.leadershipPositionInserted2 =
                                  await LeadershipPositionsCall.call();

                              FFAppState().leadershipPositions = ((_model
                                                  .leadershipPositionInserted2
                                                  ?.jsonBody ??
                                              '')
                                          .toList()
                                          .map<LeadershipPositionsStruct?>(
                                              LeadershipPositionsStruct
                                                  .maybeFromMap)
                                          .toList()
                                      as Iterable<LeadershipPositionsStruct?>)
                                  .withoutNulls
                                  .toList()
                                  .cast<LeadershipPositionsStruct>();
                              safeSetState(() {});
                            }

                            context.safePop();

                            safeSetState(() {});
                          },
                          text: widget!.buttonTextAction!,
                          options: FFButtonOptions(
                            width: double.infinity,
                            height: 52,
                            padding:
                                EdgeInsetsDirectional.fromSTEB(24, 0, 24, 0),
                            iconPadding:
                                EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                            color: FlutterFlowTheme.of(context).primary,
                            textStyle: FlutterFlowTheme.of(context)
                                .titleSmall
                                .override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .fontStyle,
                                  ),
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontStyle,
                                ),
                            elevation: 3,
                            borderSide: BorderSide(
                              color: FlutterFlowTheme.of(context).primary,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ].divide(SizedBox(height: 12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
