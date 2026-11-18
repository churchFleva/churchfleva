import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/chart_before_loading_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'evangelism_statistics_model.dart';
export 'evangelism_statistics_model.dart';

class EvangelismStatisticsWidget extends StatefulWidget {
  const EvangelismStatisticsWidget({super.key});

  static String routeName = 'evangelismStatistics';
  static String routePath = 'evangelismStatistics';

  @override
  State<EvangelismStatisticsWidget> createState() =>
      _EvangelismStatisticsWidgetState();
}

class _EvangelismStatisticsWidgetState extends State<EvangelismStatisticsWidget>
    with TickerProviderStateMixin {
  late EvangelismStatisticsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EvangelismStatisticsModel());

    _model.tabBarController1 = TabController(
      vsync: this,
      length: 9,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    _model.tabBarController2 = TabController(
      vsync: this,
      length: 9,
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
        body: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(12, 44, 16, 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  InkWell(
                    splashColor: Colors.transparent,
                    focusColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () async {
                      context.safePop();
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.arrow_back,
                          color: FlutterFlowTheme.of(context).primaryText,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    FFLocalizations.of(context).getText(
                      'p3naoqv5' /* Evangelism Statistics */,
                    ),
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          font: GoogleFonts.inter(
                            fontWeight: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .fontWeight,
                            fontStyle: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .fontStyle,
                          ),
                          fontSize: 18,
                          letterSpacing: 0.0,
                          fontWeight: FlutterFlowTheme.of(context)
                              .bodyMedium
                              .fontWeight,
                          fontStyle:
                              FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                        ),
                  ),
                ].divide(SizedBox(width: 20)),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(16, 16, 16, 20),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: FFButtonWidget(
                                  onPressed: () async {
                                    _model.localChurchVsNationalTrends = 1;
                                    safeSetState(() {});
                                  },
                                  text: FFLocalizations.of(context).getText(
                                    'w65p4zie' /* Local church */,
                                  ),
                                  options: FFButtonOptions(
                                    height: 40,
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        16, 0, 16, 0),
                                    iconPadding: EdgeInsetsDirectional.fromSTEB(
                                        0, 0, 0, 0),
                                    color: _model.localChurchVsNationalTrends ==
                                            1
                                        ? FlutterFlowTheme.of(context).primary
                                        : FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                    textStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .override(
                                          font: GoogleFonts.inter(
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .titleSmall
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleSmall
                                                    .fontStyle,
                                          ),
                                          color:
                                              _model.localChurchVsNationalTrends ==
                                                      1
                                                  ? FlutterFlowTheme.of(context)
                                                      .primaryBackground
                                                  : FlutterFlowTheme.of(context)
                                                      .inactiveTextColor,
                                          letterSpacing: 0.0,
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmall
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmall
                                                  .fontStyle,
                                        ),
                                    elevation:
                                        _model.localChurchVsNationalTrends == 1
                                            ? 3.0
                                            : 0.0,
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(context)
                                          .lineColor,
                                    ),
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(6),
                                      bottomLeft: Radius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: FFButtonWidget(
                                  onPressed: () async {
                                    _model.localChurchVsNationalTrends = 2;
                                    safeSetState(() {});
                                  },
                                  text: FFLocalizations.of(context).getText(
                                    'szlyj68p' /* National trends */,
                                  ),
                                  options: FFButtonOptions(
                                    height: 40,
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        16, 0, 16, 0),
                                    iconPadding: EdgeInsetsDirectional.fromSTEB(
                                        0, 0, 0, 0),
                                    color: _model.localChurchVsNationalTrends ==
                                            2
                                        ? FlutterFlowTheme.of(context).primary
                                        : FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                    textStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .override(
                                          font: GoogleFonts.inter(
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .titleSmall
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleSmall
                                                    .fontStyle,
                                          ),
                                          color:
                                              _model.localChurchVsNationalTrends ==
                                                      2
                                                  ? FlutterFlowTheme.of(context)
                                                      .primaryBackground
                                                  : FlutterFlowTheme.of(context)
                                                      .inactiveTextColor,
                                          letterSpacing: 0.0,
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmall
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmall
                                                  .fontStyle,
                                        ),
                                    elevation:
                                        _model.localChurchVsNationalTrends == 2
                                            ? 3.0
                                            : 0.0,
                                    borderSide: BorderSide(
                                      color:
                                          _model.localChurchVsNationalTrends ==
                                                  2
                                              ? FlutterFlowTheme.of(context)
                                                  .primary
                                              : FlutterFlowTheme.of(context)
                                                  .lineColor,
                                    ),
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(6),
                                      bottomRight: Radius.circular(6),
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
              ],
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_model.localChurchVsNationalTrends == 1) {
                    return Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                FFLocalizations.of(context).getText(
                                  '2e29uc5l' /* Overview */,
                                ),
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
                                      fontSize: 16,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    12, 0, 12, 0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        8, 8, 8, 8),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Expanded(
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 2,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                    ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .primaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        border: Border.all(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .lineColor,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.all(3),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(4),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      FFLocalizations.of(
                                                                              context)
                                                                          .getText(
                                                                        'f9c8h43g' /* Gospel  Presentations */,
                                                                      ),
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).paleOffBlack,
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            4)),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(4),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    FFLocalizations.of(
                                                                            context)
                                                                        .getText(
                                                                      '6d44tiof' /* 0 */,
                                                                    ),
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.inter(
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              FlutterFlowTheme.of(context).lebelText,
                                                                          fontSize:
                                                                              20,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            4)),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 2,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                    ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .primaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        border: Border.all(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .lineColor,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.all(3),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(4),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      FFLocalizations.of(
                                                                              context)
                                                                          .getText(
                                                                        'cg3xl9ql' /* Programmes */,
                                                                      ),
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).paleOffBlack,
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            4)),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(4),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    FFLocalizations.of(
                                                                            context)
                                                                        .getText(
                                                                      '16ergy9a' /* 0 */,
                                                                    ),
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.inter(
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              FlutterFlowTheme.of(context).lebelText,
                                                                          fontSize:
                                                                              20,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            4)),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 2,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                    ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .primaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        border: Border.all(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .lineColor,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.all(3),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(4),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      FFLocalizations.of(
                                                                              context)
                                                                          .getText(
                                                                        'zud33r7l' /* Programmes Categories */,
                                                                      ),
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).paleOffBlack,
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            4)),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(4),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  FutureBuilder<
                                                                      List<
                                                                          EvangelismCategoriesRow>>(
                                                                    future: EvangelismCategoriesTable()
                                                                        .queryRows(
                                                                      queryFn:
                                                                          (q) =>
                                                                              q,
                                                                    ),
                                                                    builder:
                                                                        (context,
                                                                            snapshot) {
                                                                      // Customize what your widget looks like when it's loading.
                                                                      if (!snapshot
                                                                          .hasData) {
                                                                        return Center(
                                                                          child:
                                                                              SizedBox(
                                                                            width:
                                                                                12,
                                                                            height:
                                                                                12,
                                                                            child:
                                                                                CircularProgressIndicator(
                                                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                                                Colors.white,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        );
                                                                      }
                                                                      List<EvangelismCategoriesRow>
                                                                          textEvangelismCategoriesRowList =
                                                                          snapshot
                                                                              .data!;

                                                                      return Text(
                                                                        valueOrDefault<
                                                                            String>(
                                                                          textEvangelismCategoriesRowList
                                                                              .length
                                                                              .toString(),
                                                                          '0',
                                                                        ),
                                                                        style: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .override(
                                                                              font: GoogleFonts.inter(
                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                              ),
                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                              fontSize: 20,
                                                                              letterSpacing: 0.0,
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                      );
                                                                    },
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            4)),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ].divide(SizedBox(width: 8)),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 8)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(12, 20, 12, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                FFLocalizations.of(context).getText(
                                  'ifpgwol8' /* Evangelism Categories  */,
                                ),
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
                                      fontSize: 16,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            height: MediaQuery.sizeOf(context).height,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                            ),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment(0, 0),
                                  child: TabBar(
                                    isScrollable: true,
                                    labelColor:
                                        FlutterFlowTheme.of(context).primary,
                                    unselectedLabelColor:
                                        FlutterFlowTheme.of(context)
                                            .paleOffBlack,
                                    labelStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .override(
                                          font: GoogleFonts.inter(
                                            fontWeight: FontWeight.normal,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleMedium
                                                    .fontStyle,
                                          ),
                                          fontSize: 16,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.normal,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleMedium
                                                  .fontStyle,
                                        ),
                                    unselectedLabelStyle:
                                        FlutterFlowTheme.of(context)
                                            .titleMedium
                                            .override(
                                              font: GoogleFonts.inter(
                                                fontWeight: FontWeight.normal,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .fontStyle,
                                              ),
                                              fontSize: 16,
                                              letterSpacing: 0.0,
                                              fontWeight: FontWeight.normal,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .titleMedium
                                                      .fontStyle,
                                            ),
                                    indicatorColor:
                                        FlutterFlowTheme.of(context).primary,
                                    tabs: [
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          '0irh3pt6' /* All */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          '55habap6' /* Personal */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'bxmf2vnt' /* Door to Door */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'dgc7n4tm' /* Street */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'm5j0456s' /* Mass crusade */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'xxuu9h64' /* Media */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          '7qvg40fo' /* Visitor conversion */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'blf2e7pb' /* community evangelism  */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'wl63a8ek' /* Youth outreach */,
                                        ),
                                      ),
                                    ],
                                    controller: _model.tabBarController1,
                                    onTap: (i) async {
                                      [
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {}
                                      ][i]();
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: TabBarView(
                                    controller: _model.tabBarController1,
                                    children: [
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Stack(
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  decoration: BoxDecoration(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryBackground,
                                                  ),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      Expanded(
                                                        child: Stack(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  1, 1),
                                                          children: [
                                                            Align(
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                      0, 0),
                                                              child: Builder(
                                                                builder:
                                                                    (context) {
                                                                  if (((_model.allCategoryNationalTrends
                                                                              .isNotEmpty) ==
                                                                          true) &&
                                                                      (_model.mainLocalchurchChartLoaded ==
                                                                          true)) {
                                                                    return custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Alll categories',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData:
                                                                          _model
                                                                              .allCategoryLocalChurch,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
                                                                    );
                                                                  } else {
                                                                    return wrapWithModel(
                                                                      model: _model
                                                                          .chartBeforeLoadingModel1,
                                                                      updateCallback:
                                                                          () =>
                                                                              safeSetState(() {}),
                                                                      child:
                                                                          ChartBeforeLoadingWidget(),
                                                                    );
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          0,
                                                                          0,
                                                                          32,
                                                                          0),
                                                              child:
                                                                  FlutterFlowIconButton(
                                                                borderColor: Colors
                                                                    .transparent,
                                                                borderRadius:
                                                                    20,
                                                                buttonSize: 40,
                                                                fillColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                icon: Icon(
                                                                  Icons
                                                                      .filter_list,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryBackground,
                                                                  size: 24,
                                                                ),
                                                                onPressed:
                                                                    () async {
                                                                  context
                                                                      .pushNamed(
                                                                    EvangelismStatisticsFiltersWidget
                                                                        .routeName,
                                                                    queryParameters:
                                                                        {
                                                                      'isChurchStatistics':
                                                                          serializeParam(
                                                                        true,
                                                                        ParamType
                                                                            .bool,
                                                                      ),
                                                                      'isNationalStatistics':
                                                                          serializeParam(
                                                                        false,
                                                                        ParamType
                                                                            .bool,
                                                                      ),
                                                                    }.withoutNulls,
                                                                  );
                                                                },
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
                                        ],
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.personalLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.personalLocalChurchLoaded ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '5r0v52ye' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'mxqogk2z' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Personal evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .personalLocalChurchCategory
                                                                          : _model
                                                                              .personalLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel2,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.doorToDoorLocalChurchAllPresentations
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.doorToDoorLocalChurchLoaded ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'lz00cvvv' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'l04kqn1z' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Door to door evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .doorToDoorLocalChurchCategory
                                                                          : _model
                                                                              .doorToDoorLocalChurchAllPresentations,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel3,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.streetLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.streetLocalChurchLoaded ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'wyoekwg4' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'ny3c7zg1' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Street evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .streetLocalChurchCategory
                                                                          : _model
                                                                              .streetLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel4,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.maasscrusadeLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.masscrusadeLocalChurchLoaded ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '6dcjqory' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '5vh3bjp7' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Mass crusade evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .maasscrusadeLocalChurchCategory
                                                                          : _model
                                                                              .maasscrusadeLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel5,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.mediaLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.mediaLocalChurchLoaded ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'l2os1nkc' /* % All  presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'p0p6sbyy' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Media  evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .mediaLocalChurchCategory
                                                                          : _model
                                                                              .mediaLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel6,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if ((_model.visitorsLocalChurchLoaded ==
                                                  true) &&
                                              ((_model.visitorsLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '7lffbt6x' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '77loyxf4' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Visitor conversion evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .visitorsLocalChurchCategory
                                                                          : _model
                                                                              .visitorsLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel7,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if ((_model.communityLocalchurchLoaded ==
                                                  true) &&
                                              ((_model.communityLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'zb1ijii1' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'z6jsdxu1' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Community evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .communityLocalChurchCategory
                                                                          : _model
                                                                              .communityLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel8,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if ((_model.communityLocalchurchLoaded ==
                                                  true) &&
                                              ((_model.communityLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true)) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Expanded(
                                                  child: Stack(
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          12,
                                                                          16,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '96himkal' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'kkiwrmus' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            0),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Community evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .communityLocalChurchCategory
                                                                          : _model
                                                                              .communityLocalChurchAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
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
                                              ],
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel9,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ].addToEnd(SizedBox(height: 18)),
                    );
                  } else {
                    return Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                FFLocalizations.of(context).getText(
                                  'zo2udnaf' /* Overview */,
                                ),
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
                                      fontSize: 16,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(0, 12, 0, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      12, 0, 12, 0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          8, 8, 8, 12),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: FutureBuilder<
                                                      List<StatesRow>>(
                                                    future:
                                                        StatesTable().queryRows(
                                                      queryFn: (q) => q,
                                                    ),
                                                    builder:
                                                        (context, snapshot) {
                                                      // Customize what your widget looks like when it's loading.
                                                      if (!snapshot.hasData) {
                                                        return Center(
                                                          child: SizedBox(
                                                            width: 12,
                                                            height: 12,
                                                            child:
                                                                CircularProgressIndicator(
                                                              valueColor:
                                                                  AlwaysStoppedAnimation<
                                                                      Color>(
                                                                Colors.white,
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                      List<StatesRow>
                                                          statesFiltersStatesRowList =
                                                          snapshot.data!;

                                                      return FlutterFlowDropDown<
                                                          String>(
                                                        controller: _model
                                                                .statesFiltersValueController ??=
                                                            FormFieldController<
                                                                String>(
                                                          _model.statesFiltersValue ??=
                                                              '',
                                                        ),
                                                        options: List<
                                                                String>.from(
                                                            statesFiltersStatesRowList
                                                                .map((e) => e.id
                                                                    .toString())
                                                                .toList()),
                                                        optionLabels:
                                                            statesFiltersStatesRowList
                                                                .map((e) =>
                                                                    e.name)
                                                                .toList(),
                                                        onChanged: (val) async {
                                                          safeSetState(() =>
                                                              _model.statesFiltersValue =
                                                                  val);
                                                          _model.statesFilterOn =
                                                              true;
                                                          _model.gospelPresentations =
                                                              FFAppState()
                                                                  .gospelLeads
                                                                  .where((e) =>
                                                                      e.stateId ==
                                                                      functions.stringToInt(
                                                                          _model
                                                                              .statesFiltersValue))
                                                                  .toList()
                                                                  .length;
                                                          _model.programmes = FFAppState()
                                                              .outreachProgrammes
                                                              .where((e) =>
                                                                  e.stateId ==
                                                                  functions
                                                                      .stringToInt(
                                                                          _model
                                                                              .statesFiltersValue))
                                                              .toList()
                                                              .length;
                                                          safeSetState(() {});
                                                        },
                                                        width: 200,
                                                        height: 40,
                                                        searchHintTextStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .fontWeight,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .fontStyle,
                                                                  ),
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .offblack,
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
                                                        hintText:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          '4obr9lnj' /* All states */,
                                                        ),
                                                        searchHintText:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          '7qrvtwas' /* Search... */,
                                                        ),
                                                        icon: Icon(
                                                          Icons
                                                              .keyboard_arrow_down_rounded,
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .paleOffBlack,
                                                          size: 24,
                                                        ),
                                                        fillColor: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        elevation: 2,
                                                        borderColor:
                                                            Colors.transparent,
                                                        borderWidth: 0,
                                                        borderRadius: 8,
                                                        margin:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(12, 0,
                                                                    12, 0),
                                                        isOverButton: false,
                                                        isSearchable: true,
                                                        isMultiSelect: false,
                                                      );
                                                    },
                                                  ),
                                                ),
                                                if (_model.statesFilterOn ==
                                                    true)
                                                  FlutterFlowIconButton(
                                                    borderRadius: 20,
                                                    buttonSize: 40,
                                                    fillColor:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .primaryBackground,
                                                    icon: Icon(
                                                      Icons.restore_rounded,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primary,
                                                      size: 24,
                                                    ),
                                                    onPressed: () async {
                                                      safeSetState(() {
                                                        _model
                                                            .statesFiltersValueController
                                                            ?.reset();
                                                        _model.statesFiltersValue =
                                                            null;
                                                      });
                                                      _model.gospelPresentations =
                                                          FFAppState()
                                                              .gospelLeads
                                                              .length;
                                                      _model.programmes =
                                                          FFAppState()
                                                              .outreachProgrammes
                                                              .length;
                                                      safeSetState(() {});
                                                      _model.statesFilterOn =
                                                          false;
                                                      safeSetState(() {});
                                                    },
                                                  ),
                                              ].divide(SizedBox(width: 24)),
                                            ),
                                          ),
                                          Expanded(
                                            child: SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      elevation: 2,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                      ),
                                                      child: Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(4),
                                                          border: Border.all(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .lineColor,
                                                          ),
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.all(3),
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        FFLocalizations.of(context)
                                                                            .getText(
                                                                          'h5nmj6ui' /* Gospel Presentations */,
                                                                        ),
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                        style: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .override(
                                                                              font: GoogleFonts.inter(
                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                              ),
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              fontSize: 14,
                                                                              letterSpacing: 0.0,
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              4)),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    Text(
                                                                      valueOrDefault<
                                                                          String>(
                                                                        _model
                                                                            .gospelPresentations
                                                                            ?.toString(),
                                                                        '0',
                                                                      ),
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).lebelText,
                                                                            fontSize:
                                                                                20,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              4)),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      elevation: 2,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                      ),
                                                      child: Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(4),
                                                          border: Border.all(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .lineColor,
                                                          ),
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.all(3),
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        FFLocalizations.of(context)
                                                                            .getText(
                                                                          'r6tql7m0' /* Programmes */,
                                                                        ),
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                        style: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .override(
                                                                              font: GoogleFonts.inter(
                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                              ),
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              fontSize: 14,
                                                                              letterSpacing: 0.0,
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              4)),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    Text(
                                                                      valueOrDefault<
                                                                          String>(
                                                                        _model
                                                                            .programmes
                                                                            ?.toString(),
                                                                        '0',
                                                                      ),
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).lebelText,
                                                                            fontSize:
                                                                                20,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              4)),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      elevation: 2,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                      ),
                                                      child: Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(4),
                                                          border: Border.all(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .lineColor,
                                                          ),
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.all(3),
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        FFLocalizations.of(context)
                                                                            .getText(
                                                                          'ha2o83nd' /* Programmes Categories */,
                                                                        ),
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                        style: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .override(
                                                                              font: GoogleFonts.inter(
                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                              ),
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              fontSize: 14,
                                                                              letterSpacing: 0.0,
                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              4)),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    FutureBuilder<
                                                                        List<
                                                                            EvangelismCategoriesRow>>(
                                                                      future: EvangelismCategoriesTable()
                                                                          .queryRows(
                                                                        queryFn:
                                                                            (q) =>
                                                                                q,
                                                                      ),
                                                                      builder:
                                                                          (context,
                                                                              snapshot) {
                                                                        // Customize what your widget looks like when it's loading.
                                                                        if (!snapshot
                                                                            .hasData) {
                                                                          return Center(
                                                                            child:
                                                                                SizedBox(
                                                                              width: 12,
                                                                              height: 12,
                                                                              child: CircularProgressIndicator(
                                                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                                                  Colors.white,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          );
                                                                        }
                                                                        List<EvangelismCategoriesRow>
                                                                            textEvangelismCategoriesRowList =
                                                                            snapshot.data!;

                                                                        return Text(
                                                                          valueOrDefault<
                                                                              String>(
                                                                            textEvangelismCategoriesRowList.length.toString(),
                                                                            '0',
                                                                          ),
                                                                          style: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .override(
                                                                                font: GoogleFonts.inter(
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                fontSize: 20,
                                                                                letterSpacing: 0.0,
                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                              ),
                                                                        );
                                                                      },
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              4)),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ].divide(SizedBox(width: 8)),
                                              ),
                                            ),
                                          ),
                                        ].divide(SizedBox(height: 8)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(12, 20, 12, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                FFLocalizations.of(context).getText(
                                  'h678kg9z' /* Evangelism Categories  */,
                                ),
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
                                      fontSize: 16,
                                      letterSpacing: 0.0,
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .fontStyle,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            height: MediaQuery.sizeOf(context).height,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                            ),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment(0, 0),
                                  child: TabBar(
                                    isScrollable: true,
                                    labelColor:
                                        FlutterFlowTheme.of(context).primary,
                                    unselectedLabelColor:
                                        FlutterFlowTheme.of(context)
                                            .paleOffBlack,
                                    labelStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .override(
                                          font: GoogleFonts.inter(
                                            fontWeight: FontWeight.normal,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleMedium
                                                    .fontStyle,
                                          ),
                                          fontSize: 16,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.normal,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleMedium
                                                  .fontStyle,
                                        ),
                                    unselectedLabelStyle:
                                        FlutterFlowTheme.of(context)
                                            .titleMedium
                                            .override(
                                              font: GoogleFonts.inter(
                                                fontWeight: FontWeight.normal,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .fontStyle,
                                              ),
                                              fontSize: 16,
                                              letterSpacing: 0.0,
                                              fontWeight: FontWeight.normal,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .titleMedium
                                                      .fontStyle,
                                            ),
                                    indicatorColor:
                                        FlutterFlowTheme.of(context).primary,
                                    tabs: [
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'i5kmqcfw' /* All */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'tc2bkkn6' /* Personal */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'cjh0djjq' /* Door to door */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'mu32ep10' /* Street */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          '9pxb8c2f' /* Mass crusade */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'onjlzotr' /* Media */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          'zme6wcq9' /* Visitor conversion */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          '5g19y06a' /* Community evangelism */,
                                        ),
                                      ),
                                      Tab(
                                        text:
                                            FFLocalizations.of(context).getText(
                                          '99m9957q' /* Youth Outreach */,
                                        ),
                                      ),
                                    ],
                                    controller: _model.tabBarController2,
                                    onTap: (i) async {
                                      [
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {},
                                        () async {}
                                      ][i]();
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: TabBarView(
                                    controller: _model.tabBarController2,
                                    children: [
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Stack(
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  decoration: BoxDecoration(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryBackground,
                                                  ),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      Expanded(
                                                        child: Stack(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  1, 1),
                                                          children: [
                                                            Align(
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                      0, 0),
                                                              child: Builder(
                                                                builder:
                                                                    (context) {
                                                                  if (((_model.allCategoryNationalTrends
                                                                              .isNotEmpty) ==
                                                                          true) &&
                                                                      (_model.mainNationalChartLoaded ==
                                                                          true)) {
                                                                    return custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'All evangelism categories',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData:
                                                                          _model
                                                                              .allCategoryNationalTrends,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
                                                                    );
                                                                  } else {
                                                                    return wrapWithModel(
                                                                      model: _model
                                                                          .chartBeforeLoadingModel10,
                                                                      updateCallback:
                                                                          () =>
                                                                              safeSetState(() {}),
                                                                      child:
                                                                          ChartBeforeLoadingWidget(),
                                                                    );
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          0,
                                                                          0,
                                                                          16,
                                                                          0),
                                                              child:
                                                                  FlutterFlowIconButton(
                                                                borderColor: Colors
                                                                    .transparent,
                                                                borderRadius:
                                                                    20,
                                                                buttonSize: 40,
                                                                fillColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                icon: Icon(
                                                                  Icons
                                                                      .filter_list,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryBackground,
                                                                  size: 24,
                                                                ),
                                                                onPressed:
                                                                    () async {
                                                                  context
                                                                      .pushNamed(
                                                                    EvangelismStatisticsFiltersWidget
                                                                        .routeName,
                                                                    queryParameters:
                                                                        {
                                                                      'isChurchStatistics':
                                                                          serializeParam(
                                                                        false,
                                                                        ParamType
                                                                            .bool,
                                                                      ),
                                                                      'isNationalStatistics':
                                                                          serializeParam(
                                                                        true,
                                                                        ParamType
                                                                            .bool,
                                                                      ),
                                                                    }.withoutNulls,
                                                                    extra: <String,
                                                                        dynamic>{
                                                                      '__transition_info__':
                                                                          TransitionInfo(
                                                                        hasTransition:
                                                                            true,
                                                                        transitionType:
                                                                            PageTransitionType.bottomToTop,
                                                                      ),
                                                                    },
                                                                  );
                                                                },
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
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Stack(
                                              children: [
                                                Builder(
                                                  builder: (context) {
                                                    if (((_model.personalNationalAllPresentation
                                                                .isNotEmpty) ==
                                                            true) &&
                                                        (_model.personalNationalLoaded ==
                                                            true)) {
                                                      return Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          8,
                                                                          16,
                                                                          8),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '8wh3v50b' /*  % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 5)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          Align(
                                                                            alignment:
                                                                                AlignmentDirectional(-1, 0),
                                                                            child:
                                                                                InkWell(
                                                                              splashColor: Colors.transparent,
                                                                              focusColor: Colors.transparent,
                                                                              hoverColor: Colors.transparent,
                                                                              highlightColor: Colors.transparent,
                                                                              onTap: () async {
                                                                                _model.forAllPresentations = false;
                                                                                _model.forCategory = true;
                                                                                safeSetState(() {});
                                                                              },
                                                                              child: Icon(
                                                                                Icons.radio_button_off,
                                                                                color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                size: 24,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'h053cbte' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 5)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            -1),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Personal Evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .personalNationalCategory
                                                                          : _model
                                                                              .personalNationalAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    } else {
                                                      return wrapWithModel(
                                                        model: _model
                                                            .chartBeforeLoadingModel11,
                                                        updateCallback: () =>
                                                            safeSetState(() {}),
                                                        child:
                                                            ChartBeforeLoadingWidget(),
                                                      );
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Stack(
                                              children: [
                                                Builder(
                                                  builder: (context) {
                                                    if (((_model.doorToDoorNationalAllPresentation
                                                                .isNotEmpty) ==
                                                            true) &&
                                                        (_model.doorToDoorNationalLoaded ==
                                                            true)) {
                                                      return Container(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryBackground,
                                                        ),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16,
                                                                          8,
                                                                          16,
                                                                          8),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forAllPresentations ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = false;
                                                                              _model.forCategory = true;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forAllPresentations ==
                                                                            false)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_off,
                                                                              color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              '960ls8vm' /* % All presentations */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 5)),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (_model.forCategory ==
                                                                            true)
                                                                          InkWell(
                                                                            splashColor:
                                                                                Colors.transparent,
                                                                            focusColor:
                                                                                Colors.transparent,
                                                                            hoverColor:
                                                                                Colors.transparent,
                                                                            highlightColor:
                                                                                Colors.transparent,
                                                                            onTap:
                                                                                () async {
                                                                              _model.forAllPresentations = true;
                                                                              _model.forCategory = false;
                                                                              safeSetState(() {});
                                                                            },
                                                                            child:
                                                                                Icon(
                                                                              Icons.radio_button_checked,
                                                                              color: FlutterFlowTheme.of(context).primary,
                                                                              size: 24,
                                                                            ),
                                                                          ),
                                                                        if (_model.forCategory ==
                                                                            false)
                                                                          Align(
                                                                            alignment:
                                                                                AlignmentDirectional(-1, 0),
                                                                            child:
                                                                                InkWell(
                                                                              splashColor: Colors.transparent,
                                                                              focusColor: Colors.transparent,
                                                                              hoverColor: Colors.transparent,
                                                                              highlightColor: Colors.transparent,
                                                                              onTap: () async {
                                                                                _model.forAllPresentations = false;
                                                                                _model.forCategory = true;
                                                                                safeSetState(() {});
                                                                              },
                                                                              child: Icon(
                                                                                Icons.radio_button_off,
                                                                                color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                size: 24,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            FFLocalizations.of(context).getText(
                                                                              'o20jqgvl' /* % For category */,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  fontSize: 14,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              width: 5)),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Stack(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            0,
                                                                            -1),
                                                                    child: custom_widgets
                                                                        .ColumnChart(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      chartTitle:
                                                                          'Door to door evangelism',
                                                                      maleColor:
                                                                          Color(
                                                                              0xA01565C0),
                                                                      femaleColor:
                                                                          Color(
                                                                              0xA8D81B60),
                                                                      tooltipBackColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                      tooltipTextColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offblack,
                                                                      textOnBarsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      textOnBarsFontSize:
                                                                          13.0,
                                                                      xyLabelsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      chartTitleColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonActiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primary,
                                                                      buttonInactiveColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .paleOffBlack,
                                                                      activeDotColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .success,
                                                                      inactiveDotsColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      gridLinesColors:
                                                                          FlutterFlowTheme.of(context)
                                                                              .lebelText,
                                                                      xLabel:
                                                                          'Commitment status',
                                                                      yLabel:
                                                                          'Percentage',
                                                                      chartData: _model.forCategory ==
                                                                              true
                                                                          ? _model
                                                                              .doorToDoorNationalCategory
                                                                          : _model
                                                                              .doorToDoorNationalAllPresentation,
                                                                      seriesPerView:
                                                                          3,
                                                                      chartTitleFontSize:
                                                                          13.0,
                                                                      totalColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .totalColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    } else {
                                                      return wrapWithModel(
                                                        model: _model
                                                            .chartBeforeLoadingModel12,
                                                        updateCallback: () =>
                                                            safeSetState(() {}),
                                                        child:
                                                            ChartBeforeLoadingWidget(),
                                                      );
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.streetNationalAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.streetNationalLoaded ==
                                                  true)) {
                                            return Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 8, 16, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        false;
                                                                    _model.forCategory =
                                                                        true;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  false)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_off,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .paleOffBlack,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    '104c4zcw' /* % All presentation */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forCategory ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forCategory ==
                                                                  false)
                                                                Align(
                                                                  alignment:
                                                                      AlignmentDirectional(
                                                                          -1,
                                                                          0),
                                                                  child:
                                                                      InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onTap:
                                                                        () async {
                                                                      _model.forAllPresentations =
                                                                          false;
                                                                      _model.forCategory =
                                                                          true;
                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .radio_button_off,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .paleOffBlack,
                                                                      size: 24,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'xjj6z6py' /* % For category */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Stack(
                                                      children: [
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0, -1),
                                                          child: custom_widgets
                                                              .ColumnChart(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            chartTitle:
                                                                'Street evangelism',
                                                            maleColor: Color(
                                                                0xA01565C0),
                                                            femaleColor: Color(
                                                                0xA8D81B60),
                                                            tooltipBackColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                            tooltipTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            textOnBarsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            textOnBarsFontSize:
                                                                13.0,
                                                            xyLabelsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            chartTitleColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonActiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonInactiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .success,
                                                            inactiveDotsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            gridLinesColors:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            xLabel:
                                                                'Commitment status',
                                                            yLabel:
                                                                'Percentage',
                                                            chartData: _model
                                                                        .forCategory ==
                                                                    true
                                                                ? _model
                                                                    .streetNationalCategory
                                                                : _model
                                                                    .streetLocalChurchAllPresentation,
                                                            seriesPerView: 3,
                                                            chartTitleFontSize:
                                                                13.0,
                                                            totalColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .totalColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel13,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.maasscrusadeLocalChurchAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.mascrusadeNationalLoaded ==
                                                  true)) {
                                            return Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 8, 16, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        false;
                                                                    _model.forCategory =
                                                                        true;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  false)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_off,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .paleOffBlack,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'sb1ckr5c' /* % All presentations */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forCategory ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forCategory ==
                                                                  false)
                                                                Align(
                                                                  alignment:
                                                                      AlignmentDirectional(
                                                                          -1,
                                                                          0),
                                                                  child:
                                                                      InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onTap:
                                                                        () async {
                                                                      _model.forAllPresentations =
                                                                          false;
                                                                      _model.forCategory =
                                                                          true;
                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .radio_button_off,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .paleOffBlack,
                                                                      size: 24,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'l99erij2' /* % For  category */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Stack(
                                                      children: [
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0, -1),
                                                          child: custom_widgets
                                                              .ColumnChart(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            chartTitle:
                                                                'Mass crusade evangelism',
                                                            maleColor: Color(
                                                                0xA01565C0),
                                                            femaleColor: Color(
                                                                0xA8D81B60),
                                                            tooltipBackColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                            tooltipTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            textOnBarsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            textOnBarsFontSize:
                                                                13.0,
                                                            xyLabelsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            chartTitleColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonActiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonInactiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .success,
                                                            inactiveDotsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            gridLinesColors:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            xLabel:
                                                                'Commitment status',
                                                            yLabel:
                                                                'Percentage',
                                                            chartData: _model
                                                                        .forCategory ==
                                                                    true
                                                                ? _model
                                                                    .massscrusadeNationalCategory
                                                                : _model
                                                                    .massscrusadeNationalAllPresentation,
                                                            seriesPerView: 3,
                                                            chartTitleFontSize:
                                                                13.0,
                                                            totalColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .totalColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel14,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.mediaNationalAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.mediaNationalLoaded ==
                                                  true)) {
                                            return Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 8, 16, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        false;
                                                                    _model.forCategory =
                                                                        true;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  false)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_off,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .paleOffBlack,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'b0rs8qca' /* % All presentations */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forCategory ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forCategory ==
                                                                  false)
                                                                Align(
                                                                  alignment:
                                                                      AlignmentDirectional(
                                                                          -1,
                                                                          0),
                                                                  child:
                                                                      InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onTap:
                                                                        () async {
                                                                      _model.forAllPresentations =
                                                                          false;
                                                                      _model.forCategory =
                                                                          true;
                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .radio_button_off,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .paleOffBlack,
                                                                      size: 24,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    's1xc736g' /* % For  category */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Stack(
                                                      children: [
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0, -1),
                                                          child: custom_widgets
                                                              .ColumnChart(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            chartTitle:
                                                                'Media evangelism',
                                                            maleColor: Color(
                                                                0xA01565C0),
                                                            femaleColor: Color(
                                                                0xA8D81B60),
                                                            tooltipBackColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                            tooltipTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            textOnBarsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            textOnBarsFontSize:
                                                                13.0,
                                                            xyLabelsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            chartTitleColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonActiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonInactiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .success,
                                                            inactiveDotsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            gridLinesColors:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            xLabel:
                                                                'Commitment status',
                                                            yLabel:
                                                                'Percentage',
                                                            chartData: _model
                                                                        .forCategory ==
                                                                    true
                                                                ? _model
                                                                    .mediaNationalCategory
                                                                : _model
                                                                    .mediaNationalAllPresentation,
                                                            seriesPerView: 3,
                                                            chartTitleFontSize:
                                                                13.0,
                                                            totalColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .totalColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel15,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.visitorNationalAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.visitorNationalLoaded ==
                                                  true)) {
                                            return Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 8, 16, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        false;
                                                                    _model.forCategory =
                                                                        true;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  false)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_off,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .paleOffBlack,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    '9kaitm18' /* % All presentations */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forCategory ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forCategory ==
                                                                  false)
                                                                Align(
                                                                  alignment:
                                                                      AlignmentDirectional(
                                                                          -1,
                                                                          0),
                                                                  child:
                                                                      InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onTap:
                                                                        () async {
                                                                      _model.forAllPresentations =
                                                                          false;
                                                                      _model.forCategory =
                                                                          true;
                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .radio_button_off,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .paleOffBlack,
                                                                      size: 24,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'hqflxna9' /* % For  category */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Stack(
                                                      children: [
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0, -1),
                                                          child: custom_widgets
                                                              .ColumnChart(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            chartTitle:
                                                                'Visitor conversion evangelism',
                                                            maleColor: Color(
                                                                0xA01565C0),
                                                            femaleColor: Color(
                                                                0xA8D81B60),
                                                            tooltipBackColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                            tooltipTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            textOnBarsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            textOnBarsFontSize:
                                                                13.0,
                                                            xyLabelsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            chartTitleColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonActiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonInactiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .success,
                                                            inactiveDotsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            gridLinesColors:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            xLabel:
                                                                'Commitment status',
                                                            yLabel:
                                                                'Percentage',
                                                            chartData: _model
                                                                        .forCategory ==
                                                                    true
                                                                ? _model
                                                                    .visitorNationalCategory
                                                                : _model
                                                                    .visitorNationalAllPresentation,
                                                            seriesPerView: 3,
                                                            chartTitleFontSize:
                                                                13.0,
                                                            totalColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .totalColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel16,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.communityNationalAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.communityNationalLoaded ==
                                                  true)) {
                                            return Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 8, 16, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        false;
                                                                    _model.forCategory =
                                                                        true;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  false)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_off,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .paleOffBlack,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'pb2f623e' /* % All presentations */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forCategory ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forCategory ==
                                                                  false)
                                                                Align(
                                                                  alignment:
                                                                      AlignmentDirectional(
                                                                          -1,
                                                                          0),
                                                                  child:
                                                                      InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onTap:
                                                                        () async {
                                                                      _model.forAllPresentations =
                                                                          false;
                                                                      _model.forCategory =
                                                                          true;
                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .radio_button_off,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .paleOffBlack,
                                                                      size: 24,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    '760of2pi' /* % For  category */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Stack(
                                                      children: [
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0, -1),
                                                          child: custom_widgets
                                                              .ColumnChart(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            chartTitle:
                                                                'Community evangelism',
                                                            maleColor: Color(
                                                                0xA01565C0),
                                                            femaleColor: Color(
                                                                0xA8D81B60),
                                                            tooltipBackColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                            tooltipTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            textOnBarsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            textOnBarsFontSize:
                                                                13.0,
                                                            xyLabelsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            chartTitleColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonActiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonInactiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .success,
                                                            inactiveDotsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            gridLinesColors:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            xLabel:
                                                                'Commitment status',
                                                            yLabel:
                                                                'Percentage',
                                                            chartData: _model
                                                                        .forCategory ==
                                                                    true
                                                                ? _model
                                                                    .communityLocalChurchCategory
                                                                : _model
                                                                    .communityNationalAllPresentation,
                                                            seriesPerView: 3,
                                                            chartTitleFontSize:
                                                                13.0,
                                                            totalColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .totalColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel17,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                      Builder(
                                        builder: (context) {
                                          if (((_model.youthNationalAllPresentation
                                                      .isNotEmpty) ==
                                                  true) &&
                                              (_model.youthNationalLoaded ==
                                                  true)) {
                                            return Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                16, 8, 16, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        false;
                                                                    _model.forCategory =
                                                                        true;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forAllPresentations ==
                                                                  false)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_off,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .paleOffBlack,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'tv9yvmwj' /* % All presentations */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              if (_model
                                                                      .forCategory ==
                                                                  true)
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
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
                                                                    _model.forAllPresentations =
                                                                        true;
                                                                    _model.forCategory =
                                                                        false;
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .radio_button_checked,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    size: 24,
                                                                  ),
                                                                ),
                                                              if (_model
                                                                      .forCategory ==
                                                                  false)
                                                                Align(
                                                                  alignment:
                                                                      AlignmentDirectional(
                                                                          -1,
                                                                          0),
                                                                  child:
                                                                      InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onTap:
                                                                        () async {
                                                                      _model.forAllPresentations =
                                                                          false;
                                                                      _model.forCategory =
                                                                          true;
                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .radio_button_off,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .paleOffBlack,
                                                                      size: 24,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  FFLocalizations.of(
                                                                          context)
                                                                      .getText(
                                                                    'ha0h8a10' /*  % For  category */,
                                                                  ),
                                                                  style: FlutterFlowTheme.of(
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
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offblack,
                                                                        fontSize:
                                                                            14,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                ),
                                                              ),
                                                            ].divide(SizedBox(
                                                                width: 5)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Stack(
                                                      children: [
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0, -1),
                                                          child: custom_widgets
                                                              .ColumnChart(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            chartTitle:
                                                                'Youth evangelism',
                                                            maleColor: Color(
                                                                0xA01565C0),
                                                            femaleColor: Color(
                                                                0xA8D81B60),
                                                            tooltipBackColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                            tooltipTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            textOnBarsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            textOnBarsFontSize:
                                                                13.0,
                                                            xyLabelsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            chartTitleColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonActiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primary,
                                                            buttonInactiveColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .paleOffBlack,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .success,
                                                            inactiveDotsColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            gridLinesColors:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                            xLabel:
                                                                'Commitment status',
                                                            yLabel:
                                                                'Percentage',
                                                            chartData: _model
                                                                        .forCategory ==
                                                                    true
                                                                ? _model
                                                                    .youthNationalCategory
                                                                : _model
                                                                    .youthNationalAllPresentation,
                                                            seriesPerView: 3,
                                                            chartTitleFontSize:
                                                                13.0,
                                                            totalColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .totalColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return wrapWithModel(
                                              model: _model
                                                  .chartBeforeLoadingModel18,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ChartBeforeLoadingWidget(),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ].addToEnd(SizedBox(height: 18)),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
