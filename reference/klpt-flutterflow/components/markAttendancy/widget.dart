import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/atendancyresponce_widget.dart';
import '/components/filled_permission_note_widget.dart';
import '/components/marked_attendancy_responce_widget.dart';
import '/components/permission_note_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'mark_attendancy_model.dart';
export 'mark_attendancy_model.dart';

class MarkAttendancyWidget extends StatefulWidget {
  const MarkAttendancyWidget({
    super.key,
    required this.instanceID,
    required this.churchID,
    required this.instanceName,
    required this.createdDate,
    required this.participant,
  });

  final int? instanceID;
  final int? churchID;
  final String? instanceName;
  final DateTime? createdDate;
  final List<String>? participant;

  @override
  State<MarkAttendancyWidget> createState() => _MarkAttendancyWidgetState();
}

class _MarkAttendancyWidgetState extends State<MarkAttendancyWidget>
    with TickerProviderStateMixin {
  late MarkAttendancyModel _model;

  final animationsMap = <String, AnimationInfo>{};

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MarkAttendancyModel());

    // On component load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (widget!.participant?.firstOrNull == 'All') {
        _model.allParticipants = true;
        safeSetState(() {});
        _model.participants = widget!.participant!.toList().cast<String>();
        safeSetState(() {});
      } else {
        _model.participants = widget!.participant!.toList().cast<String>();
        safeSetState(() {});
        _model.membersDptCellGrps = FFAppState()
            .userDptGrpCellFam
            .where((e) =>
                (e.churchId == FFAppState().authUser.currentChurchId) &&
                (functions.checkIfItemExistBetweenTwoLists(
                        e.allNames.toList(), _model.participants.toList()) ==
                    true))
            .toList()
            .toList()
            .cast<UserDptGrpCellFamStruct>();
        safeSetState(() {});
        _model.requiredMembers = _model.membersDptCellGrps
            .map((e) => e.userId)
            .toList()
            .toList()
            .cast<String>();
        safeSetState(() {});
      }

      _model.filledAttendancy = FFAppState()
          .scheduleInstanceAttendancy
          .where((e) => e.scheduleInstanceId == widget!.instanceID)
          .toList()
          .toList()
          .cast<ScheduleAttendancyStruct>();
      safeSetState(() {});
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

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
    context.watch<FFAppState>();

    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: 3,
        sigmaY: 2,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(),
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Color(0x51F1F4F8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: 2,
                        sigmaY: 2,
                      ),
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0x57F1F4F8),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(8),
                                topRight: Radius.circular(8),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 16, 16, 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Text(
                                                  FFLocalizations.of(context)
                                                      .getText(
                                                    '0ayss3du' /* Mark attendancy */,
                                                  ),
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        font: GoogleFonts.inter(
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontStyle,
                                                        ),
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .primaryBackground,
                                                        fontSize: 18,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontStyle,
                                                      ),
                                                ),
                                                Text(
                                                  FFLocalizations.of(context)
                                                      .getText(
                                                    'lu8h4qsb' /* For members with no smartphone */,
                                                  ),
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        font: GoogleFonts.inter(
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontStyle,
                                                        ),
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .paleOffBlack,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontStyle,
                                                      ),
                                                ),
                                                RichText(
                                                  textScaler:
                                                      MediaQuery.of(context)
                                                          .textScaler,
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          'j0bf5wfg' /* Maombi */,
                                                        ),
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontWeight,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontStyle,
                                                                  ),
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryBackground,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontStyle,
                                                                ),
                                                      ),
                                                      TextSpan(
                                                        text:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          'oecqc018' /*  :  */,
                                                        ),
                                                        style: TextStyle(),
                                                      ),
                                                      TextSpan(
                                                        text:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          'q89mk405' /* Date */,
                                                        ),
                                                        style: TextStyle(),
                                                      )
                                                    ],
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMedium
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .fontStyle,
                                                          ),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontStyle,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      FlutterFlowIconButton(
                                        borderColor:
                                            FlutterFlowTheme.of(context)
                                                .primaryBackground,
                                        borderRadius: 20,
                                        buttonSize: 40,
                                        hoverColor: FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                        hoverIconColor:
                                            FlutterFlowTheme.of(context)
                                                .offblack,
                                        icon: Icon(
                                          Icons.close,
                                          color: FlutterFlowTheme.of(context)
                                              .offblack,
                                          size: 24,
                                        ),
                                        onPressed: () async {
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(),
                                          child: SingleChildScrollView(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  0, 8, 0, 0),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          0,
                                                                          8,
                                                                          0),
                                                              child: Container(
                                                                width: MediaQuery.sizeOf(
                                                                            context)
                                                                        .width *
                                                                    0.95,
                                                                height: 55,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .secondaryBackground,
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      blurRadius:
                                                                          4,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .primary,
                                                                      offset:
                                                                          Offset(
                                                                        0,
                                                                        2,
                                                                      ),
                                                                    )
                                                                  ],
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                  border: Border
                                                                      .all(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .lineColor,
                                                                    width: 2,
                                                                  ),
                                                                ),
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              8,
                                                                              0,
                                                                              8,
                                                                              0),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                TextFormField(
                                                                              controller: _model.textController,
                                                                              focusNode: _model.textFieldFocusNode,
                                                                              onChanged: (_) => EasyDebounce.debounce(
                                                                                '_model.textController',
                                                                                Duration(milliseconds: 1000),
                                                                                () => safeSetState(() {}),
                                                                              ),
                                                                              obscureText: false,
                                                                              decoration: InputDecoration(
                                                                                labelText: FFLocalizations.of(context).getText(
                                                                                  'poqr8k1z' /* Search member here... */,
                                                                                ),
                                                                                labelStyle: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                      font: GoogleFonts.lexendDeca(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).bodySmall.fontStyle,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      fontSize: 14,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).bodySmall.fontStyle,
                                                                                    ),
                                                                                enabledBorder: UnderlineInputBorder(
                                                                                  borderSide: BorderSide(
                                                                                    color: Color(0x00000000),
                                                                                    width: 1.0,
                                                                                  ),
                                                                                  borderRadius: const BorderRadius.only(
                                                                                    topLeft: Radius.circular(4.0),
                                                                                    topRight: Radius.circular(4.0),
                                                                                  ),
                                                                                ),
                                                                                focusedBorder: UnderlineInputBorder(
                                                                                  borderSide: BorderSide(
                                                                                    color: Color(0x00000000),
                                                                                    width: 1.0,
                                                                                  ),
                                                                                  borderRadius: const BorderRadius.only(
                                                                                    topLeft: Radius.circular(4.0),
                                                                                    topRight: Radius.circular(4.0),
                                                                                  ),
                                                                                ),
                                                                                errorBorder: UnderlineInputBorder(
                                                                                  borderSide: BorderSide(
                                                                                    color: Color(0x00000000),
                                                                                    width: 1.0,
                                                                                  ),
                                                                                  borderRadius: const BorderRadius.only(
                                                                                    topLeft: Radius.circular(4.0),
                                                                                    topRight: Radius.circular(4.0),
                                                                                  ),
                                                                                ),
                                                                                focusedErrorBorder: UnderlineInputBorder(
                                                                                  borderSide: BorderSide(
                                                                                    color: Color(0x00000000),
                                                                                    width: 1.0,
                                                                                  ),
                                                                                  borderRadius: const BorderRadius.only(
                                                                                    topLeft: Radius.circular(4.0),
                                                                                    topRight: Radius.circular(4.0),
                                                                                  ),
                                                                                ),
                                                                                prefixIcon: Icon(
                                                                                  Icons.search_sharp,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                ),
                                                                              ),
                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                    font: GoogleFonts.lexendDeca(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                    fontSize: 18,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                              maxLines: null,
                                                                              validator: _model.textControllerValidator.asValidator(context),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    0, 10, 0, 0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(),
                                                ),
                                                Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(8, 8, 8, 8),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      Text(
                                                        FFLocalizations.of(
                                                                context)
                                                            .getText(
                                                          'ov5tqap3' /* Participants: */,
                                                        ),
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontWeight,
                                                                    fontStyle:
                                                                        FontStyle
                                                                            .italic,
                                                                  ),
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .lebelText,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontWeight,
                                                                  fontStyle:
                                                                      FontStyle
                                                                          .italic,
                                                                ),
                                                      ),
                                                      Expanded(
                                                        child: Builder(
                                                          builder: (context) {
                                                            final participantss =
                                                                _model
                                                                    .participants
                                                                    .toList();

                                                            return SingleChildScrollView(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: List.generate(
                                                                    participantss
                                                                        .length,
                                                                    (participantssIndex) {
                                                                  final participantssItem =
                                                                      participantss[
                                                                          participantssIndex];
                                                                  return Container(
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              8),
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .paleOffBlack,
                                                                      ),
                                                                    ),
                                                                    child:
                                                                        Padding(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              4),
                                                                      child:
                                                                          Text(
                                                                        participantssItem,
                                                                        style: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .override(
                                                                              font: GoogleFonts.inter(
                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                              ),
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              letterSpacing: 0.0,
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  );
                                                                }).divide(
                                                                    SizedBox(
                                                                        width:
                                                                            8)),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ].divide(
                                                        SizedBox(width: 8)),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Container(
                                                    width: 100,
                                                    height: 100,
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .primaryBackground,
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8, 0, 8, 0),
                                                      child: Builder(
                                                        builder: (context) {
                                                          final churchMembers = FFAppState()
                                                              .users
                                                              .where((e) =>
                                                                  (e.currentChurchId ==
                                                                      FFAppState()
                                                                          .authUser
                                                                          .currentChurchId) &&
                                                                  (e.hasApp ==
                                                                      false) &&
                                                                  ((_model.requiredMembers.contains(e
                                                                              .id) ==
                                                                          true) ||
                                                                      (_model.allParticipants ==
                                                                          true)))
                                                              .toList();
                                                          if (churchMembers
                                                              .isEmpty) {
                                                            return EmptyStateDynamicWidget(
                                                              icon: Icon(
                                                                Icons
                                                                    .groups_2_sharp,
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                                size: 45,
                                                              ),
                                                              title:
                                                                  'No participant with no smartphone',
                                                              body:
                                                                  'It seems that,there is no intended participant for this schedule with no smartphone',
                                                            );
                                                          }

                                                          return ListView
                                                              .separated(
                                                            padding: EdgeInsets
                                                                .fromLTRB(
                                                              0,
                                                              10,
                                                              0,
                                                              100,
                                                            ),
                                                            shrinkWrap: true,
                                                            scrollDirection:
                                                                Axis.vertical,
                                                            itemCount:
                                                                churchMembers
                                                                    .length,
                                                            separatorBuilder:
                                                                (_, __) =>
                                                                    SizedBox(
                                                                        height:
                                                                            10),
                                                            itemBuilder: (context,
                                                                churchMembersIndex) {
                                                              final churchMembersItem =
                                                                  churchMembers[
                                                                      churchMembersIndex];
                                                              return Builder(
                                                                builder:
                                                                    (context) {
                                                                  if (functions.checkIfItemExists(
                                                                          churchMembersItem
                                                                              .id,
                                                                          _model
                                                                              .filledAttendancy
                                                                              .map((e) => e.userId)
                                                                              .toList()) ==
                                                                      false) {
                                                                    return Visibility(
                                                                      visible: functions.searchItems(
                                                                          churchMembersItem
                                                                              .previousChurchId
                                                                              .toString(),
                                                                          _model
                                                                              .textController
                                                                              .text),
                                                                      child:
                                                                          Container(
                                                                        width: double
                                                                            .infinity,
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).secondaryBackground,
                                                                          borderRadius:
                                                                              BorderRadius.only(
                                                                            topLeft:
                                                                                Radius.circular(8),
                                                                            topRight:
                                                                                Radius.circular(8),
                                                                            bottomLeft:
                                                                                Radius.circular(8),
                                                                            bottomRight:
                                                                                Radius.circular(8),
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: Column(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 8, 0),
                                                                                          child: InkWell(
                                                                                            splashColor: Colors.transparent,
                                                                                            focusColor: Colors.transparent,
                                                                                            hoverColor: Colors.transparent,
                                                                                            highlightColor: Colors.transparent,
                                                                                            onTap: () async {
                                                                                              context.pushNamed(
                                                                                                ProfileMain2Widget.routeName,
                                                                                                queryParameters: {
                                                                                                  'uid': serializeParam(
                                                                                                    churchMembersItem.id,
                                                                                                    ParamType.String,
                                                                                                  ),
                                                                                                }.withoutNulls,
                                                                                              );
                                                                                            },
                                                                                            child: Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: [
                                                                                                if (responsiveVisibility(
                                                                                                  context: context,
                                                                                                  tabletLandscape: false,
                                                                                                  desktop: false,
                                                                                                ))
                                                                                                  Container(
                                                                                                    width: 55,
                                                                                                    height: 55,
                                                                                                    decoration: BoxDecoration(
                                                                                                      color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                      borderRadius: BorderRadius.circular(10),
                                                                                                      border: Border.all(
                                                                                                        color: FlutterFlowTheme.of(context).secondary,
                                                                                                      ),
                                                                                                    ),
                                                                                                    child: Padding(
                                                                                                      padding: EdgeInsets.all(3),
                                                                                                      child: ClipRRect(
                                                                                                        borderRadius: BorderRadius.circular(8),
                                                                                                        child: Image.network(
                                                                                                          valueOrDefault<String>(
                                                                                                            churchMembersItem.visitorId,
                                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                                          ),
                                                                                                          width: 40,
                                                                                                          height: 40,
                                                                                                          fit: BoxFit.cover,
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                Expanded(
                                                                                                  child: Column(
                                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                    children: [
                                                                                                      Row(
                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                        children: [
                                                                                                          Row(
                                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                                            children: [
                                                                                                              Text(
                                                                                                                valueOrDefault<String>(
                                                                                                                  churchMembersItem.previousChurchId.toString(),
                                                                                                                  '....',
                                                                                                                ),
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            ],
                                                                                                          ),
                                                                                                          Row(
                                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                                            children: [
                                                                                                              if (churchMembersItem.isSeniorPastor == true)
                                                                                                                Icon(
                                                                                                                  Icons.verified_user,
                                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                                  size: 16,
                                                                                                                ),
                                                                                                              if (churchMembersItem.visitorBeliefStatus == 'true')
                                                                                                                Icon(
                                                                                                                  Icons.verified_sharp,
                                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                                  size: 16,
                                                                                                                ),
                                                                                                            ].divide(SizedBox(width: 2)),
                                                                                                          ),
                                                                                                        ].divide(SizedBox(width: 4)),
                                                                                                      ),
                                                                                                      Row(
                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                        children: [
                                                                                                          Expanded(
                                                                                                            child: Container(
                                                                                                              width: double.infinity,
                                                                                                              height: 17,
                                                                                                              decoration: BoxDecoration(),
                                                                                                              child: Row(
                                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                                children: [
                                                                                                                  Expanded(
                                                                                                                    child: ListView(
                                                                                                                      padding: EdgeInsets.zero,
                                                                                                                      scrollDirection: Axis.horizontal,
                                                                                                                      children: [
                                                                                                                        Align(
                                                                                                                          alignment: AlignmentDirectional(0, 0),
                                                                                                                          child: Container(
                                                                                                                            decoration: BoxDecoration(
                                                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                                                              border: Border.all(
                                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                              ),
                                                                                                                            ),
                                                                                                                            child: Align(
                                                                                                                              alignment: AlignmentDirectional(0, 0),
                                                                                                                              child: Padding(
                                                                                                                                padding: EdgeInsetsDirectional.fromSTEB(4, 0, 4, 0),
                                                                                                                                child: Text(
                                                                                                                                  FFLocalizations.of(context).getText(
                                                                                                                                    '6sa4lw71' /* hh */,
                                                                                                                                  ),
                                                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                                        font: GoogleFonts.inter(
                                                                                                                                          fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                        ),
                                                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                                        fontSize: 13,
                                                                                                                                        letterSpacing: 0.0,
                                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                      ),
                                                                                                                                ),
                                                                                                                              ),
                                                                                                                            ),
                                                                                                                          ),
                                                                                                                        ),
                                                                                                                        Container(
                                                                                                                          decoration: BoxDecoration(
                                                                                                                            borderRadius: BorderRadius.circular(4),
                                                                                                                            border: Border.all(
                                                                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                                            ),
                                                                                                                          ),
                                                                                                                          child: Padding(
                                                                                                                            padding: EdgeInsets.all(4),
                                                                                                                            child: Text(
                                                                                                                              FFLocalizations.of(context).getText(
                                                                                                                                'yon6l4dw' /* Klpt Bishop */,
                                                                                                                              ),
                                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                                    font: GoogleFonts.inter(
                                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                      fontStyle: FontStyle.italic,
                                                                                                                                    ),
                                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                                    letterSpacing: 0.0,
                                                                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                    fontStyle: FontStyle.italic,
                                                                                                                                  ),
                                                                                                                            ),
                                                                                                                          ),
                                                                                                                        ),
                                                                                                                        Container(
                                                                                                                          decoration: BoxDecoration(
                                                                                                                            borderRadius: BorderRadius.circular(4),
                                                                                                                            border: Border.all(
                                                                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                                            ),
                                                                                                                          ),
                                                                                                                          child: Padding(
                                                                                                                            padding: EdgeInsets.all(4),
                                                                                                                            child: Text(
                                                                                                                              FFLocalizations.of(context).getText(
                                                                                                                                'qgtoizjf' /* Chairman-Praise and worship */,
                                                                                                                              ),
                                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                                    font: GoogleFonts.inter(
                                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                    ),
                                                                                                                                    color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                                                    letterSpacing: 0.0,
                                                                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                  ),
                                                                                                                            ),
                                                                                                                          ),
                                                                                                                        ),
                                                                                                                      ].divide(SizedBox(width: 5)),
                                                                                                                    ),
                                                                                                                  ),
                                                                                                                ],
                                                                                                              ),
                                                                                                            ),
                                                                                                          ),
                                                                                                        ],
                                                                                                      ),
                                                                                                      Row(
                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                                        children: [
                                                                                                          Text(
                                                                                                            valueOrDefault<String>(
                                                                                                              churchMembersItem.email,
                                                                                                              '....',
                                                                                                            ),
                                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                  font: GoogleFonts.inter(
                                                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                                                  fontSize: 12,
                                                                                                                  letterSpacing: 0.0,
                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                          ),
                                                                                                        ],
                                                                                                      ),
                                                                                                    ].divide(SizedBox(height: 2)),
                                                                                                  ),
                                                                                                ),
                                                                                              ].divide(SizedBox(width: 8)),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                  Column(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                    crossAxisAlignment: CrossAxisAlignment.end,
                                                                                    children: [
                                                                                      Stack(
                                                                                        alignment: AlignmentDirectional(1, -1),
                                                                                        children: [
                                                                                          Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                              border: Border.all(
                                                                                                color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                              ),
                                                                                            ),
                                                                                            child: wrapWithModel(
                                                                                              model: _model.atendancyresponceModels.getModel(
                                                                                                churchMembersIndex.toString(),
                                                                                                churchMembersIndex,
                                                                                              ),
                                                                                              updateCallback: () => safeSetState(() {}),
                                                                                              updateOnChange: true,
                                                                                              child: AtendancyresponceWidget(
                                                                                                key: Key(
                                                                                                  'Keyx98_${churchMembersIndex.toString()}',
                                                                                                ),
                                                                                                dropDownCallBack: () async {
                                                                                                  _model.removeFromMarking(churchMembersItem.id);
                                                                                                  safeSetState(() {});
                                                                                                },
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                          if (_model.marking.contains(churchMembersItem.id) == true)
                                                                                            Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 6, 4, 0),
                                                                                              child: Icon(
                                                                                                Icons.task_alt,
                                                                                                color: FlutterFlowTheme.of(context).success,
                                                                                                size: 18,
                                                                                              ),
                                                                                            ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 8)),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                            if (_model.atendancyresponceModels
                                                                                    .getValueAtIndex(
                                                                                      churchMembersIndex,
                                                                                      (m) => m.dropDownValue,
                                                                                    )
                                                                                    .toString() ==
                                                                                '2')
                                                                              Expanded(
                                                                                child: Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
                                                                                  child: wrapWithModel(
                                                                                    model: _model.permissionNoteModels.getModel(
                                                                                      churchMembersIndex.toString(),
                                                                                      churchMembersIndex,
                                                                                    ),
                                                                                    updateCallback: () => safeSetState(() {}),
                                                                                    child: PermissionNoteWidget(
                                                                                      key: Key(
                                                                                        'Keytkx_${churchMembersIndex.toString()}',
                                                                                      ),
                                                                                      permissionNotesCallBack: () async {
                                                                                        _model.removeFromMarking(churchMembersItem.id);
                                                                                        safeSetState(() {});
                                                                                      },
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            if ((_model.marking.contains(churchMembersItem.id) == false) &&
                                                                                (_model.atendancyresponceModels
                                                                                            .getValueAtIndex(
                                                                                              churchMembersIndex,
                                                                                              (m) => m.dropDownValue,
                                                                                            )
                                                                                            .toString() !=
                                                                                        null &&
                                                                                    _model.atendancyresponceModels
                                                                                            .getValueAtIndex(
                                                                                              churchMembersIndex,
                                                                                              (m) => m.dropDownValue,
                                                                                            )
                                                                                            .toString() !=
                                                                                        ''))
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                                                  children: [
                                                                                    FFButtonWidget(
                                                                                      onPressed: () async {
                                                                                        if (functions.checkIfItemExists(churchMembersItem.id, _model.attendancy.map((e) => e.userId).toList()) == true) {
                                                                                          _model.updateAttendancyAtIndex(
                                                                                            functions.getIndexOfIteminList(churchMembersItem.id, _model.attendancy.map((e) => e.userId).toList())!,
                                                                                            (e) => e
                                                                                              ..status = _model.atendancyresponceModels.getValueAtIndex(
                                                                                                churchMembersIndex,
                                                                                                (m) => m.dropDownValue,
                                                                                              )
                                                                                              ..permissionReasons = _model.permissionNoteModels.getValueAtIndex(
                                                                                                churchMembersIndex,
                                                                                                (m) => m.textController.text,
                                                                                              ),
                                                                                          );
                                                                                          safeSetState(() {});
                                                                                          _model.addToMarking(churchMembersItem.id);
                                                                                          safeSetState(() {});
                                                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                                                            SnackBar(
                                                                                              content: Text(
                                                                                                'Attendance updated',
                                                                                                style: TextStyle(
                                                                                                  color: FlutterFlowTheme.of(context).accent1,
                                                                                                ),
                                                                                              ),
                                                                                              duration: Duration(milliseconds: 4000),
                                                                                              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                            ),
                                                                                          );
                                                                                        } else {
                                                                                          _model.addToAttendancy(ScheduleAttendancyStruct(
                                                                                            scheduleInstanceId: widget!.instanceID,
                                                                                            userId: churchMembersItem.id,
                                                                                            status: _model.atendancyresponceModels.getValueAtIndex(
                                                                                              churchMembersIndex,
                                                                                              (m) => m.dropDownValue,
                                                                                            ),
                                                                                            churchId: widget!.churchID,
                                                                                            username: churchMembersItem.previousChurchId.toString(),
                                                                                            isSeniorPastor: churchMembersItem.isSeniorPastor,
                                                                                            phoneNumber: churchMembersItem.email,
                                                                                            createdAt: functions.dateTimeLocalZone(getCurrentTimestamp).toString(),
                                                                                            markedBy: FFAppState().authUser.id,
                                                                                            permissionReasons: _model.permissionNoteModels.getValueAtIndex(
                                                                                              churchMembersIndex,
                                                                                              (m) => m.textController.text,
                                                                                            ),
                                                                                          ));
                                                                                          safeSetState(() {});
                                                                                          _model.addToMarking(churchMembersItem.id);
                                                                                          safeSetState(() {});
                                                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                                                            SnackBar(
                                                                                              content: Text(
                                                                                                'Attendance recorded',
                                                                                                style: TextStyle(
                                                                                                  color: FlutterFlowTheme.of(context).success,
                                                                                                ),
                                                                                              ),
                                                                                              duration: Duration(milliseconds: 4000),
                                                                                              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                            ),
                                                                                          );
                                                                                        }
                                                                                      },
                                                                                      text: FFLocalizations.of(context).getText(
                                                                                        '8b4zi9w8' /* Done */,
                                                                                      ),
                                                                                      options: FFButtonOptions(
                                                                                        height: 30,
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                                                                                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                                                                                        color: FlutterFlowTheme.of(context).primary,
                                                                                        textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).titleSmall.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).titleSmall.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).titleSmall.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).titleSmall.fontStyle,
                                                                                            ),
                                                                                        elevation: 0,
                                                                                        borderRadius: BorderRadius.circular(8),
                                                                                      ),
                                                                                    ),
                                                                                  ].divide(SizedBox(width: 8)),
                                                                                ),
                                                                              ),
                                                                          ].divide(SizedBox(height: 4)),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  } else {
                                                                    return Visibility(
                                                                      visible: functions.searchItems(
                                                                          churchMembersItem
                                                                              .previousChurchId
                                                                              .toString(),
                                                                          _model
                                                                              .textController
                                                                              .text),
                                                                      child:
                                                                          Container(
                                                                        width: double
                                                                            .infinity,
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).secondaryBackground,
                                                                          borderRadius:
                                                                              BorderRadius.only(
                                                                            topLeft:
                                                                                Radius.circular(8),
                                                                            topRight:
                                                                                Radius.circular(8),
                                                                            bottomLeft:
                                                                                Radius.circular(8),
                                                                            bottomRight:
                                                                                Radius.circular(8),
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: Column(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 8, 0),
                                                                                          child: InkWell(
                                                                                            splashColor: Colors.transparent,
                                                                                            focusColor: Colors.transparent,
                                                                                            hoverColor: Colors.transparent,
                                                                                            highlightColor: Colors.transparent,
                                                                                            onTap: () async {
                                                                                              context.pushNamed(
                                                                                                ProfileMain2Widget.routeName,
                                                                                                queryParameters: {
                                                                                                  'uid': serializeParam(
                                                                                                    churchMembersItem.id,
                                                                                                    ParamType.String,
                                                                                                  ),
                                                                                                }.withoutNulls,
                                                                                              );
                                                                                            },
                                                                                            child: Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: [
                                                                                                if (responsiveVisibility(
                                                                                                  context: context,
                                                                                                  tabletLandscape: false,
                                                                                                  desktop: false,
                                                                                                ))
                                                                                                  Container(
                                                                                                    width: 55,
                                                                                                    height: 55,
                                                                                                    decoration: BoxDecoration(
                                                                                                      color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                      borderRadius: BorderRadius.circular(10),
                                                                                                      border: Border.all(
                                                                                                        color: FlutterFlowTheme.of(context).secondary,
                                                                                                      ),
                                                                                                    ),
                                                                                                    child: Padding(
                                                                                                      padding: EdgeInsets.all(3),
                                                                                                      child: ClipRRect(
                                                                                                        borderRadius: BorderRadius.circular(8),
                                                                                                        child: Image.network(
                                                                                                          valueOrDefault<String>(
                                                                                                            churchMembersItem.visitorId,
                                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                                          ),
                                                                                                          width: 40,
                                                                                                          height: 40,
                                                                                                          fit: BoxFit.cover,
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                Expanded(
                                                                                                  child: Column(
                                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                    children: [
                                                                                                      Row(
                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                        children: [
                                                                                                          Row(
                                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                                            children: [
                                                                                                              Text(
                                                                                                                valueOrDefault<String>(
                                                                                                                  churchMembersItem.previousChurchId.toString(),
                                                                                                                  '....',
                                                                                                                ),
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            ],
                                                                                                          ),
                                                                                                          Row(
                                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                                            children: [
                                                                                                              if (churchMembersItem.isSeniorPastor == true)
                                                                                                                Icon(
                                                                                                                  Icons.verified_user,
                                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                                  size: 16,
                                                                                                                ),
                                                                                                              if (churchMembersItem.visitorBeliefStatus == 'true')
                                                                                                                Icon(
                                                                                                                  Icons.verified_sharp,
                                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                                  size: 16,
                                                                                                                ),
                                                                                                            ].divide(SizedBox(width: 2)),
                                                                                                          ),
                                                                                                        ].divide(SizedBox(width: 4)),
                                                                                                      ),
                                                                                                      Row(
                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                                        children: [
                                                                                                          Text(
                                                                                                            valueOrDefault<String>(
                                                                                                              churchMembersItem.email,
                                                                                                              '....',
                                                                                                            ),
                                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                  font: GoogleFonts.inter(
                                                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                                                  fontSize: 12,
                                                                                                                  letterSpacing: 0.0,
                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                          ),
                                                                                                        ],
                                                                                                      ),
                                                                                                    ].divide(SizedBox(height: 2)),
                                                                                                  ),
                                                                                                ),
                                                                                              ].divide(SizedBox(width: 8)),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                  Column(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                    crossAxisAlignment: CrossAxisAlignment.end,
                                                                                    children: [
                                                                                      Stack(
                                                                                        alignment: AlignmentDirectional(1, -1),
                                                                                        children: [
                                                                                          Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                              border: Border.all(
                                                                                                color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                              ),
                                                                                            ),
                                                                                            child: MarkedAttendancyResponceWidget(
                                                                                              key: Key('Key6q7_${churchMembersIndex}_of_${churchMembers.length}'),
                                                                                              responce: _model.filledAttendancy.where((e) => e.userId == churchMembersItem.id).toList().firstOrNull?.status,
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 8)),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                            if (_model.filledAttendancy.where((e) => e.userId == churchMembersItem.id).toList().firstOrNull?.status ==
                                                                                2)
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 6),
                                                                                child: FilledPermissionNoteWidget(
                                                                                  key: Key('Keyae8_${churchMembersIndex}_of_${churchMembers.length}'),
                                                                                  permisionNote: _model.filledAttendancy.where((e) => e.userId == churchMembersItem.id).toList().firstOrNull?.permissionReasons,
                                                                                ),
                                                                              ),
                                                                          ].divide(SizedBox(height: 4)),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  }
                                                                },
                                                              );
                                                            },
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        width: 100,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            FFButtonWidget(
                                              onPressed: () async {
                                                var confirmDialogResponse =
                                                    await showDialog<bool>(
                                                          context: context,
                                                          builder:
                                                              (alertDialogContext) {
                                                            return AlertDialog(
                                                              title: Text(
                                                                  'Submitting Attendance'),
                                                              content: Text(
                                                                  'Are you sure you want to submit? Once submitted, it cannot be edited for those who are marked'),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () =>
                                                                      Navigator.pop(
                                                                          alertDialogContext,
                                                                          false),
                                                                  child: Text(
                                                                      'Cancel'),
                                                                ),
                                                                TextButton(
                                                                  onPressed: () =>
                                                                      Navigator.pop(
                                                                          alertDialogContext,
                                                                          true),
                                                                  child: Text(
                                                                      'Confirm'),
                                                                ),
                                                              ],
                                                            );
                                                          },
                                                        ) ??
                                                        false;
                                                if (confirmDialogResponse) {
                                                  _model.index = 0;
                                                  safeSetState(() {});
                                                  while (functions
                                                      .checkIfIndexIsLess(
                                                          _model.index,
                                                          _model.attendancy
                                                              .length)!) {
                                                    _model.markAttendancy =
                                                        await ScheduleAttendanceTable()
                                                            .insert({
                                                      'schedule_instance_id':
                                                          widget!.instanceID,
                                                      'user_id': _model
                                                          .attendancy
                                                          .elementAtOrNull(
                                                              _model.index)
                                                          ?.userId,
                                                      'status': _model
                                                          .attendancy
                                                          .elementAtOrNull(
                                                              _model.index)
                                                          ?.status,
                                                      'mapLng': _model
                                                          .attendancy
                                                          .elementAtOrNull(
                                                              _model.index)
                                                          ?.mapLng,
                                                      'mapLat': _model
                                                          .attendancy
                                                          .elementAtOrNull(
                                                              _model.index)
                                                          ?.mapLat,
                                                      'created_at': supaSerialize<
                                                              DateTime>(
                                                          functions
                                                              .dateTimeLocalZone(
                                                                  getCurrentTimestamp)),
                                                      'marked_by': FFAppState()
                                                          .authUser
                                                          .id,
                                                      'church_id':
                                                          widget!.churchID,
                                                      'permission_reasons': _model
                                                          .attendancy
                                                          .elementAtOrNull(
                                                              _model.index)
                                                          ?.permissionReasons,
                                                    });
                                                    _model.index =
                                                        _model.index + 1;
                                                    safeSetState(() {});
                                                  }

                                                  context.pushNamed(
                                                      SchedulesHomeWidget
                                                          .routeName);
                                                } else {
                                                  context.safePop();
                                                }

                                                safeSetState(() {});
                                              },
                                              text: FFLocalizations.of(context)
                                                  .getText(
                                                'yrwdjl5n' /* Submit */,
                                              ),
                                              options: FFButtonOptions(
                                                height: 40,
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(16, 0, 16, 0),
                                                iconPadding:
                                                    EdgeInsetsDirectional
                                                        .fromSTEB(0, 0, 0, 0),
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                                textStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .titleSmall
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleSmall
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleSmall
                                                                    .fontStyle,
                                                          ),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleSmall
                                                                  .fontStyle,
                                                        ),
                                                elevation: 0,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ).animateOnPageLoad(
                              animationsMap['containerOnPageLoadAnimation']!),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
