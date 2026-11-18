import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/assign_church_member_widget.dart';
import '/components/gospel_leads_shimmering_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:styled_divider/styled_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import 'evangelism_home_model.dart';
export 'evangelism_home_model.dart';

class EvangelismHomeWidget extends StatefulWidget {
  const EvangelismHomeWidget({super.key});

  static String routeName = 'evangelismHome';
  static String routePath = 'evangelismHome';

  @override
  State<EvangelismHomeWidget> createState() => _EvangelismHomeWidgetState();
}

class _EvangelismHomeWidgetState extends State<EvangelismHomeWidget>
    with TickerProviderStateMixin {
  late EvangelismHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EvangelismHomeModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.getGospelLeads = await GospelLeadsCall.call();

      FFAppState().gospelLeads = ((_model.getGospelLeads?.jsonBody ?? '')
              .toList()
              .map<GospelLeadsStruct?>(GospelLeadsStruct.maybeFromMap)
              .toList() as Iterable<GospelLeadsStruct?>)
          .withoutNulls
          .toList()
          .cast<GospelLeadsStruct>();
      safeSetState(() {});
      _model.gospelLeadLoaded = true;
      safeSetState(() {});
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

    _model.tabBarController = TabController(
      vsync: this,
      length: 3,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            context.pushNamed(AddGospelLeadWidget.routeName);
          },
          backgroundColor: FlutterFlowTheme.of(context).primary,
          elevation: 8,
          child: Icon(
            Icons.add,
            color: FlutterFlowTheme.of(context).secondaryBackground,
            size: 24,
          ),
        ),
        body: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 190,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: Image.network(
                          'https://images.unsplash.com/photo-1458593140930-1f9049c952c1?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHNlYXJjaHwyMHx8amVzdXN8ZW58MHx8fHwxNzI0OTI1OTA3fDA&ixlib=rb-4.0.3&q=80&w=1080',
                        ).image,
                      ),
                    ),
                    child: Container(
                      width: 100,
                      decoration: BoxDecoration(
                        color: Color(0x9A1D2428),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(12, 44, 12, 0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 20,
                                  borderWidth: 1,
                                  buttonSize: 40,
                                  fillColor: Color(0x38E0E0E0),
                                  icon: Icon(
                                    Icons.chevron_left,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    size: 24,
                                  ),
                                  onPressed: () async {
                                    context.safePop();
                                  },
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      0, 0, 0, 6),
                                  child: Text(
                                    FFLocalizations.of(context).getText(
                                      '4ge8yaxz' /* GOSPEL TO ALL PEOPLE */,
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .displaySmall
                                        .override(
                                          font: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w600,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .displaySmall
                                                    .fontStyle,
                                          ),
                                          color: Colors.white,
                                          fontSize: 18,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w600,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .displaySmall
                                                  .fontStyle,
                                        ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      0, 4, 0, 0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _model.textController,
                                          focusNode: _model.textFieldFocusNode,
                                          autofocus: false,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            labelText:
                                                FFLocalizations.of(context)
                                                    .getText(
                                              '0l0l2ajl' /* Search name here.. */,
                                            ),
                                            labelStyle: FlutterFlowTheme.of(
                                                    context)
                                                .labelMedium
                                                .override(
                                                  font: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .labelMedium
                                                            .fontStyle,
                                                  ),
                                                  color: Color(0xBEFFFFFF),
                                                  fontSize: 14,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w500,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                            hintStyle: FlutterFlowTheme.of(
                                                    context)
                                                .labelMedium
                                                .override(
                                                  font: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .labelMedium
                                                            .fontStyle,
                                                  ),
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .secondaryText,
                                                  fontSize: 14,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w500,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .offBlackWhite,
                                                width: 2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                                width: 2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFF5963),
                                                width: 2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFF5963),
                                                width: 2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            contentPadding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    20, 0, 0, 0),
                                            suffixIcon: Icon(
                                              Icons.search_rounded,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                            ),
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                font:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontWeight: FontWeight.w500,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                                color: Color(0xFF15161E),
                                                fontSize: 14,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.w500,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontStyle,
                                              ),
                                          cursorColor:
                                              FlutterFlowTheme.of(context)
                                                  .primary,
                                          validator: _model
                                              .textControllerValidator
                                              .asValidator(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(0, 16, 0, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    FFButtonWidget(
                      onPressed: () async {
                        context.pushNamed(OutReachProgrammeWidget.routeName);
                      },
                      text: FFLocalizations.of(context).getText(
                        'ksd8zyci' /*  Programmes */,
                      ),
                      options: FFButtonOptions(
                        height: 32,
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                        color: FlutterFlowTheme.of(context).primaryBackground,
                        textStyle:
                            FlutterFlowTheme.of(context).titleSmall.override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .fontStyle,
                                  ),
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontSize: 13,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontStyle,
                                ),
                        elevation: 4,
                        borderSide: BorderSide(
                          color: FlutterFlowTheme.of(context).primary,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    FFButtonWidget(
                      onPressed: () {
                        print('Button pressed ...');
                      },
                      text: FFLocalizations.of(context).getText(
                        'zr0rnbua' /*  Statistics */,
                      ),
                      options: FFButtonOptions(
                        height: 32,
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                        color: FlutterFlowTheme.of(context).primaryBackground,
                        textStyle:
                            FlutterFlowTheme.of(context).titleSmall.override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .fontStyle,
                                  ),
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontSize: 13,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontStyle,
                                ),
                        elevation: 4,
                        borderSide: BorderSide(
                          color: FlutterFlowTheme.of(context).primary,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ].divide(SizedBox(width: 24)).addToStart(SizedBox(width: 12)),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    children: [
                      Align(
                        alignment: Alignment(0, 0),
                        child: TabBar(
                          isScrollable: true,
                          labelColor: FlutterFlowTheme.of(context).secondary,
                          unselectedLabelColor:
                              FlutterFlowTheme.of(context).offblack,
                          labelStyle:
                              FlutterFlowTheme.of(context).titleMedium.override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontStyle,
                                    ),
                                    fontSize: 14,
                                    letterSpacing: 0.0,
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontStyle,
                                  ),
                          unselectedLabelStyle: TextStyle(),
                          indicatorColor: FlutterFlowTheme.of(context).primary,
                          padding: EdgeInsets.all(2),
                          tabs: [
                            Tab(
                              text: FFLocalizations.of(context).getText(
                                'ih6om99q' /* All Outreach Leads */,
                              ),
                            ),
                            Tab(
                              text: FFLocalizations.of(context).getText(
                                'kjqb57ve' /* My Outreach Leads */,
                              ),
                            ),
                            Tab(
                              text: FFLocalizations.of(context).getText(
                                'bed9wvla' /* My Followups */,
                              ),
                            ),
                          ],
                          controller: _model.tabBarController,
                          onTap: (i) async {
                            [() async {}, () async {}, () async {}][i]();
                          },
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _model.tabBarController,
                          children: [
                            Builder(
                              builder: (context) {
                                if (_model.filterisOn == true) {
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 8, 0, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  16, 0, 16, 12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                      '6vs8tnc0' /* Total leads */,
                                                    ),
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
                                                            fontStyle: FontStyle
                                                                .italic,
                                                          ),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .offblack,
                                                          fontSize: 16,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                                  ),
                                                  Text(
                                                    valueOrDefault<String>(
                                                      _model.filteredUser
                                                          ?.where((e) =>
                                                              e.churchId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId)
                                                          .toList()
                                                          ?.length
                                                          ?.toString(),
                                                      '0',
                                                    ),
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
                                                              .offblack,
                                                          fontSize: 16,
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
                                                ].divide(SizedBox(width: 9)),
                                              ),
                                              FlutterFlowIconButton(
                                                borderRadius: 20,
                                                buttonSize: 40,
                                                fillColor:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                icon: Icon(
                                                  Icons.restore,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .info,
                                                  size: 24,
                                                ),
                                                onPressed: () async {
                                                  safeSetState(() {
                                                    _model
                                                        .programmesValueController
                                                        ?.reset();
                                                    _model.programmesValue =
                                                        null;
                                                    _model
                                                        .subProgrammesValueController
                                                        ?.reset();
                                                    _model.subProgrammesValue =
                                                        null;
                                                    _model
                                                        .commitmentStausIDValueController
                                                        ?.reset();
                                                    _model.commitmentStausIDValue =
                                                        null;
                                                  });
                                                  safeSetState(() {
                                                    _model.textController
                                                        ?.clear();
                                                  });
                                                  _model.programmeId = null;
                                                  _model.commitmentStatusId =
                                                      null;
                                                  _model.startDate = null;
                                                  _model.endDate = null;
                                                  _model.subProgrammeId = null;
                                                  _model.showFilterButton =
                                                      null;
                                                  _model.filterisOn = null;
                                                  safeSetState(() {});
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(16, 0, 16, 0),
                                              child: Builder(
                                                builder: (context) {
                                                  final gospelLeadsFiltered = _model
                                                          .filteredUser
                                                          ?.where((e) =>
                                                              e.churchId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId)
                                                          .toList()
                                                          ?.toList() ??
                                                      [];
                                                  if (gospelLeadsFiltered
                                                      .isEmpty) {
                                                    return EmptyStateDynamicWidget(
                                                      icon: Icon(
                                                        Icons.groups_2_rounded,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .offblack,
                                                        size: 48,
                                                      ),
                                                      title:
                                                          'Empty Filtered results',
                                                      body:
                                                          'It seems that, there is no data matching given filters',
                                                    );
                                                  }

                                                  return ListView.separated(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                      0,
                                                      0,
                                                      0,
                                                      100,
                                                    ),
                                                    shrinkWrap: true,
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    itemCount:
                                                        gospelLeadsFiltered
                                                            .length,
                                                    separatorBuilder: (_, __) =>
                                                        SizedBox(height: 14),
                                                    itemBuilder: (context,
                                                        gospelLeadsFilteredIndex) {
                                                      final gospelLeadsFilteredItem =
                                                          gospelLeadsFiltered[
                                                              gospelLeadsFilteredIndex];
                                                      return Visibility(
                                                        visible: functions.searchItems(
                                                            gospelLeadsFilteredItem
                                                                .firstName,
                                                            _model
                                                                .textController
                                                                .text),
                                                        child: InkWell(
                                                          splashColor: Colors
                                                              .transparent,
                                                          focusColor: Colors
                                                              .transparent,
                                                          hoverColor: Colors
                                                              .transparent,
                                                          highlightColor: Colors
                                                              .transparent,
                                                          onTap: () async {
                                                            context.pushNamed(
                                                              OutReachLeadWidget
                                                                  .routeName,
                                                              queryParameters: {
                                                                'gospelLeadID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .id,
                                                                  ParamType.int,
                                                                ),
                                                                'fName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .firstName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'gender':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .gender,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'ageGroup':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .groupName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'maritalStatus':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .maritalStatus,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'occupations':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .occupation,
                                                                  ParamType
                                                                      .String,
                                                                  isList: true,
                                                                ),
                                                                'date':
                                                                    serializeParam(
                                                                  functions.txtToTimestampp(
                                                                      gospelLeadsFilteredItem
                                                                          .createdAt),
                                                                  ParamType
                                                                      .DateTime,
                                                                ),
                                                                'address':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .address,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'outreachProgremme':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'outreachSubProgramme':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .subProgrammeName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'commitmentStatus':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .commitmentStatusName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'photo':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .photo,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'phoneNumber':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .phoneNumber,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'age':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .age,
                                                                  ParamType.int,
                                                                ),
                                                                'email':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .email,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'otherDescription':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .otherDescriptions,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'commitmentColor':
                                                                    serializeParam(
                                                                  () {
                                                                    if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        3) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        6) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        7) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        8) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .error;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        9) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .error;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        10) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .offblack;
                                                                    }
                                                                  }(),
                                                                  ParamType
                                                                      .Color,
                                                                ),
                                                                'mName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .middleName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'lastName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .lastName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'programmeID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeId,
                                                                  ParamType.int,
                                                                ),
                                                                'subProgrammeID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .subProgrammeId,
                                                                  ParamType.int,
                                                                ),
                                                                'ageGroupID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .ageGroupId,
                                                                  ParamType.int,
                                                                ),
                                                                'maritalStatusID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .maritalStatusId,
                                                                  ParamType.int,
                                                                ),
                                                                'commmitmentStatusID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .commitmentStatusId,
                                                                  ParamType.int,
                                                                ),
                                                                'categoryName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeCategoryName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'memberEnteredData':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .churchMember,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'assignedMemberId':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .assignedMemebrId,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                              }.withoutNulls,
                                                            );
                                                          },
                                                          child: Container(
                                                            height: 170,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .only(
                                                                topLeft: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        8),
                                                              ),
                                                            ),
                                                            child: Stack(
                                                              children: [
                                                                Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Container(
                                                                            width:
                                                                                112,
                                                                            height:
                                                                                128,
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                              borderRadius: BorderRadius.only(
                                                                                topLeft: Radius.circular(8),
                                                                                bottomLeft: Radius.circular(8),
                                                                              ),
                                                                            ),
                                                                            child:
                                                                                InkWell(
                                                                              splashColor: Colors.transparent,
                                                                              focusColor: Colors.transparent,
                                                                              hoverColor: Colors.transparent,
                                                                              highlightColor: Colors.transparent,
                                                                              onTap: () async {
                                                                                await Navigator.push(
                                                                                  context,
                                                                                  PageTransition(
                                                                                    type: PageTransitionType.fade,
                                                                                    child: FlutterFlowExpandedImageView(
                                                                                      image: Image.network(
                                                                                        valueOrDefault<String>(
                                                                                          gospelLeadsFilteredItem.photo,
                                                                                          'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                        ),
                                                                                        fit: BoxFit.contain,
                                                                                      ),
                                                                                      allowRotation: false,
                                                                                      tag: valueOrDefault<String>(
                                                                                        gospelLeadsFilteredItem.photo,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsFilteredIndex',
                                                                                      ),
                                                                                      useHeroAnimation: true,
                                                                                    ),
                                                                                  ),
                                                                                );
                                                                              },
                                                                              child: Hero(
                                                                                tag: valueOrDefault<String>(
                                                                                  gospelLeadsFilteredItem.photo,
                                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsFilteredIndex',
                                                                                ),
                                                                                transitionOnUserGestures: true,
                                                                                child: ClipRRect(
                                                                                  borderRadius: BorderRadius.only(
                                                                                    topLeft: Radius.circular(8),
                                                                                    bottomLeft: Radius.circular(8),
                                                                                  ),
                                                                                  child: Image.network(
                                                                                    valueOrDefault<String>(
                                                                                      gospelLeadsFilteredItem.photo,
                                                                                      'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                    ),
                                                                                    width: 318,
                                                                                    height: double.infinity,
                                                                                    fit: BoxFit.cover,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          Stack(
                                                                        children: [
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: [
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  children: [
                                                                                    Text(
                                                                                      dateTimeFormat(
                                                                                        "relative",
                                                                                        functions.txtToTimestampp(gospelLeadsFilteredItem.createdAt),
                                                                                        locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                      ),
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            font: GoogleFonts.inter(
                                                                                              fontWeight: FontWeight.normal,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                            color: FlutterFlowTheme.of(context).lebelText,
                                                                                            letterSpacing: 0.0,
                                                                                            fontWeight: FontWeight.normal,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                    ),
                                                                                    Container(
                                                                                      decoration: BoxDecoration(
                                                                                        color: () {
                                                                                          if (gospelLeadsFilteredItem.commitmentStatusId == 3) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 6) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 7) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 8) {
                                                                                            return FlutterFlowTheme.of(context).error;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 9) {
                                                                                            return FlutterFlowTheme.of(context).error;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 10) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else {
                                                                                            return FlutterFlowTheme.of(context).primary;
                                                                                          }
                                                                                        }(),
                                                                                        borderRadius: BorderRadius.only(
                                                                                          bottomLeft: Radius.circular(8),
                                                                                        ),
                                                                                      ),
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(3, 3, 6, 3),
                                                                                        child: Text(
                                                                                          gospelLeadsFilteredItem.commitmentStatusName,
                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                font: GoogleFonts.inter(
                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                  fontStyle: FontStyle.italic,
                                                                                                ),
                                                                                                color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                letterSpacing: 0.0,
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FontStyle.italic,
                                                                                              ),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Expanded(
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Column(
                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.person_sharp,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Expanded(
                                                                                                        child: Text(
                                                                                                          '${gospelLeadsFilteredItem.firstName} ${gospelLeadsFilteredItem.lastName}',
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).headlineSmall.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FontWeight.w300,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                ),
                                                                                                                fontSize: 14,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.location_on_outlined,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Text(
                                                                                                        gospelLeadsFilteredItem.address,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.tag,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      if (gospelLeadsFilteredItem.subProgrammeName != null && gospelLeadsFilteredItem.subProgrammeName != '')
                                                                                                        Text(
                                                                                                          gospelLeadsFilteredItem.subProgrammeName,
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FontWeight.w300,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      if (gospelLeadsFilteredItem.subProgrammeName == null || gospelLeadsFilteredItem.subProgrammeName == '')
                                                                                                        Text(
                                                                                                          gospelLeadsFilteredItem.programmeName,
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.phone,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Text(
                                                                                                        gospelLeadsFilteredItem.phoneNumber,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                ].divide(SizedBox(height: 5)),
                                                                                              ),
                                                                                            ),
                                                                                          ].divide(SizedBox(width: 8)),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              StyledDivider(
                                                                                height: 2,
                                                                                thickness: 1,
                                                                                indent: 12,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                lineStyle: DividerLineStyle.dashed,
                                                                              ),
                                                                              Align(
                                                                                alignment: AlignmentDirectional(0, 0.98),
                                                                                child: Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(5, 6, 6, 8),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                                                    children: [
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId == null || gospelLeadsFilteredItem.assignedMemebrId == '')
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            await showModalBottomSheet(
                                                                                              isScrollControlled: true,
                                                                                              backgroundColor: Colors.transparent,
                                                                                              useSafeArea: true,
                                                                                              context: context,
                                                                                              builder: (context) {
                                                                                                return GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(context).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Padding(
                                                                                                    padding: MediaQuery.viewInsetsOf(context),
                                                                                                    child: Container(
                                                                                                      height: MediaQuery.sizeOf(context).height * 0.8,
                                                                                                      child: AssignChurchMemberWidget(
                                                                                                        gospelLeadID: gospelLeadsFilteredItem.id,
                                                                                                        churchID: gospelLeadsFilteredItem.churchId,
                                                                                                        fName: gospelLeadsFilteredItem.firstName,
                                                                                                        mName: gospelLeadsFilteredItem.middleName,
                                                                                                        lName: gospelLeadsFilteredItem.lastName,
                                                                                                        photo: gospelLeadsFilteredItem.photo,
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                );
                                                                                              },
                                                                                            ).then((value) => safeSetState(() {}));
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                              border: Border.all(
                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                              ),
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(4),
                                                                                              child: Text(
                                                                                                FFLocalizations.of(context).getText(
                                                                                                  'woyesgit' /* Assign church member */,
                                                                                                ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId != null && gospelLeadsFilteredItem.assignedMemebrId != '')
                                                                                        Column(
                                                                                          mainAxisSize: MainAxisSize.min,
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Text(
                                                                                              FFLocalizations.of(context).getText(
                                                                                                '0fqb6oxw' /* Assigned to: */,
                                                                                              ),
                                                                                              textAlign: TextAlign.end,
                                                                                              maxLines: 2,
                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                    font: GoogleFonts.inter(
                                                                                                      fontWeight: FontWeight.w300,
                                                                                                      fontStyle: FontStyle.italic,
                                                                                                    ),
                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    letterSpacing: 0.0,
                                                                                                    fontWeight: FontWeight.w300,
                                                                                                    fontStyle: FontStyle.italic,
                                                                                                  ),
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                Text(
                                                                                                  gospelLeadsFilteredItem.assignedPersonName,
                                                                                                  textAlign: TextAlign.end,
                                                                                                  maxLines: 2,
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.w300,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.w300,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                                if (gospelLeadsFilteredItem.assignedPersonIsSeniorPastor == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 14,
                                                                                                  ),
                                                                                                if (gospelLeadsFilteredItem.assignedPersonIsVerified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 14,
                                                                                                  ),
                                                                                              ],
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId != null && gospelLeadsFilteredItem.assignedMemebrId != '')
                                                                                        Container(
                                                                                          width: 37,
                                                                                          height: 37,
                                                                                          clipBehavior: Clip.antiAlias,
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Image.network(
                                                                                            valueOrDefault<String>(
                                                                                              gospelLeadsFilteredItem.assignedPersonPhoto,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                            ),
                                                                                            fit: BoxFit.cover,
                                                                                          ),
                                                                                        ),
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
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
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 2)),
                                    ),
                                  );
                                } else {
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 8, 0, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        if (((FFAppState()
                                                    .gospelLeads
                                                    .where((e) =>
                                                        e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId)
                                                    .toList()
                                                    .isNotEmpty) ==
                                                true) &&
                                            (_model.gospelLeadLoaded == true))
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    16, 0, 16, 12),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      FFLocalizations.of(
                                                              context)
                                                          .getText(
                                                        'jvt27qtt' /* Total leads: */,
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
                                                                    .offblack,
                                                                fontSize: 16,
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
                                                    Text(
                                                      valueOrDefault<String>(
                                                        FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                e.churchId ==
                                                                FFAppState()
                                                                    .authUser
                                                                    .currentChurchId)
                                                            .toList()
                                                            .length
                                                            .toString(),
                                                        '0',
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
                                                                    .offblack,
                                                                fontSize: 16,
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
                                                  ].divide(SizedBox(width: 9)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Builder(
                                              builder: (context) {
                                                if ((FFAppState()
                                                        .gospelLeads
                                                        .where((e) =>
                                                            e.churchId ==
                                                            FFAppState()
                                                                .authUser
                                                                .currentChurchId)
                                                        .toList()
                                                        .isNotEmpty) ==
                                                    true) {
                                                  return Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 0, 16, 0),
                                                    child: Builder(
                                                      builder: (context) {
                                                        final gospelLeads =
                                                            FFAppState()
                                                                .gospelLeads
                                                                .where((e) =>
                                                                    e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId)
                                                                .toList();

                                                        return ListView
                                                            .separated(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          shrinkWrap: true,
                                                          scrollDirection:
                                                              Axis.vertical,
                                                          itemCount: gospelLeads
                                                              .length,
                                                          separatorBuilder: (_,
                                                                  __) =>
                                                              SizedBox(
                                                                  height: 14),
                                                          itemBuilder: (context,
                                                              gospelLeadsIndex) {
                                                            final gospelLeadsItem =
                                                                gospelLeads[
                                                                    gospelLeadsIndex];
                                                            return Visibility(
                                                              visible: functions.searchItems(
                                                                  gospelLeadsItem
                                                                      .firstName,
                                                                  _model
                                                                      .textController
                                                                      .text),
                                                              child: InkWell(
                                                                splashColor: Colors
                                                                    .transparent,
                                                                focusColor: Colors
                                                                    .transparent,
                                                                hoverColor: Colors
                                                                    .transparent,
                                                                highlightColor:
                                                                    Colors
                                                                        .transparent,
                                                                onTap:
                                                                    () async {
                                                                  context
                                                                      .pushNamed(
                                                                    OutReachLeadWidget
                                                                        .routeName,
                                                                    queryParameters:
                                                                        {
                                                                      'gospelLeadID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .id,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'fName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .firstName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'gender':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .gender,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'ageGroup':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .groupName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'maritalStatus':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .maritalStatus,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'occupations':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .occupation,
                                                                        ParamType
                                                                            .String,
                                                                        isList:
                                                                            true,
                                                                      ),
                                                                      'date':
                                                                          serializeParam(
                                                                        functions
                                                                            .txtToTimestampp(gospelLeadsItem.createdAt),
                                                                        ParamType
                                                                            .DateTime,
                                                                      ),
                                                                      'address':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .address,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'outreachProgremme':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'outreachSubProgramme':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .subProgrammeName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'commitmentStatus':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .commitmentStatusName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'photo':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .photo,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'phoneNumber':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .phoneNumber,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'age':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .age,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'email':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .email,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'otherDescription':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .otherDescriptions,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'commitmentColor':
                                                                          serializeParam(
                                                                        () {
                                                                          if (gospelLeadsItem.commitmentStatusId ==
                                                                              3) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              6) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              7) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              8) {
                                                                            return FlutterFlowTheme.of(context).error;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              9) {
                                                                            return FlutterFlowTheme.of(context).error;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              10) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else {
                                                                            return FlutterFlowTheme.of(context).offblack;
                                                                          }
                                                                        }(),
                                                                        ParamType
                                                                            .Color,
                                                                      ),
                                                                      'mName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .middleName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'lastName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .lastName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'programmeID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'subProgrammeID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .subProgrammeId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'ageGroupID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .ageGroupId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'maritalStatusID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .maritalStatusId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'commmitmentStatusID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .commitmentStatusId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'categoryName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeCategoryName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'memberEnteredData':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .churchMember,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'assignedMemberId':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .assignedMemebrId,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                    }.withoutNulls,
                                                                  );
                                                                },
                                                                child:
                                                                    Container(
                                                                  width: 100,
                                                                  height: 169,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .only(
                                                                      topLeft: Radius
                                                                          .circular(
                                                                              8),
                                                                      bottomLeft:
                                                                          Radius.circular(
                                                                              8),
                                                                    ),
                                                                  ),
                                                                  child: Stack(
                                                                    children: [
                                                                      Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Container(
                                                                                  width: 112,
                                                                                  height: 128,
                                                                                  decoration: BoxDecoration(
                                                                                    color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                    borderRadius: BorderRadius.only(
                                                                                      topLeft: Radius.circular(8),
                                                                                      bottomLeft: Radius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  child: InkWell(
                                                                                    splashColor: Colors.transparent,
                                                                                    focusColor: Colors.transparent,
                                                                                    hoverColor: Colors.transparent,
                                                                                    highlightColor: Colors.transparent,
                                                                                    onTap: () async {
                                                                                      await Navigator.push(
                                                                                        context,
                                                                                        PageTransition(
                                                                                          type: PageTransitionType.fade,
                                                                                          child: FlutterFlowExpandedImageView(
                                                                                            image: Image.network(
                                                                                              valueOrDefault<String>(
                                                                                                gospelLeadsItem.photo,
                                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              fit: BoxFit.contain,
                                                                                            ),
                                                                                            allowRotation: false,
                                                                                            tag: valueOrDefault<String>(
                                                                                              gospelLeadsItem.photo,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsIndex',
                                                                                            ),
                                                                                            useHeroAnimation: true,
                                                                                          ),
                                                                                        ),
                                                                                      );
                                                                                    },
                                                                                    child: Hero(
                                                                                      tag: valueOrDefault<String>(
                                                                                        gospelLeadsItem.photo,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsIndex',
                                                                                      ),
                                                                                      transitionOnUserGestures: true,
                                                                                      child: ClipRRect(
                                                                                        borderRadius: BorderRadius.only(
                                                                                          topLeft: Radius.circular(8),
                                                                                          bottomLeft: Radius.circular(8),
                                                                                        ),
                                                                                        child: Image.network(
                                                                                          valueOrDefault<String>(
                                                                                            gospelLeadsItem.photo,
                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                          ),
                                                                                          width: 318,
                                                                                          height: double.infinity,
                                                                                          fit: BoxFit.cover,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Stack(
                                                                              children: [
                                                                                Column(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                        children: [
                                                                                          Text(
                                                                                            dateTimeFormat(
                                                                                              "relative",
                                                                                              functions.txtToTimestampp(gospelLeadsItem.createdAt),
                                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                            ),
                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FontWeight.normal,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FontWeight.normal,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                ),
                                                                                          ),
                                                                                          Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: () {
                                                                                                if (gospelLeadsItem.commitmentStatusId == 3) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 6) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 7) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 8) {
                                                                                                  return FlutterFlowTheme.of(context).error;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 9) {
                                                                                                  return FlutterFlowTheme.of(context).error;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 10) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else {
                                                                                                  return FlutterFlowTheme.of(context).primary;
                                                                                                }
                                                                                              }(),
                                                                                              borderRadius: BorderRadius.only(
                                                                                                bottomLeft: Radius.circular(8),
                                                                                              ),
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(3, 3, 6, 3),
                                                                                              child: Text(
                                                                                                gospelLeadsItem.commitmentStatusName,
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                        fontStyle: FontStyle.italic,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                      fontStyle: FontStyle.italic,
                                                                                                    ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        children: [
                                                                                          Expanded(
                                                                                            child: Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Column(
                                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                      children: [
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.person_sharp,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Expanded(
                                                                                                              child: Text(
                                                                                                                '${gospelLeadsItem.firstName} ${gospelLeadsItem.lastName}',
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).headlineSmall.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                      ),
                                                                                                                      fontSize: 14,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.location_on_outlined,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Text(
                                                                                                              gospelLeadsItem.address,
                                                                                                              maxLines: 1,
                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                    font: GoogleFonts.inter(
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                    letterSpacing: 0.0,
                                                                                                                    fontWeight: FontWeight.w300,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.tag,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            if (gospelLeadsItem.subProgrammeName != null && gospelLeadsItem.subProgrammeName != '')
                                                                                                              Text(
                                                                                                                gospelLeadsItem.subProgrammeName,
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            if (gospelLeadsItem.subProgrammeName == null || gospelLeadsItem.subProgrammeName == '')
                                                                                                              Text(
                                                                                                                gospelLeadsItem.programmeName,
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.phone,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Text(
                                                                                                              gospelLeadsItem.phoneNumber,
                                                                                                              maxLines: 1,
                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                    font: GoogleFonts.inter(
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                    letterSpacing: 0.0,
                                                                                                                    fontWeight: FontWeight.w300,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                      ].divide(SizedBox(height: 5)),
                                                                                                    ),
                                                                                                  ),
                                                                                                ].divide(SizedBox(width: 8)),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                    StyledDivider(
                                                                                      height: 2,
                                                                                      thickness: 1,
                                                                                      indent: 12,
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      lineStyle: DividerLineStyle.dashed,
                                                                                    ),
                                                                                    Align(
                                                                                      alignment: AlignmentDirectional(0, 0.98),
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(5, 6, 6, 8),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                                                          children: [
                                                                                            if (gospelLeadsItem.assignedMemebrId == null || gospelLeadsItem.assignedMemebrId == '')
                                                                                              InkWell(
                                                                                                splashColor: Colors.transparent,
                                                                                                focusColor: Colors.transparent,
                                                                                                hoverColor: Colors.transparent,
                                                                                                highlightColor: Colors.transparent,
                                                                                                onTap: () async {
                                                                                                  await showModalBottomSheet(
                                                                                                    isScrollControlled: true,
                                                                                                    backgroundColor: Colors.transparent,
                                                                                                    useSafeArea: true,
                                                                                                    context: context,
                                                                                                    builder: (context) {
                                                                                                      return GestureDetector(
                                                                                                        onTap: () {
                                                                                                          FocusScope.of(context).unfocus();
                                                                                                          FocusManager.instance.primaryFocus?.unfocus();
                                                                                                        },
                                                                                                        child: Padding(
                                                                                                          padding: MediaQuery.viewInsetsOf(context),
                                                                                                          child: Container(
                                                                                                            height: MediaQuery.sizeOf(context).height * 0.8,
                                                                                                            child: AssignChurchMemberWidget(
                                                                                                              gospelLeadID: gospelLeadsItem.id,
                                                                                                              churchID: gospelLeadsItem.churchId,
                                                                                                              fName: gospelLeadsItem.firstName,
                                                                                                              mName: gospelLeadsItem.middleName,
                                                                                                              lName: gospelLeadsItem.lastName,
                                                                                                              photo: gospelLeadsItem.photo,
                                                                                                            ),
                                                                                                          ),
                                                                                                        ),
                                                                                                      );
                                                                                                    },
                                                                                                  ).then((value) => safeSetState(() {}));
                                                                                                },
                                                                                                child: Container(
                                                                                                  decoration: BoxDecoration(
                                                                                                    borderRadius: BorderRadius.circular(4),
                                                                                                    border: Border.all(
                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    ),
                                                                                                  ),
                                                                                                  child: Padding(
                                                                                                    padding: EdgeInsets.all(4),
                                                                                                    child: Text(
                                                                                                      FFLocalizations.of(context).getText(
                                                                                                        'uuevqaz6' /* Assign church member */,
                                                                                                      ),
                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                            font: GoogleFonts.inter(
                                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                            letterSpacing: 0.0,
                                                                                                            fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                          ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            if (gospelLeadsItem.assignedMemebrId != null && gospelLeadsItem.assignedMemebrId != '')
                                                                                              Column(
                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Text(
                                                                                                    FFLocalizations.of(context).getText(
                                                                                                      '7twkn61l' /* Assigned to: */,
                                                                                                    ),
                                                                                                    textAlign: TextAlign.end,
                                                                                                    maxLines: 2,
                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                          font: GoogleFonts.inter(
                                                                                                            fontWeight: FontWeight.w300,
                                                                                                            fontStyle: FontStyle.italic,
                                                                                                          ),
                                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                                          letterSpacing: 0.0,
                                                                                                          fontWeight: FontWeight.w300,
                                                                                                          fontStyle: FontStyle.italic,
                                                                                                        ),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Text(
                                                                                                        gospelLeadsItem.assignedPersonName,
                                                                                                        textAlign: TextAlign.end,
                                                                                                        maxLines: 2,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                      if (gospelLeadsItem.assignedPersonIsSeniorPastor == true)
                                                                                                        Icon(
                                                                                                          Icons.verified_user,
                                                                                                          color: FlutterFlowTheme.of(context).primary,
                                                                                                          size: 14,
                                                                                                        ),
                                                                                                      if (gospelLeadsItem.assignedPersonIsVerified == true)
                                                                                                        Icon(
                                                                                                          Icons.verified_sharp,
                                                                                                          color: FlutterFlowTheme.of(context).primary,
                                                                                                          size: 14,
                                                                                                        ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            if (gospelLeadsItem.assignedMemebrId != null && gospelLeadsItem.assignedMemebrId != '')
                                                                                              Container(
                                                                                                width: 37,
                                                                                                height: 37,
                                                                                                clipBehavior: Clip.antiAlias,
                                                                                                decoration: BoxDecoration(
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Image.network(
                                                                                                  valueOrDefault<String>(
                                                                                                    gospelLeadsItem.assignedPersonPhoto,
                                                                                                    'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                                  ),
                                                                                                  fit: BoxFit.cover,
                                                                                                ),
                                                                                              ),
                                                                                          ].divide(SizedBox(width: 5)),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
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
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  );
                                                } else if (((FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                e.churchId ==
                                                                FFAppState()
                                                                    .authUser
                                                                    .currentChurchId)
                                                            .toList()
                                                            .isNotEmpty) ==
                                                        false) &&
                                                    (_model.gospelLeadLoaded ==
                                                        true)) {
                                                  return Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(0,
                                                                    120, 0, 0),
                                                        child: wrapWithModel(
                                                          model: _model
                                                              .emptyStateDynamicModel1,
                                                          updateCallback: () =>
                                                              safeSetState(
                                                                  () {}),
                                                          child:
                                                              EmptyStateDynamicWidget(
                                                            icon: Icon(
                                                              Icons.groups,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .offblack,
                                                              size: 48,
                                                            ),
                                                            title: 'No Leads',
                                                            body:
                                                                'It seems that there is no gospel lead yet',
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                } else {
                                                  return wrapWithModel(
                                                    model: _model
                                                        .gospelLeadsShimmeringModel1,
                                                    updateCallback: () =>
                                                        safeSetState(() {}),
                                                    child:
                                                        GospelLeadsShimmeringWidget(),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 2)),
                                    ),
                                  );
                                }
                              },
                            ),
                            Builder(
                              builder: (context) {
                                if (_model.filterisOn == true) {
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 8, 0, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  16, 0, 16, 12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                      'rsck7pw9' /* Total leads */,
                                                    ),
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
                                                            fontStyle: FontStyle
                                                                .italic,
                                                          ),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .offblack,
                                                          fontSize: 16,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                                  ),
                                                  Text(
                                                    valueOrDefault<String>(
                                                      _model.filteredUser
                                                          ?.where((e) =>
                                                              (e.churchId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .currentChurchId) &&
                                                              (e.churchMember ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .id))
                                                          .toList()
                                                          ?.length
                                                          ?.toString(),
                                                      '0',
                                                    ),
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
                                                              .offblack,
                                                          fontSize: 16,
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
                                                ].divide(SizedBox(width: 9)),
                                              ),
                                              FlutterFlowIconButton(
                                                borderColor: Colors.transparent,
                                                borderRadius: 20,
                                                buttonSize: 40,
                                                fillColor:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                icon: Icon(
                                                  Icons.restore,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .info,
                                                  size: 24,
                                                ),
                                                onPressed: () async {
                                                  safeSetState(() {
                                                    _model
                                                        .programmesValueController
                                                        ?.reset();
                                                    _model.programmesValue =
                                                        null;
                                                    _model
                                                        .subProgrammesValueController
                                                        ?.reset();
                                                    _model.subProgrammesValue =
                                                        null;
                                                    _model
                                                        .commitmentStausIDValueController
                                                        ?.reset();
                                                    _model.commitmentStausIDValue =
                                                        null;
                                                  });
                                                  safeSetState(() {
                                                    _model.textController
                                                        ?.clear();
                                                  });
                                                  _model.programmeId = null;
                                                  _model.commitmentStatusId =
                                                      null;
                                                  _model.startDate = null;
                                                  _model.endDate = null;
                                                  _model.subProgrammeId = null;
                                                  _model.showFilterButton =
                                                      null;
                                                  _model.filterisOn = null;
                                                  safeSetState(() {});
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(16, 0, 16, 0),
                                              child: Builder(
                                                builder: (context) {
                                                  final gospelLeadsFiltered = _model
                                                          .filteredUser
                                                          ?.where((e) =>
                                                              (e.churchId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .currentChurchId) &&
                                                              (e.churchMember ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .id))
                                                          .toList()
                                                          ?.toList() ??
                                                      [];
                                                  if (gospelLeadsFiltered
                                                      .isEmpty) {
                                                    return EmptyStateDynamicWidget(
                                                      icon: Icon(
                                                        Icons.groups_2_rounded,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .offblack,
                                                        size: 48,
                                                      ),
                                                      title:
                                                          'Empty Filtered results',
                                                      body:
                                                          'It seems that, there is no data matching given filters',
                                                    );
                                                  }

                                                  return ListView.separated(
                                                    padding: EdgeInsets.zero,
                                                    shrinkWrap: true,
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    itemCount:
                                                        gospelLeadsFiltered
                                                            .length,
                                                    separatorBuilder: (_, __) =>
                                                        SizedBox(height: 14),
                                                    itemBuilder: (context,
                                                        gospelLeadsFilteredIndex) {
                                                      final gospelLeadsFilteredItem =
                                                          gospelLeadsFiltered[
                                                              gospelLeadsFilteredIndex];
                                                      return Visibility(
                                                        visible: functions.searchItems(
                                                            gospelLeadsFilteredItem
                                                                .firstName,
                                                            _model
                                                                .textController
                                                                .text),
                                                        child: InkWell(
                                                          splashColor: Colors
                                                              .transparent,
                                                          focusColor: Colors
                                                              .transparent,
                                                          hoverColor: Colors
                                                              .transparent,
                                                          highlightColor: Colors
                                                              .transparent,
                                                          onTap: () async {
                                                            context.pushNamed(
                                                              OutReachLeadWidget
                                                                  .routeName,
                                                              queryParameters: {
                                                                'gospelLeadID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .id,
                                                                  ParamType.int,
                                                                ),
                                                                'fName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .firstName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'gender':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .gender,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'ageGroup':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .groupName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'maritalStatus':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .maritalStatus,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'occupations':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .occupation,
                                                                  ParamType
                                                                      .String,
                                                                  isList: true,
                                                                ),
                                                                'date':
                                                                    serializeParam(
                                                                  functions.txtToTimestampp(
                                                                      gospelLeadsFilteredItem
                                                                          .createdAt),
                                                                  ParamType
                                                                      .DateTime,
                                                                ),
                                                                'address':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .address,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'outreachProgremme':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'outreachSubProgramme':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .subProgrammeName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'commitmentStatus':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .commitmentStatusName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'photo':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .photo,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'phoneNumber':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .phoneNumber,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'age':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .age,
                                                                  ParamType.int,
                                                                ),
                                                                'email':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .email,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'otherDescription':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .otherDescriptions,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'commitmentColor':
                                                                    serializeParam(
                                                                  () {
                                                                    if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        3) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        6) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        7) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        8) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .error;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        9) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .error;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        10) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .offblack;
                                                                    }
                                                                  }(),
                                                                  ParamType
                                                                      .Color,
                                                                ),
                                                                'mName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .middleName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'lastName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .lastName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'programmeID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeId,
                                                                  ParamType.int,
                                                                ),
                                                                'subProgrammeID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .subProgrammeId,
                                                                  ParamType.int,
                                                                ),
                                                                'ageGroupID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .ageGroupId,
                                                                  ParamType.int,
                                                                ),
                                                                'maritalStatusID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .maritalStatusId,
                                                                  ParamType.int,
                                                                ),
                                                                'commmitmentStatusID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .commitmentStatusId,
                                                                  ParamType.int,
                                                                ),
                                                                'categoryName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeCategoryName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'memberEnteredData':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .churchMember,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                              }.withoutNulls,
                                                            );
                                                          },
                                                          child: Container(
                                                            width: 100,
                                                            height: 170,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .only(
                                                                topLeft: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        8),
                                                              ),
                                                            ),
                                                            child: Stack(
                                                              children: [
                                                                Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Container(
                                                                            width:
                                                                                112,
                                                                            height:
                                                                                128,
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                              borderRadius: BorderRadius.only(
                                                                                topLeft: Radius.circular(8),
                                                                                bottomLeft: Radius.circular(8),
                                                                              ),
                                                                            ),
                                                                            child:
                                                                                InkWell(
                                                                              splashColor: Colors.transparent,
                                                                              focusColor: Colors.transparent,
                                                                              hoverColor: Colors.transparent,
                                                                              highlightColor: Colors.transparent,
                                                                              onTap: () async {
                                                                                await Navigator.push(
                                                                                  context,
                                                                                  PageTransition(
                                                                                    type: PageTransitionType.fade,
                                                                                    child: FlutterFlowExpandedImageView(
                                                                                      image: Image.network(
                                                                                        valueOrDefault<String>(
                                                                                          gospelLeadsFilteredItem.photo,
                                                                                          'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                        ),
                                                                                        fit: BoxFit.contain,
                                                                                      ),
                                                                                      allowRotation: false,
                                                                                      tag: valueOrDefault<String>(
                                                                                        gospelLeadsFilteredItem.photo,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsFilteredIndex',
                                                                                      ),
                                                                                      useHeroAnimation: true,
                                                                                    ),
                                                                                  ),
                                                                                );
                                                                              },
                                                                              child: Hero(
                                                                                tag: valueOrDefault<String>(
                                                                                  gospelLeadsFilteredItem.photo,
                                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsFilteredIndex',
                                                                                ),
                                                                                transitionOnUserGestures: true,
                                                                                child: ClipRRect(
                                                                                  borderRadius: BorderRadius.only(
                                                                                    topLeft: Radius.circular(8),
                                                                                    bottomLeft: Radius.circular(8),
                                                                                  ),
                                                                                  child: Image.network(
                                                                                    valueOrDefault<String>(
                                                                                      gospelLeadsFilteredItem.photo,
                                                                                      'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                    ),
                                                                                    width: 318,
                                                                                    height: double.infinity,
                                                                                    fit: BoxFit.cover,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          Stack(
                                                                        children: [
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: [
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  children: [
                                                                                    Text(
                                                                                      dateTimeFormat(
                                                                                        "relative",
                                                                                        functions.txtToTimestampp(gospelLeadsFilteredItem.createdAt),
                                                                                        locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                      ),
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            font: GoogleFonts.inter(
                                                                                              fontWeight: FontWeight.normal,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                            color: FlutterFlowTheme.of(context).lebelText,
                                                                                            letterSpacing: 0.0,
                                                                                            fontWeight: FontWeight.normal,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                    ),
                                                                                    Container(
                                                                                      decoration: BoxDecoration(
                                                                                        color: () {
                                                                                          if (gospelLeadsFilteredItem.commitmentStatusId == 3) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 6) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 7) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 8) {
                                                                                            return FlutterFlowTheme.of(context).error;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 9) {
                                                                                            return FlutterFlowTheme.of(context).error;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 10) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else {
                                                                                            return FlutterFlowTheme.of(context).primary;
                                                                                          }
                                                                                        }(),
                                                                                        borderRadius: BorderRadius.only(
                                                                                          bottomLeft: Radius.circular(8),
                                                                                        ),
                                                                                      ),
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(3, 3, 6, 3),
                                                                                        child: Text(
                                                                                          gospelLeadsFilteredItem.commitmentStatusName,
                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                font: GoogleFonts.inter(
                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                  fontStyle: FontStyle.italic,
                                                                                                ),
                                                                                                color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                letterSpacing: 0.0,
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FontStyle.italic,
                                                                                              ),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Expanded(
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Column(
                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.person_sharp,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Expanded(
                                                                                                        child: Text(
                                                                                                          '${gospelLeadsFilteredItem.firstName} ${gospelLeadsFilteredItem.lastName}',
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).headlineSmall.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FontWeight.w300,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                ),
                                                                                                                fontSize: 14,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.location_on_outlined,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Text(
                                                                                                        gospelLeadsFilteredItem.address,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.tag,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      if (gospelLeadsFilteredItem.subProgrammeName != null && gospelLeadsFilteredItem.subProgrammeName != '')
                                                                                                        Text(
                                                                                                          gospelLeadsFilteredItem.subProgrammeName,
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FontWeight.w300,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      if (gospelLeadsFilteredItem.subProgrammeName == null || gospelLeadsFilteredItem.subProgrammeName == '')
                                                                                                        Text(
                                                                                                          gospelLeadsFilteredItem.programmeName,
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.phone,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Text(
                                                                                                        gospelLeadsFilteredItem.phoneNumber,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                ].divide(SizedBox(height: 5)),
                                                                                              ),
                                                                                            ),
                                                                                          ].divide(SizedBox(width: 8)),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              StyledDivider(
                                                                                height: 2,
                                                                                thickness: 1,
                                                                                indent: 12,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                lineStyle: DividerLineStyle.dashed,
                                                                              ),
                                                                              Align(
                                                                                alignment: AlignmentDirectional(0, 0.98),
                                                                                child: Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(5, 6, 6, 8),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                                                    children: [
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId == null || gospelLeadsFilteredItem.assignedMemebrId == '')
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            await showModalBottomSheet(
                                                                                              isScrollControlled: true,
                                                                                              backgroundColor: Colors.transparent,
                                                                                              useSafeArea: true,
                                                                                              context: context,
                                                                                              builder: (context) {
                                                                                                return GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(context).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Padding(
                                                                                                    padding: MediaQuery.viewInsetsOf(context),
                                                                                                    child: Container(
                                                                                                      height: MediaQuery.sizeOf(context).height * 0.8,
                                                                                                      child: AssignChurchMemberWidget(
                                                                                                        gospelLeadID: gospelLeadsFilteredItem.id,
                                                                                                        churchID: gospelLeadsFilteredItem.churchId,
                                                                                                        fName: gospelLeadsFilteredItem.firstName,
                                                                                                        mName: gospelLeadsFilteredItem.middleName,
                                                                                                        lName: gospelLeadsFilteredItem.lastName,
                                                                                                        photo: gospelLeadsFilteredItem.photo,
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                );
                                                                                              },
                                                                                            ).then((value) => safeSetState(() {}));
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                              border: Border.all(
                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                              ),
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(4),
                                                                                              child: Text(
                                                                                                FFLocalizations.of(context).getText(
                                                                                                  'doyecn55' /* Assign church member */,
                                                                                                ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId != null && gospelLeadsFilteredItem.assignedMemebrId != '')
                                                                                        Column(
                                                                                          mainAxisSize: MainAxisSize.min,
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Text(
                                                                                              FFLocalizations.of(context).getText(
                                                                                                'rr6f89x2' /* Assigned to: */,
                                                                                              ),
                                                                                              textAlign: TextAlign.end,
                                                                                              maxLines: 2,
                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                    font: GoogleFonts.inter(
                                                                                                      fontWeight: FontWeight.w300,
                                                                                                      fontStyle: FontStyle.italic,
                                                                                                    ),
                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    letterSpacing: 0.0,
                                                                                                    fontWeight: FontWeight.w300,
                                                                                                    fontStyle: FontStyle.italic,
                                                                                                  ),
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                Text(
                                                                                                  gospelLeadsFilteredItem.assignedPersonName,
                                                                                                  textAlign: TextAlign.end,
                                                                                                  maxLines: 2,
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.w300,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.w300,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                                if (gospelLeadsFilteredItem.assignedPersonIsSeniorPastor == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 14,
                                                                                                  ),
                                                                                                if (gospelLeadsFilteredItem.assignedPersonIsVerified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 14,
                                                                                                  ),
                                                                                              ],
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId != null && gospelLeadsFilteredItem.assignedMemebrId != '')
                                                                                        Container(
                                                                                          width: 37,
                                                                                          height: 37,
                                                                                          clipBehavior: Clip.antiAlias,
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Image.network(
                                                                                            valueOrDefault<String>(
                                                                                              gospelLeadsFilteredItem.assignedPersonPhoto,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                            ),
                                                                                            fit: BoxFit.cover,
                                                                                          ),
                                                                                        ),
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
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
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 2)),
                                    ),
                                  );
                                } else {
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 8, 0, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        if (((FFAppState()
                                                    .gospelLeads
                                                    .where((e) =>
                                                        e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId)
                                                    .toList()
                                                    .isNotEmpty) ==
                                                true) &&
                                            (_model.gospelLeadLoaded == true))
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    16, 0, 16, 12),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      FFLocalizations.of(
                                                              context)
                                                          .getText(
                                                        '2pcyjnxv' /* Total leads: */,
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
                                                                    .offblack,
                                                                fontSize: 16,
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
                                                    Text(
                                                      valueOrDefault<String>(
                                                        FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.churchMember ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList()
                                                            .length
                                                            .toString(),
                                                        '0',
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
                                                                    .offblack,
                                                                fontSize: 16,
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
                                                  ].divide(SizedBox(width: 9)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Builder(
                                              builder: (context) {
                                                if (((FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.churchMember ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList()
                                                            .isNotEmpty) ==
                                                        true) &&
                                                    (_model.gospelLeadLoaded ==
                                                        true)) {
                                                  return Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 0, 16, 0),
                                                    child: Builder(
                                                      builder: (context) {
                                                        final gospelLeads = FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.churchMember ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList();

                                                        return ListView
                                                            .separated(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          shrinkWrap: true,
                                                          scrollDirection:
                                                              Axis.vertical,
                                                          itemCount: gospelLeads
                                                              .length,
                                                          separatorBuilder: (_,
                                                                  __) =>
                                                              SizedBox(
                                                                  height: 14),
                                                          itemBuilder: (context,
                                                              gospelLeadsIndex) {
                                                            final gospelLeadsItem =
                                                                gospelLeads[
                                                                    gospelLeadsIndex];
                                                            return Visibility(
                                                              visible: functions.searchItems(
                                                                  gospelLeadsItem
                                                                      .firstName,
                                                                  _model
                                                                      .textController
                                                                      .text),
                                                              child: InkWell(
                                                                splashColor: Colors
                                                                    .transparent,
                                                                focusColor: Colors
                                                                    .transparent,
                                                                hoverColor: Colors
                                                                    .transparent,
                                                                highlightColor:
                                                                    Colors
                                                                        .transparent,
                                                                onTap:
                                                                    () async {
                                                                  context
                                                                      .pushNamed(
                                                                    OutReachLeadWidget
                                                                        .routeName,
                                                                    queryParameters:
                                                                        {
                                                                      'gospelLeadID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .id,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'fName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .firstName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'gender':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .gender,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'ageGroup':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .groupName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'maritalStatus':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .maritalStatus,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'occupations':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .occupation,
                                                                        ParamType
                                                                            .String,
                                                                        isList:
                                                                            true,
                                                                      ),
                                                                      'date':
                                                                          serializeParam(
                                                                        functions
                                                                            .txtToTimestampp(gospelLeadsItem.createdAt),
                                                                        ParamType
                                                                            .DateTime,
                                                                      ),
                                                                      'address':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .address,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'outreachProgremme':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'outreachSubProgramme':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .subProgrammeName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'commitmentStatus':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .commitmentStatusName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'photo':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .photo,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'phoneNumber':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .phoneNumber,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'age':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .age,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'email':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .email,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'otherDescription':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .otherDescriptions,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'commitmentColor':
                                                                          serializeParam(
                                                                        () {
                                                                          if (gospelLeadsItem.commitmentStatusId ==
                                                                              3) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              6) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              7) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              8) {
                                                                            return FlutterFlowTheme.of(context).error;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              9) {
                                                                            return FlutterFlowTheme.of(context).error;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              10) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else {
                                                                            return FlutterFlowTheme.of(context).offblack;
                                                                          }
                                                                        }(),
                                                                        ParamType
                                                                            .Color,
                                                                      ),
                                                                      'mName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .middleName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'lastName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .lastName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'programmeID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'subProgrammeID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .subProgrammeId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'ageGroupID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .ageGroupId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'maritalStatusID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .maritalStatusId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'commmitmentStatusID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .commitmentStatusId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'categoryName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeCategoryName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'memberEnteredData':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .churchMember,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                    }.withoutNulls,
                                                                  );
                                                                },
                                                                child:
                                                                    Container(
                                                                  width: 100,
                                                                  height: 169,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .only(
                                                                      topLeft: Radius
                                                                          .circular(
                                                                              8),
                                                                      bottomLeft:
                                                                          Radius.circular(
                                                                              8),
                                                                    ),
                                                                  ),
                                                                  child: Stack(
                                                                    children: [
                                                                      Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Container(
                                                                                  width: 112,
                                                                                  height: 128,
                                                                                  decoration: BoxDecoration(
                                                                                    color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                    borderRadius: BorderRadius.only(
                                                                                      topLeft: Radius.circular(8),
                                                                                      bottomLeft: Radius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  child: InkWell(
                                                                                    splashColor: Colors.transparent,
                                                                                    focusColor: Colors.transparent,
                                                                                    hoverColor: Colors.transparent,
                                                                                    highlightColor: Colors.transparent,
                                                                                    onTap: () async {
                                                                                      await Navigator.push(
                                                                                        context,
                                                                                        PageTransition(
                                                                                          type: PageTransitionType.fade,
                                                                                          child: FlutterFlowExpandedImageView(
                                                                                            image: Image.network(
                                                                                              valueOrDefault<String>(
                                                                                                gospelLeadsItem.photo,
                                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              fit: BoxFit.contain,
                                                                                            ),
                                                                                            allowRotation: false,
                                                                                            tag: valueOrDefault<String>(
                                                                                              gospelLeadsItem.photo,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsIndex',
                                                                                            ),
                                                                                            useHeroAnimation: true,
                                                                                          ),
                                                                                        ),
                                                                                      );
                                                                                    },
                                                                                    child: Hero(
                                                                                      tag: valueOrDefault<String>(
                                                                                        gospelLeadsItem.photo,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsIndex',
                                                                                      ),
                                                                                      transitionOnUserGestures: true,
                                                                                      child: ClipRRect(
                                                                                        borderRadius: BorderRadius.only(
                                                                                          topLeft: Radius.circular(8),
                                                                                          bottomLeft: Radius.circular(8),
                                                                                        ),
                                                                                        child: Image.network(
                                                                                          valueOrDefault<String>(
                                                                                            gospelLeadsItem.photo,
                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                          ),
                                                                                          width: 318,
                                                                                          height: double.infinity,
                                                                                          fit: BoxFit.cover,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Stack(
                                                                              children: [
                                                                                Column(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                        children: [
                                                                                          Text(
                                                                                            dateTimeFormat(
                                                                                              "relative",
                                                                                              functions.txtToTimestampp(gospelLeadsItem.createdAt),
                                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                            ),
                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FontWeight.normal,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FontWeight.normal,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                ),
                                                                                          ),
                                                                                          Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: () {
                                                                                                if (gospelLeadsItem.commitmentStatusId == 3) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 6) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 7) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 8) {
                                                                                                  return FlutterFlowTheme.of(context).error;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 9) {
                                                                                                  return FlutterFlowTheme.of(context).error;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 10) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else {
                                                                                                  return FlutterFlowTheme.of(context).primary;
                                                                                                }
                                                                                              }(),
                                                                                              borderRadius: BorderRadius.only(
                                                                                                bottomLeft: Radius.circular(8),
                                                                                              ),
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(3, 3, 6, 3),
                                                                                              child: Text(
                                                                                                gospelLeadsItem.commitmentStatusName,
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                        fontStyle: FontStyle.italic,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                      fontStyle: FontStyle.italic,
                                                                                                    ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        children: [
                                                                                          Expanded(
                                                                                            child: Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Column(
                                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                      children: [
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.person_sharp,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Expanded(
                                                                                                              child: Text(
                                                                                                                '${gospelLeadsItem.firstName} ${gospelLeadsItem.lastName}',
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).headlineSmall.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                      ),
                                                                                                                      fontSize: 14,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.location_on_outlined,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Text(
                                                                                                              gospelLeadsItem.address,
                                                                                                              maxLines: 1,
                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                    font: GoogleFonts.inter(
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                    letterSpacing: 0.0,
                                                                                                                    fontWeight: FontWeight.w300,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.tag,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            if (gospelLeadsItem.subProgrammeName != null && gospelLeadsItem.subProgrammeName != '')
                                                                                                              Text(
                                                                                                                gospelLeadsItem.subProgrammeName,
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            if (gospelLeadsItem.subProgrammeName == null || gospelLeadsItem.subProgrammeName == '')
                                                                                                              Text(
                                                                                                                gospelLeadsItem.programmeName,
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.phone,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Text(
                                                                                                              gospelLeadsItem.phoneNumber,
                                                                                                              maxLines: 1,
                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                    font: GoogleFonts.inter(
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                    letterSpacing: 0.0,
                                                                                                                    fontWeight: FontWeight.w300,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                      ].divide(SizedBox(height: 5)),
                                                                                                    ),
                                                                                                  ),
                                                                                                ].divide(SizedBox(width: 8)),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                    StyledDivider(
                                                                                      height: 2,
                                                                                      thickness: 1,
                                                                                      indent: 12,
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      lineStyle: DividerLineStyle.dashed,
                                                                                    ),
                                                                                    Align(
                                                                                      alignment: AlignmentDirectional(0, 0.98),
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(5, 6, 6, 8),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                                                          children: [
                                                                                            if (gospelLeadsItem.assignedMemebrId == null || gospelLeadsItem.assignedMemebrId == '')
                                                                                              InkWell(
                                                                                                splashColor: Colors.transparent,
                                                                                                focusColor: Colors.transparent,
                                                                                                hoverColor: Colors.transparent,
                                                                                                highlightColor: Colors.transparent,
                                                                                                onTap: () async {
                                                                                                  await showModalBottomSheet(
                                                                                                    isScrollControlled: true,
                                                                                                    backgroundColor: Colors.transparent,
                                                                                                    useSafeArea: true,
                                                                                                    context: context,
                                                                                                    builder: (context) {
                                                                                                      return GestureDetector(
                                                                                                        onTap: () {
                                                                                                          FocusScope.of(context).unfocus();
                                                                                                          FocusManager.instance.primaryFocus?.unfocus();
                                                                                                        },
                                                                                                        child: Padding(
                                                                                                          padding: MediaQuery.viewInsetsOf(context),
                                                                                                          child: Container(
                                                                                                            height: MediaQuery.sizeOf(context).height * 0.8,
                                                                                                            child: AssignChurchMemberWidget(
                                                                                                              gospelLeadID: gospelLeadsItem.id,
                                                                                                              churchID: gospelLeadsItem.churchId,
                                                                                                              fName: gospelLeadsItem.firstName,
                                                                                                              mName: gospelLeadsItem.middleName,
                                                                                                              lName: gospelLeadsItem.lastName,
                                                                                                              photo: gospelLeadsItem.photo,
                                                                                                            ),
                                                                                                          ),
                                                                                                        ),
                                                                                                      );
                                                                                                    },
                                                                                                  ).then((value) => safeSetState(() {}));
                                                                                                },
                                                                                                child: Container(
                                                                                                  decoration: BoxDecoration(
                                                                                                    borderRadius: BorderRadius.circular(4),
                                                                                                    border: Border.all(
                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    ),
                                                                                                  ),
                                                                                                  child: Padding(
                                                                                                    padding: EdgeInsets.all(4),
                                                                                                    child: Text(
                                                                                                      FFLocalizations.of(context).getText(
                                                                                                        'gorlkx6w' /* Assign church member */,
                                                                                                      ),
                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                            font: GoogleFonts.inter(
                                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                            letterSpacing: 0.0,
                                                                                                            fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                          ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            if (gospelLeadsItem.assignedMemebrId != null && gospelLeadsItem.assignedMemebrId != '')
                                                                                              Column(
                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Text(
                                                                                                    FFLocalizations.of(context).getText(
                                                                                                      'pmot7uoh' /* Assigned to: */,
                                                                                                    ),
                                                                                                    textAlign: TextAlign.end,
                                                                                                    maxLines: 2,
                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                          font: GoogleFonts.inter(
                                                                                                            fontWeight: FontWeight.w300,
                                                                                                            fontStyle: FontStyle.italic,
                                                                                                          ),
                                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                                          letterSpacing: 0.0,
                                                                                                          fontWeight: FontWeight.w300,
                                                                                                          fontStyle: FontStyle.italic,
                                                                                                        ),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Text(
                                                                                                        gospelLeadsItem.assignedPersonName,
                                                                                                        textAlign: TextAlign.end,
                                                                                                        maxLines: 2,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                      if (gospelLeadsItem.assignedPersonIsSeniorPastor == true)
                                                                                                        Icon(
                                                                                                          Icons.verified_user,
                                                                                                          color: FlutterFlowTheme.of(context).primary,
                                                                                                          size: 14,
                                                                                                        ),
                                                                                                      if (gospelLeadsItem.assignedPersonIsVerified == true)
                                                                                                        Icon(
                                                                                                          Icons.verified_sharp,
                                                                                                          color: FlutterFlowTheme.of(context).primary,
                                                                                                          size: 14,
                                                                                                        ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            if (gospelLeadsItem.assignedMemebrId != null && gospelLeadsItem.assignedMemebrId != '')
                                                                                              Container(
                                                                                                width: 37,
                                                                                                height: 37,
                                                                                                clipBehavior: Clip.antiAlias,
                                                                                                decoration: BoxDecoration(
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Image.network(
                                                                                                  valueOrDefault<String>(
                                                                                                    gospelLeadsItem.assignedPersonPhoto,
                                                                                                    'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                                  ),
                                                                                                  fit: BoxFit.cover,
                                                                                                ),
                                                                                              ),
                                                                                          ].divide(SizedBox(width: 5)),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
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
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  );
                                                } else if (((FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.churchMember ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList()
                                                            .isNotEmpty) ==
                                                        false) &&
                                                    (_model.gospelLeadLoaded ==
                                                        true)) {
                                                  return Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(0,
                                                                    120, 0, 0),
                                                        child: wrapWithModel(
                                                          model: _model
                                                              .emptyStateDynamicModel2,
                                                          updateCallback: () =>
                                                              safeSetState(
                                                                  () {}),
                                                          child:
                                                              EmptyStateDynamicWidget(
                                                            icon: Icon(
                                                              Icons.groups,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .offblack,
                                                              size: 48,
                                                            ),
                                                            title: 'No Leads',
                                                            body:
                                                                'It seems that there is no gospel lead yet',
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                } else {
                                                  return wrapWithModel(
                                                    model: _model
                                                        .gospelLeadsShimmeringModel2,
                                                    updateCallback: () =>
                                                        safeSetState(() {}),
                                                    child:
                                                        GospelLeadsShimmeringWidget(),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 2)),
                                    ),
                                  );
                                }
                              },
                            ),
                            Builder(
                              builder: (context) {
                                if (_model.filterisOn == true) {
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 8, 0, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  16, 0, 16, 12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                      'rz0r94so' /* Total leads */,
                                                    ),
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
                                                            fontStyle: FontStyle
                                                                .italic,
                                                          ),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .offblack,
                                                          fontSize: 16,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                                  ),
                                                  Text(
                                                    valueOrDefault<String>(
                                                      _model.filteredUser
                                                          ?.where((e) =>
                                                              (e.churchId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .currentChurchId) &&
                                                              (e.assignedMemebrId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .id))
                                                          .toList()
                                                          ?.length
                                                          ?.toString(),
                                                      '0',
                                                    ),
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
                                                              .offblack,
                                                          fontSize: 16,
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
                                                ].divide(SizedBox(width: 9)),
                                              ),
                                              FlutterFlowIconButton(
                                                borderColor: Colors.transparent,
                                                borderRadius: 20,
                                                buttonSize: 40,
                                                fillColor:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                icon: Icon(
                                                  Icons.restore,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .info,
                                                  size: 24,
                                                ),
                                                onPressed: () async {
                                                  safeSetState(() {
                                                    _model
                                                        .programmesValueController
                                                        ?.reset();
                                                    _model.programmesValue =
                                                        null;
                                                    _model
                                                        .subProgrammesValueController
                                                        ?.reset();
                                                    _model.subProgrammesValue =
                                                        null;
                                                    _model
                                                        .commitmentStausIDValueController
                                                        ?.reset();
                                                    _model.commitmentStausIDValue =
                                                        null;
                                                  });
                                                  safeSetState(() {
                                                    _model.textController
                                                        ?.clear();
                                                  });
                                                  _model.programmeId = null;
                                                  _model.commitmentStatusId =
                                                      null;
                                                  _model.startDate = null;
                                                  _model.endDate = null;
                                                  _model.subProgrammeId = null;
                                                  _model.showFilterButton =
                                                      null;
                                                  _model.filterisOn = null;
                                                  safeSetState(() {});
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(16, 0, 16, 0),
                                              child: Builder(
                                                builder: (context) {
                                                  final gospelLeadsFiltered = _model
                                                          .filteredUser
                                                          ?.where((e) =>
                                                              (e.churchId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .currentChurchId) &&
                                                              (e.assignedMemebrId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .id))
                                                          .toList()
                                                          ?.toList() ??
                                                      [];
                                                  if (gospelLeadsFiltered
                                                      .isEmpty) {
                                                    return EmptyStateDynamicWidget(
                                                      icon: Icon(
                                                        Icons.groups_2_rounded,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .offblack,
                                                        size: 48,
                                                      ),
                                                      title:
                                                          'Empty Filtered results',
                                                      body:
                                                          'It seems that, there is no data matching given filters',
                                                    );
                                                  }

                                                  return ListView.separated(
                                                    padding: EdgeInsets.zero,
                                                    shrinkWrap: true,
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    itemCount:
                                                        gospelLeadsFiltered
                                                            .length,
                                                    separatorBuilder: (_, __) =>
                                                        SizedBox(height: 14),
                                                    itemBuilder: (context,
                                                        gospelLeadsFilteredIndex) {
                                                      final gospelLeadsFilteredItem =
                                                          gospelLeadsFiltered[
                                                              gospelLeadsFilteredIndex];
                                                      return Visibility(
                                                        visible: functions.searchItems(
                                                            gospelLeadsFilteredItem
                                                                .firstName,
                                                            _model
                                                                .textController
                                                                .text),
                                                        child: InkWell(
                                                          splashColor: Colors
                                                              .transparent,
                                                          focusColor: Colors
                                                              .transparent,
                                                          hoverColor: Colors
                                                              .transparent,
                                                          highlightColor: Colors
                                                              .transparent,
                                                          onTap: () async {
                                                            context.pushNamed(
                                                              OutReachLeadWidget
                                                                  .routeName,
                                                              queryParameters: {
                                                                'gospelLeadID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .id,
                                                                  ParamType.int,
                                                                ),
                                                                'fName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .firstName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'gender':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .gender,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'ageGroup':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .groupName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'maritalStatus':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .maritalStatus,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'occupations':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .occupation,
                                                                  ParamType
                                                                      .String,
                                                                  isList: true,
                                                                ),
                                                                'date':
                                                                    serializeParam(
                                                                  functions.txtToTimestampp(
                                                                      gospelLeadsFilteredItem
                                                                          .createdAt),
                                                                  ParamType
                                                                      .DateTime,
                                                                ),
                                                                'address':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .address,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'outreachProgremme':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'outreachSubProgramme':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .subProgrammeName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'commitmentStatus':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .commitmentStatusName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'photo':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .photo,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'phoneNumber':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .phoneNumber,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'age':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .age,
                                                                  ParamType.int,
                                                                ),
                                                                'email':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .email,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'otherDescription':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .otherDescriptions,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'commitmentColor':
                                                                    serializeParam(
                                                                  () {
                                                                    if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        3) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        6) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        7) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        8) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .error;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        9) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .error;
                                                                    } else if (gospelLeadsFilteredItem
                                                                            .commitmentStatusId ==
                                                                        10) {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .success;
                                                                    } else {
                                                                      return FlutterFlowTheme.of(
                                                                              context)
                                                                          .offblack;
                                                                    }
                                                                  }(),
                                                                  ParamType
                                                                      .Color,
                                                                ),
                                                                'mName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .middleName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'lastName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .lastName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'programmeID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeId,
                                                                  ParamType.int,
                                                                ),
                                                                'subProgrammeID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .subProgrammeId,
                                                                  ParamType.int,
                                                                ),
                                                                'ageGroupID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .ageGroupId,
                                                                  ParamType.int,
                                                                ),
                                                                'maritalStatusID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .maritalStatusId,
                                                                  ParamType.int,
                                                                ),
                                                                'commmitmentStatusID':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .commitmentStatusId,
                                                                  ParamType.int,
                                                                ),
                                                                'categoryName':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .programmeCategoryName,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                                'memberEnteredData':
                                                                    serializeParam(
                                                                  gospelLeadsFilteredItem
                                                                      .churchMember,
                                                                  ParamType
                                                                      .String,
                                                                ),
                                                              }.withoutNulls,
                                                            );
                                                          },
                                                          child: Container(
                                                            width: 100,
                                                            height: 170,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .only(
                                                                topLeft: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        8),
                                                              ),
                                                            ),
                                                            child: Stack(
                                                              children: [
                                                                Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Container(
                                                                            width:
                                                                                112,
                                                                            height:
                                                                                128,
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                              borderRadius: BorderRadius.only(
                                                                                topLeft: Radius.circular(8),
                                                                                bottomLeft: Radius.circular(8),
                                                                              ),
                                                                            ),
                                                                            child:
                                                                                InkWell(
                                                                              splashColor: Colors.transparent,
                                                                              focusColor: Colors.transparent,
                                                                              hoverColor: Colors.transparent,
                                                                              highlightColor: Colors.transparent,
                                                                              onTap: () async {
                                                                                await Navigator.push(
                                                                                  context,
                                                                                  PageTransition(
                                                                                    type: PageTransitionType.fade,
                                                                                    child: FlutterFlowExpandedImageView(
                                                                                      image: Image.network(
                                                                                        valueOrDefault<String>(
                                                                                          gospelLeadsFilteredItem.photo,
                                                                                          'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                        ),
                                                                                        fit: BoxFit.contain,
                                                                                      ),
                                                                                      allowRotation: false,
                                                                                      tag: valueOrDefault<String>(
                                                                                        gospelLeadsFilteredItem.photo,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsFilteredIndex',
                                                                                      ),
                                                                                      useHeroAnimation: true,
                                                                                    ),
                                                                                  ),
                                                                                );
                                                                              },
                                                                              child: Hero(
                                                                                tag: valueOrDefault<String>(
                                                                                  gospelLeadsFilteredItem.photo,
                                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsFilteredIndex',
                                                                                ),
                                                                                transitionOnUserGestures: true,
                                                                                child: ClipRRect(
                                                                                  borderRadius: BorderRadius.only(
                                                                                    topLeft: Radius.circular(8),
                                                                                    bottomLeft: Radius.circular(8),
                                                                                  ),
                                                                                  child: Image.network(
                                                                                    valueOrDefault<String>(
                                                                                      gospelLeadsFilteredItem.photo,
                                                                                      'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                    ),
                                                                                    width: 318,
                                                                                    height: double.infinity,
                                                                                    fit: BoxFit.cover,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          Stack(
                                                                        children: [
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: [
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  children: [
                                                                                    Text(
                                                                                      dateTimeFormat(
                                                                                        "relative",
                                                                                        functions.txtToTimestampp(gospelLeadsFilteredItem.createdAt),
                                                                                        locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                      ),
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            font: GoogleFonts.inter(
                                                                                              fontWeight: FontWeight.normal,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                            color: FlutterFlowTheme.of(context).lebelText,
                                                                                            letterSpacing: 0.0,
                                                                                            fontWeight: FontWeight.normal,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                    ),
                                                                                    Container(
                                                                                      decoration: BoxDecoration(
                                                                                        color: () {
                                                                                          if (gospelLeadsFilteredItem.commitmentStatusId == 3) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 6) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 7) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 8) {
                                                                                            return FlutterFlowTheme.of(context).error;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 9) {
                                                                                            return FlutterFlowTheme.of(context).error;
                                                                                          } else if (gospelLeadsFilteredItem.commitmentStatusId == 10) {
                                                                                            return FlutterFlowTheme.of(context).success;
                                                                                          } else {
                                                                                            return FlutterFlowTheme.of(context).primary;
                                                                                          }
                                                                                        }(),
                                                                                        borderRadius: BorderRadius.only(
                                                                                          bottomLeft: Radius.circular(8),
                                                                                        ),
                                                                                      ),
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(3, 3, 6, 3),
                                                                                        child: Text(
                                                                                          gospelLeadsFilteredItem.commitmentStatusName,
                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                font: GoogleFonts.inter(
                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                  fontStyle: FontStyle.italic,
                                                                                                ),
                                                                                                color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                letterSpacing: 0.0,
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FontStyle.italic,
                                                                                              ),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Expanded(
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Column(
                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.person_sharp,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Expanded(
                                                                                                        child: Text(
                                                                                                          '${gospelLeadsFilteredItem.firstName} ${gospelLeadsFilteredItem.lastName}',
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).headlineSmall.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FontWeight.w300,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                ),
                                                                                                                fontSize: 14,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.location_on_outlined,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Text(
                                                                                                        gospelLeadsFilteredItem.address,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.tag,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      if (gospelLeadsFilteredItem.subProgrammeName != null && gospelLeadsFilteredItem.subProgrammeName != '')
                                                                                                        Text(
                                                                                                          gospelLeadsFilteredItem.subProgrammeName,
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FontWeight.w300,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      if (gospelLeadsFilteredItem.subProgrammeName == null || gospelLeadsFilteredItem.subProgrammeName == '')
                                                                                                        Text(
                                                                                                          gospelLeadsFilteredItem.programmeName,
                                                                                                          maxLines: 1,
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Icon(
                                                                                                        Icons.phone,
                                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                                        size: 18,
                                                                                                      ),
                                                                                                      Text(
                                                                                                        gospelLeadsFilteredItem.phoneNumber,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                  ),
                                                                                                ].divide(SizedBox(height: 5)),
                                                                                              ),
                                                                                            ),
                                                                                          ].divide(SizedBox(width: 8)),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              StyledDivider(
                                                                                height: 2,
                                                                                thickness: 1,
                                                                                indent: 12,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                lineStyle: DividerLineStyle.dashed,
                                                                              ),
                                                                              Align(
                                                                                alignment: AlignmentDirectional(0, 0.98),
                                                                                child: Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(5, 6, 6, 8),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                                                    children: [
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId == null || gospelLeadsFilteredItem.assignedMemebrId == '')
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            await showModalBottomSheet(
                                                                                              isScrollControlled: true,
                                                                                              backgroundColor: Colors.transparent,
                                                                                              useSafeArea: true,
                                                                                              context: context,
                                                                                              builder: (context) {
                                                                                                return GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(context).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Padding(
                                                                                                    padding: MediaQuery.viewInsetsOf(context),
                                                                                                    child: Container(
                                                                                                      height: MediaQuery.sizeOf(context).height * 0.8,
                                                                                                      child: AssignChurchMemberWidget(
                                                                                                        gospelLeadID: gospelLeadsFilteredItem.id,
                                                                                                        churchID: gospelLeadsFilteredItem.churchId,
                                                                                                        fName: gospelLeadsFilteredItem.firstName,
                                                                                                        mName: gospelLeadsFilteredItem.middleName,
                                                                                                        lName: gospelLeadsFilteredItem.lastName,
                                                                                                        photo: gospelLeadsFilteredItem.photo,
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                );
                                                                                              },
                                                                                            ).then((value) => safeSetState(() {}));
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                              border: Border.all(
                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                              ),
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(4),
                                                                                              child: Text(
                                                                                                FFLocalizations.of(context).getText(
                                                                                                  'jb32gis4' /* Assign church member */,
                                                                                                ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId != null && gospelLeadsFilteredItem.assignedMemebrId != '')
                                                                                        Column(
                                                                                          mainAxisSize: MainAxisSize.min,
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Text(
                                                                                              FFLocalizations.of(context).getText(
                                                                                                '2u9wwq1p' /* Assigned to: */,
                                                                                              ),
                                                                                              textAlign: TextAlign.end,
                                                                                              maxLines: 2,
                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                    font: GoogleFonts.inter(
                                                                                                      fontWeight: FontWeight.w300,
                                                                                                      fontStyle: FontStyle.italic,
                                                                                                    ),
                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    letterSpacing: 0.0,
                                                                                                    fontWeight: FontWeight.w300,
                                                                                                    fontStyle: FontStyle.italic,
                                                                                                  ),
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                Text(
                                                                                                  gospelLeadsFilteredItem.assignedPersonName,
                                                                                                  textAlign: TextAlign.end,
                                                                                                  maxLines: 2,
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.w300,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.w300,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                                if (gospelLeadsFilteredItem.assignedPersonIsSeniorPastor == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 14,
                                                                                                  ),
                                                                                                if (gospelLeadsFilteredItem.assignedPersonIsVerified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 14,
                                                                                                  ),
                                                                                              ],
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      if (gospelLeadsFilteredItem.assignedMemebrId != null && gospelLeadsFilteredItem.assignedMemebrId != '')
                                                                                        Container(
                                                                                          width: 37,
                                                                                          height: 37,
                                                                                          clipBehavior: Clip.antiAlias,
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Image.network(
                                                                                            valueOrDefault<String>(
                                                                                              gospelLeadsFilteredItem.assignedPersonPhoto,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                            ),
                                                                                            fit: BoxFit.cover,
                                                                                          ),
                                                                                        ),
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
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
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 2)),
                                    ),
                                  );
                                } else {
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 8, 0, 0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        if (((FFAppState()
                                                    .gospelLeads
                                                    .where((e) =>
                                                        (e.churchId ==
                                                            FFAppState()
                                                                .authUser
                                                                .currentChurchId) &&
                                                        (e.assignedMemebrId ==
                                                            FFAppState()
                                                                .authUser
                                                                .id))
                                                    .toList()
                                                    .isNotEmpty) ==
                                                true) &&
                                            (_model.gospelLeadLoaded == true))
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    16, 0, 16, 12),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      FFLocalizations.of(
                                                              context)
                                                          .getText(
                                                        'v9d1u675' /* Total leads: */,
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
                                                                    .offblack,
                                                                fontSize: 16,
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
                                                    Text(
                                                      valueOrDefault<String>(
                                                        FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.assignedMemebrId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList()
                                                            .length
                                                            .toString(),
                                                        '0',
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
                                                                    .offblack,
                                                                fontSize: 16,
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
                                                  ].divide(SizedBox(width: 9)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Builder(
                                              builder: (context) {
                                                if (((FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.assignedMemebrId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList()
                                                            .isNotEmpty) ==
                                                        true) &&
                                                    (_model.gospelLeadLoaded ==
                                                        true)) {
                                                  return Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 0, 16, 0),
                                                    child: Builder(
                                                      builder: (context) {
                                                        final gospelLeads = FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.assignedMemebrId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList();

                                                        return ListView
                                                            .separated(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          shrinkWrap: true,
                                                          scrollDirection:
                                                              Axis.vertical,
                                                          itemCount: gospelLeads
                                                              .length,
                                                          separatorBuilder: (_,
                                                                  __) =>
                                                              SizedBox(
                                                                  height: 14),
                                                          itemBuilder: (context,
                                                              gospelLeadsIndex) {
                                                            final gospelLeadsItem =
                                                                gospelLeads[
                                                                    gospelLeadsIndex];
                                                            return Visibility(
                                                              visible: functions.searchItems(
                                                                  gospelLeadsItem
                                                                      .firstName,
                                                                  _model
                                                                      .textController
                                                                      .text),
                                                              child: InkWell(
                                                                splashColor: Colors
                                                                    .transparent,
                                                                focusColor: Colors
                                                                    .transparent,
                                                                hoverColor: Colors
                                                                    .transparent,
                                                                highlightColor:
                                                                    Colors
                                                                        .transparent,
                                                                onTap:
                                                                    () async {
                                                                  context
                                                                      .pushNamed(
                                                                    OutReachLeadWidget
                                                                        .routeName,
                                                                    queryParameters:
                                                                        {
                                                                      'gospelLeadID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .id,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'fName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .firstName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'gender':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .gender,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'ageGroup':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .groupName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'maritalStatus':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .maritalStatus,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'occupations':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .occupation,
                                                                        ParamType
                                                                            .String,
                                                                        isList:
                                                                            true,
                                                                      ),
                                                                      'date':
                                                                          serializeParam(
                                                                        functions
                                                                            .txtToTimestampp(gospelLeadsItem.createdAt),
                                                                        ParamType
                                                                            .DateTime,
                                                                      ),
                                                                      'address':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .address,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'outreachProgremme':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'outreachSubProgramme':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .subProgrammeName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'commitmentStatus':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .commitmentStatusName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'photo':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .photo,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'phoneNumber':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .phoneNumber,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'age':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .age,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'email':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .email,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'otherDescription':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .otherDescriptions,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'commitmentColor':
                                                                          serializeParam(
                                                                        () {
                                                                          if (gospelLeadsItem.commitmentStatusId ==
                                                                              3) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              6) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              7) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              8) {
                                                                            return FlutterFlowTheme.of(context).error;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              9) {
                                                                            return FlutterFlowTheme.of(context).error;
                                                                          } else if (gospelLeadsItem.commitmentStatusId ==
                                                                              10) {
                                                                            return FlutterFlowTheme.of(context).success;
                                                                          } else {
                                                                            return FlutterFlowTheme.of(context).offblack;
                                                                          }
                                                                        }(),
                                                                        ParamType
                                                                            .Color,
                                                                      ),
                                                                      'mName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .middleName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'lastName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .lastName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'programmeID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'subProgrammeID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .subProgrammeId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'ageGroupID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .ageGroupId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'maritalStatusID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .maritalStatusId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'commmitmentStatusID':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .commitmentStatusId,
                                                                        ParamType
                                                                            .int,
                                                                      ),
                                                                      'categoryName':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .programmeCategoryName,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                      'memberEnteredData':
                                                                          serializeParam(
                                                                        gospelLeadsItem
                                                                            .churchMember,
                                                                        ParamType
                                                                            .String,
                                                                      ),
                                                                    }.withoutNulls,
                                                                  );
                                                                },
                                                                child:
                                                                    Container(
                                                                  width: 100,
                                                                  height: 169,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .only(
                                                                      topLeft: Radius
                                                                          .circular(
                                                                              8),
                                                                      bottomLeft:
                                                                          Radius.circular(
                                                                              8),
                                                                    ),
                                                                  ),
                                                                  child: Stack(
                                                                    children: [
                                                                      Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Container(
                                                                                  width: 112,
                                                                                  height: 128,
                                                                                  decoration: BoxDecoration(
                                                                                    color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                    borderRadius: BorderRadius.only(
                                                                                      topLeft: Radius.circular(8),
                                                                                      bottomLeft: Radius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  child: InkWell(
                                                                                    splashColor: Colors.transparent,
                                                                                    focusColor: Colors.transparent,
                                                                                    hoverColor: Colors.transparent,
                                                                                    highlightColor: Colors.transparent,
                                                                                    onTap: () async {
                                                                                      await Navigator.push(
                                                                                        context,
                                                                                        PageTransition(
                                                                                          type: PageTransitionType.fade,
                                                                                          child: FlutterFlowExpandedImageView(
                                                                                            image: Image.network(
                                                                                              valueOrDefault<String>(
                                                                                                gospelLeadsItem.photo,
                                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              fit: BoxFit.contain,
                                                                                            ),
                                                                                            allowRotation: false,
                                                                                            tag: valueOrDefault<String>(
                                                                                              gospelLeadsItem.photo,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsIndex',
                                                                                            ),
                                                                                            useHeroAnimation: true,
                                                                                          ),
                                                                                        ),
                                                                                      );
                                                                                    },
                                                                                    child: Hero(
                                                                                      tag: valueOrDefault<String>(
                                                                                        gospelLeadsItem.photo,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png' + '$gospelLeadsIndex',
                                                                                      ),
                                                                                      transitionOnUserGestures: true,
                                                                                      child: ClipRRect(
                                                                                        borderRadius: BorderRadius.only(
                                                                                          topLeft: Radius.circular(8),
                                                                                          bottomLeft: Radius.circular(8),
                                                                                        ),
                                                                                        child: Image.network(
                                                                                          valueOrDefault<String>(
                                                                                            gospelLeadsItem.photo,
                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                          ),
                                                                                          width: 318,
                                                                                          height: double.infinity,
                                                                                          fit: BoxFit.cover,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Stack(
                                                                              children: [
                                                                                Column(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                        children: [
                                                                                          Text(
                                                                                            dateTimeFormat(
                                                                                              "relative",
                                                                                              functions.txtToTimestampp(gospelLeadsItem.createdAt),
                                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                            ),
                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FontWeight.normal,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FontWeight.normal,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                ),
                                                                                          ),
                                                                                          Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: () {
                                                                                                if (gospelLeadsItem.commitmentStatusId == 3) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 6) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 7) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 8) {
                                                                                                  return FlutterFlowTheme.of(context).error;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 9) {
                                                                                                  return FlutterFlowTheme.of(context).error;
                                                                                                } else if (gospelLeadsItem.commitmentStatusId == 10) {
                                                                                                  return FlutterFlowTheme.of(context).success;
                                                                                                } else {
                                                                                                  return FlutterFlowTheme.of(context).primary;
                                                                                                }
                                                                                              }(),
                                                                                              borderRadius: BorderRadius.only(
                                                                                                bottomLeft: Radius.circular(8),
                                                                                              ),
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(3, 3, 6, 3),
                                                                                              child: Text(
                                                                                                gospelLeadsItem.commitmentStatusName,
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                        fontStyle: FontStyle.italic,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                      fontStyle: FontStyle.italic,
                                                                                                    ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        children: [
                                                                                          Expanded(
                                                                                            child: Padding(
                                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Column(
                                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                      children: [
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.person_sharp,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Expanded(
                                                                                                              child: Text(
                                                                                                                '${gospelLeadsItem.firstName} ${gospelLeadsItem.lastName}',
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).headlineSmall.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                      ),
                                                                                                                      fontSize: 14,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).headlineSmall.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.location_on_outlined,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Text(
                                                                                                              gospelLeadsItem.address,
                                                                                                              maxLines: 1,
                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                    font: GoogleFonts.inter(
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                    letterSpacing: 0.0,
                                                                                                                    fontWeight: FontWeight.w300,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.tag,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            if (gospelLeadsItem.subProgrammeName != null && gospelLeadsItem.subProgrammeName != '')
                                                                                                              Text(
                                                                                                                gospelLeadsItem.subProgrammeName,
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                            if (gospelLeadsItem.subProgrammeName == null || gospelLeadsItem.subProgrammeName == '')
                                                                                                              Text(
                                                                                                                gospelLeadsItem.programmeName,
                                                                                                                maxLines: 1,
                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                      font: GoogleFonts.inter(
                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                      letterSpacing: 0.0,
                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                              ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                        Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.phone,
                                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                                              size: 18,
                                                                                                            ),
                                                                                                            Text(
                                                                                                              gospelLeadsItem.phoneNumber,
                                                                                                              maxLines: 1,
                                                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                    font: GoogleFonts.inter(
                                                                                                                      fontWeight: FontWeight.w300,
                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                    ),
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                    letterSpacing: 0.0,
                                                                                                                    fontWeight: FontWeight.w300,
                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                  ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                      ].divide(SizedBox(height: 5)),
                                                                                                    ),
                                                                                                  ),
                                                                                                ].divide(SizedBox(width: 8)),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                    StyledDivider(
                                                                                      height: 2,
                                                                                      thickness: 1,
                                                                                      indent: 12,
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      lineStyle: DividerLineStyle.dashed,
                                                                                    ),
                                                                                    Align(
                                                                                      alignment: AlignmentDirectional(0, 0.98),
                                                                                      child: Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(5, 6, 6, 8),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                                                          children: [
                                                                                            if (gospelLeadsItem.assignedMemebrId == null || gospelLeadsItem.assignedMemebrId == '')
                                                                                              InkWell(
                                                                                                splashColor: Colors.transparent,
                                                                                                focusColor: Colors.transparent,
                                                                                                hoverColor: Colors.transparent,
                                                                                                highlightColor: Colors.transparent,
                                                                                                onTap: () async {
                                                                                                  await showModalBottomSheet(
                                                                                                    isScrollControlled: true,
                                                                                                    backgroundColor: Colors.transparent,
                                                                                                    useSafeArea: true,
                                                                                                    context: context,
                                                                                                    builder: (context) {
                                                                                                      return GestureDetector(
                                                                                                        onTap: () {
                                                                                                          FocusScope.of(context).unfocus();
                                                                                                          FocusManager.instance.primaryFocus?.unfocus();
                                                                                                        },
                                                                                                        child: Padding(
                                                                                                          padding: MediaQuery.viewInsetsOf(context),
                                                                                                          child: Container(
                                                                                                            height: MediaQuery.sizeOf(context).height * 0.8,
                                                                                                            child: AssignChurchMemberWidget(
                                                                                                              gospelLeadID: gospelLeadsItem.id,
                                                                                                              churchID: gospelLeadsItem.churchId,
                                                                                                              fName: gospelLeadsItem.firstName,
                                                                                                              mName: gospelLeadsItem.middleName,
                                                                                                              lName: gospelLeadsItem.lastName,
                                                                                                              photo: gospelLeadsItem.photo,
                                                                                                            ),
                                                                                                          ),
                                                                                                        ),
                                                                                                      );
                                                                                                    },
                                                                                                  ).then((value) => safeSetState(() {}));
                                                                                                },
                                                                                                child: Container(
                                                                                                  decoration: BoxDecoration(
                                                                                                    borderRadius: BorderRadius.circular(4),
                                                                                                    border: Border.all(
                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    ),
                                                                                                  ),
                                                                                                  child: Padding(
                                                                                                    padding: EdgeInsets.all(4),
                                                                                                    child: Text(
                                                                                                      FFLocalizations.of(context).getText(
                                                                                                        'w1w7x8eu' /* Assign church member */,
                                                                                                      ),
                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                            font: GoogleFonts.inter(
                                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                            letterSpacing: 0.0,
                                                                                                            fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                          ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            if (gospelLeadsItem.assignedMemebrId != null && gospelLeadsItem.assignedMemebrId != '')
                                                                                              Column(
                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Text(
                                                                                                    FFLocalizations.of(context).getText(
                                                                                                      'p0s3wkls' /* Assigned to: */,
                                                                                                    ),
                                                                                                    textAlign: TextAlign.end,
                                                                                                    maxLines: 2,
                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                          font: GoogleFonts.inter(
                                                                                                            fontWeight: FontWeight.w300,
                                                                                                            fontStyle: FontStyle.italic,
                                                                                                          ),
                                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                                          letterSpacing: 0.0,
                                                                                                          fontWeight: FontWeight.w300,
                                                                                                          fontStyle: FontStyle.italic,
                                                                                                        ),
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Text(
                                                                                                        gospelLeadsItem.assignedPersonName,
                                                                                                        textAlign: TextAlign.end,
                                                                                                        maxLines: 2,
                                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                              font: GoogleFonts.inter(
                                                                                                                fontWeight: FontWeight.w300,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                      if (gospelLeadsItem.assignedPersonIsSeniorPastor == true)
                                                                                                        Icon(
                                                                                                          Icons.verified_user,
                                                                                                          color: FlutterFlowTheme.of(context).primary,
                                                                                                          size: 14,
                                                                                                        ),
                                                                                                      if (gospelLeadsItem.assignedPersonIsVerified == true)
                                                                                                        Icon(
                                                                                                          Icons.verified_sharp,
                                                                                                          color: FlutterFlowTheme.of(context).primary,
                                                                                                          size: 14,
                                                                                                        ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            if (gospelLeadsItem.assignedMemebrId != null && gospelLeadsItem.assignedMemebrId != '')
                                                                                              Container(
                                                                                                width: 37,
                                                                                                height: 37,
                                                                                                clipBehavior: Clip.antiAlias,
                                                                                                decoration: BoxDecoration(
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Image.network(
                                                                                                  valueOrDefault<String>(
                                                                                                    gospelLeadsItem.assignedPersonPhoto,
                                                                                                    'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                                  ),
                                                                                                  fit: BoxFit.cover,
                                                                                                ),
                                                                                              ),
                                                                                          ].divide(SizedBox(width: 5)),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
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
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  );
                                                } else if (((FFAppState()
                                                            .gospelLeads
                                                            .where((e) =>
                                                                (e.churchId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .currentChurchId) &&
                                                                (e.assignedMemebrId ==
                                                                    FFAppState()
                                                                        .authUser
                                                                        .id))
                                                            .toList()
                                                            .isNotEmpty) ==
                                                        false) &&
                                                    (_model.gospelLeadLoaded ==
                                                        true)) {
                                                  return Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(0,
                                                                    120, 0, 0),
                                                        child: wrapWithModel(
                                                          model: _model
                                                              .emptyStateDynamicModel3,
                                                          updateCallback: () =>
                                                              safeSetState(
                                                                  () {}),
                                                          child:
                                                              EmptyStateDynamicWidget(
                                                            icon: Icon(
                                                              Icons.groups,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .offblack,
                                                              size: 48,
                                                            ),
                                                            title: 'No Leads',
                                                            body:
                                                                'It seems that there is no gospel lead yet',
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                } else {
                                                  return wrapWithModel(
                                                    model: _model
                                                        .gospelLeadsShimmeringModel3,
                                                    updateCallback: () =>
                                                        safeSetState(() {}),
                                                    child:
                                                        GospelLeadsShimmeringWidget(),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 2)),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional(0, 0.86),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(0),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 2,
                                sigmaY: 2,
                              ),
                              child: Container(
                                width: double.infinity,
                                height: 70,
                                decoration: BoxDecoration(
                                  color:
                                      FlutterFlowTheme.of(context).transparent2,
                                ),
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      14, 0, 0, 0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      if (_model.showFilterButton == true)
                                        Container(
                                          width: 71,
                                          height: 100,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.rectangle,
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(4),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                InkWell(
                                                  splashColor:
                                                      Colors.transparent,
                                                  focusColor:
                                                      Colors.transparent,
                                                  hoverColor:
                                                      Colors.transparent,
                                                  highlightColor:
                                                      Colors.transparent,
                                                  onTap: () async {
                                                    _model.filteredUser =
                                                        await actions
                                                            .getfilteredGospelLeads(
                                                      FFAppState()
                                                          .gospelLeads
                                                          .where((e) =>
                                                              e.churchId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId)
                                                          .toList(),
                                                      _model.churchId,
                                                      functions.stringToInt(
                                                          _model
                                                              .programmesValue),
                                                      functions.stringToInt(_model
                                                          .subProgrammesValue),
                                                      functions.stringToInt(_model
                                                          .commitmentStausIDValue),
                                                      _model.ageGroupId,
                                                      _model.maritalStatusId,
                                                      _model.genderId,
                                                      _model.programmeCategory,
                                                      _model.startDate,
                                                      _model.endDate,
                                                      _model.stateid,
                                                    );
                                                    _model.filterisOn = true;
                                                    safeSetState(() {});
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Updated',
                                                          style: TextStyle(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .success,
                                                          ),
                                                        ),
                                                        duration: Duration(
                                                            milliseconds: 4000),
                                                        backgroundColor:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primaryBackground,
                                                      ),
                                                    );

                                                    safeSetState(() {});
                                                  },
                                                  child: Container(
                                                    width: 100,
                                                    height: 52,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      border: Border.all(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .lebelText,
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              'ubrflnle' /* Filter */,
                                                            ),
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .bodyMedium
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .normal,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontStyle,
                                                                  ),
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .offblack,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontStyle,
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
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  8, 0, 0, 0),
                                          child: Container(
                                            decoration: BoxDecoration(),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(0, 6, 0, 6),
                                              child: SingleChildScrollView(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Container(
                                                        width: 170,
                                                        height: 52,
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          border: Border.all(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .lebelText,
                                                          ),
                                                        ),
                                                        child: FutureBuilder<
                                                            List<
                                                                EvangelismProgrammesRow>>(
                                                          future:
                                                              EvangelismProgrammesTable()
                                                                  .queryRows(
                                                            queryFn: (q) =>
                                                                q.eqOrNull(
                                                              'church_id',
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId,
                                                            ),
                                                          ),
                                                          builder: (context,
                                                              snapshot) {
                                                            // Customize what your widget looks like when it's loading.
                                                            if (!snapshot
                                                                .hasData) {
                                                              return Center(
                                                                child: SizedBox(
                                                                  width: 12,
                                                                  height: 12,
                                                                  child:
                                                                      CircularProgressIndicator(
                                                                    valueColor:
                                                                        AlwaysStoppedAnimation<
                                                                            Color>(
                                                                      Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                            List<EvangelismProgrammesRow>
                                                                programmesEvangelismProgrammesRowList =
                                                                snapshot.data!;

                                                            return FlutterFlowDropDown<
                                                                String>(
                                                              controller: _model
                                                                      .programmesValueController ??=
                                                                  FormFieldController<
                                                                          String>(
                                                                      null),
                                                              options: List<
                                                                      String>.from(
                                                                  programmesEvangelismProgrammesRowList
                                                                      .map((e) => e
                                                                          .id
                                                                          .toString())
                                                                      .toList()),
                                                              optionLabels:
                                                                  programmesEvangelismProgrammesRowList
                                                                      .map((e) =>
                                                                          e.name)
                                                                      .withoutNulls
                                                                      .toList(),
                                                              onChanged:
                                                                  (val) async {
                                                                safeSetState(() =>
                                                                    _model.programmesValue =
                                                                        val);
                                                                _model.programmeId =
                                                                    functions.stringToInt(
                                                                        _model
                                                                            .programmesValue);
                                                                _model.showFilterButton =
                                                                    true;
                                                                safeSetState(
                                                                    () {});
                                                              },
                                                              width: 70,
                                                              height: double
                                                                  .infinity,
                                                              searchHintTextStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
                                                              searchTextStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                              textStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight:
                                                                              FontWeight.w300,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .primaryText,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight:
                                                                            FontWeight.w300,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                              hintText:
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                '28qwb6ud' /* Programme */,
                                                              ),
                                                              searchHintText:
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                'ffn8oqdg' /* Search for an item... */,
                                                              ),
                                                              icon: Icon(
                                                                Icons
                                                                    .keyboard_arrow_down_rounded,
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                                size: 24,
                                                              ),
                                                              elevation: 2,
                                                              borderColor: Colors
                                                                  .transparent,
                                                              borderWidth: 2,
                                                              borderRadius: 8,
                                                              margin:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          4,
                                                                          16,
                                                                          4),
                                                              hidesUnderline:
                                                                  true,
                                                              isOverButton:
                                                                  true,
                                                              isSearchable:
                                                                  true,
                                                              isMultiSelect:
                                                                  false,
                                                              labelText:
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                'emttlgpz' /* Filter by Programme */,
                                                              ),
                                                              labelTextStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height: 50,
                                                      child: VerticalDivider(
                                                        thickness: 1,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .offblack,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Container(
                                                        width: 170,
                                                        height: 52,
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          border: Border.all(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .lebelText,
                                                          ),
                                                        ),
                                                        child: FutureBuilder<
                                                            List<
                                                                EvangelismSubProgrammesRow>>(
                                                          future:
                                                              EvangelismSubProgrammesTable()
                                                                  .queryRows(
                                                            queryFn: (q) => q
                                                                .eqOrNull(
                                                                  'church_id',
                                                                  FFAppState()
                                                                      .authUser
                                                                      .currentChurchId,
                                                                )
                                                                .eqOrNull(
                                                                  'programme_id',
                                                                  functions
                                                                      .stringToInt(
                                                                          _model
                                                                              .programmesValue),
                                                                ),
                                                          ),
                                                          builder: (context,
                                                              snapshot) {
                                                            // Customize what your widget looks like when it's loading.
                                                            if (!snapshot
                                                                .hasData) {
                                                              return Center(
                                                                child: SizedBox(
                                                                  width: 12,
                                                                  height: 12,
                                                                  child:
                                                                      CircularProgressIndicator(
                                                                    valueColor:
                                                                        AlwaysStoppedAnimation<
                                                                            Color>(
                                                                      Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                            List<EvangelismSubProgrammesRow>
                                                                subProgrammesEvangelismSubProgrammesRowList =
                                                                snapshot.data!;

                                                            return FlutterFlowDropDown<
                                                                String>(
                                                              controller: _model
                                                                      .subProgrammesValueController ??=
                                                                  FormFieldController<
                                                                          String>(
                                                                      null),
                                                              options: List<
                                                                      String>.from(
                                                                  subProgrammesEvangelismSubProgrammesRowList
                                                                      .map((e) => e
                                                                          .id
                                                                          .toString())
                                                                      .toList()),
                                                              optionLabels:
                                                                  subProgrammesEvangelismSubProgrammesRowList
                                                                      .map((e) =>
                                                                          e.name)
                                                                      .withoutNulls
                                                                      .toList(),
                                                              onChanged:
                                                                  (val) async {
                                                                safeSetState(() =>
                                                                    _model.subProgrammesValue =
                                                                        val);
                                                                _model.subProgrammeId =
                                                                    functions.stringToInt(
                                                                        _model
                                                                            .subProgrammesValue);
                                                                _model.showFilterButton =
                                                                    true;
                                                                safeSetState(
                                                                    () {});
                                                              },
                                                              width: 70,
                                                              height: double
                                                                  .infinity,
                                                              searchHintTextStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
                                                              searchTextStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                              textStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight:
                                                                              FontWeight.w300,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight:
                                                                            FontWeight.w300,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                              hintText:
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                'lcwg7x9y' /* Sub programme */,
                                                              ),
                                                              searchHintText:
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                'wlaz2cwl' /* Search for an item... */,
                                                              ),
                                                              icon: Icon(
                                                                Icons
                                                                    .keyboard_arrow_down_rounded,
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                                size: 24,
                                                              ),
                                                              elevation: 2,
                                                              borderColor: Colors
                                                                  .transparent,
                                                              borderWidth: 2,
                                                              borderRadius: 8,
                                                              margin:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          4,
                                                                          16,
                                                                          4),
                                                              hidesUnderline:
                                                                  true,
                                                              isOverButton:
                                                                  true,
                                                              isSearchable:
                                                                  true,
                                                              isMultiSelect:
                                                                  false,
                                                              labelText:
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                'rkf2utf2' /* Filter by Programme */,
                                                              ),
                                                              labelTextStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .inter(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height: 50,
                                                      child: VerticalDivider(
                                                        thickness: 1,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .offblack,
                                                      ),
                                                    ),
                                                    Container(
                                                      width: 170,
                                                      height: 52,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .lebelText,
                                                        ),
                                                      ),
                                                      child: StreamBuilder<
                                                          List<
                                                              EvangelismCommitmentStatusRow>>(
                                                        stream: _model
                                                                .commitmentStausIDSupabaseStream ??=
                                                            SupaFlow.client
                                                                .from(
                                                                    "evangelism_commitment_status")
                                                                .stream(
                                                                    primaryKey: [
                                                              'id'
                                                            ]).map((list) => list
                                                                    .map((item) =>
                                                                        EvangelismCommitmentStatusRow(
                                                                            item))
                                                                    .toList()),
                                                        builder: (context,
                                                            snapshot) {
                                                          // Customize what your widget looks like when it's loading.
                                                          if (!snapshot
                                                              .hasData) {
                                                            return Center(
                                                              child: SizedBox(
                                                                width: 12,
                                                                height: 12,
                                                                child:
                                                                    CircularProgressIndicator(
                                                                  valueColor:
                                                                      AlwaysStoppedAnimation<
                                                                          Color>(
                                                                    Colors
                                                                        .white,
                                                                  ),
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                          List<EvangelismCommitmentStatusRow>
                                                              commitmentStausIDEvangelismCommitmentStatusRowList =
                                                              snapshot.data!;

                                                          return FlutterFlowDropDown<
                                                              String>(
                                                            controller: _model
                                                                    .commitmentStausIDValueController ??=
                                                                FormFieldController<
                                                                        String>(
                                                                    null),
                                                            options: List<
                                                                    String>.from(
                                                                commitmentStausIDEvangelismCommitmentStatusRowList
                                                                    .map((e) => e
                                                                        .id
                                                                        .toString())
                                                                    .toList()),
                                                            optionLabels:
                                                                commitmentStausIDEvangelismCommitmentStatusRowList
                                                                    .map((e) =>
                                                                        e.name)
                                                                    .withoutNulls
                                                                    .toList(),
                                                            onChanged:
                                                                (val) async {
                                                              safeSetState(() =>
                                                                  _model.commitmentStausIDValue =
                                                                      val);
                                                              _model.commitmentStatusId =
                                                                  functions
                                                                      .stringToInt(
                                                                          _model
                                                                              .commitmentStausIDValue);
                                                              _model.showFilterButton =
                                                                  true;
                                                              safeSetState(
                                                                  () {});
                                                            },
                                                            width: 70,
                                                            height:
                                                                double.infinity,
                                                            searchHintTextStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontStyle,
                                                                    ),
                                                            searchTextStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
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
                                                            textStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight:
                                                                            FontWeight.w300,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .offblack,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w300,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                            hintText:
                                                                FFLocalizations.of(
                                                                        context)
                                                                    .getText(
                                                              '5b8juxrm' /* Status */,
                                                            ),
                                                            searchHintText:
                                                                FFLocalizations.of(
                                                                        context)
                                                                    .getText(
                                                              'gh8nufcv' /* Search for an item... */,
                                                            ),
                                                            icon: Icon(
                                                              Icons
                                                                  .keyboard_arrow_down_rounded,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .offblack,
                                                              size: 24,
                                                            ),
                                                            elevation: 2,
                                                            borderColor: Colors
                                                                .transparent,
                                                            borderWidth: 2,
                                                            borderRadius: 8,
                                                            margin:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        16,
                                                                        4,
                                                                        16,
                                                                        4),
                                                            hidesUnderline:
                                                                true,
                                                            isOverButton: true,
                                                            isSearchable: true,
                                                            isMultiSelect:
                                                                false,
                                                            labelText:
                                                                FFLocalizations.of(
                                                                        context)
                                                                    .getText(
                                                              't1n57yh3' /* Filter by Programme */,
                                                            ),
                                                            labelTextStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontStyle,
                                                                    ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height: 50,
                                                      child: VerticalDivider(
                                                        thickness: 1,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .offblack,
                                                      ),
                                                    ),
                                                    Container(
                                                      width: 207,
                                                      height: 52,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .lebelText,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(
                                                                    8, 0, 8, 0),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Expanded(
                                                              child: custom_widgets
                                                                  .DateRangePicker(
                                                                width: double
                                                                    .infinity,
                                                                height: 70,
                                                                buttonTextColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .offblack,
                                                                pickerDialogWidth:
                                                                    320.0,
                                                                pickerDialogHeight:
                                                                    500.0,
                                                                buttonHintText:
                                                                    'Date range',
                                                                buttonCornerRadius:
                                                                    8.0,
                                                                pickerBackgroundColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                pickerHeaderColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                pickerSelectedDateColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                pickerCurrentDateColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                onDateRangePicked:
                                                                    (startDateSelected,
                                                                        endDateSelected) async {
                                                                  _model.startDate =
                                                                      startDateSelected;
                                                                  _model.endDate =
                                                                      endDateSelected;
                                                                  _model.showFilterButton =
                                                                      true;
                                                                  safeSetState(
                                                                      () {});
                                                                },
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ]
                                                      .addToStart(
                                                          SizedBox(width: 12))
                                                      .addToEnd(
                                                          SizedBox(width: 85)),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
