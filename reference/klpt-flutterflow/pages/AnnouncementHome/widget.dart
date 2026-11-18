import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/library_request_shimmering_widget.dart';
import '/components/user_with_just_username_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:styled_divider/styled_divider.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import 'announcement_home_model.dart';
export 'announcement_home_model.dart';

class AnnouncementHomeWidget extends StatefulWidget {
  const AnnouncementHomeWidget({super.key});

  static String routeName = 'AnnouncementHome';
  static String routePath = 'AnnouncementHome';

  @override
  State<AnnouncementHomeWidget> createState() => _AnnouncementHomeWidgetState();
}

class _AnnouncementHomeWidgetState extends State<AnnouncementHomeWidget>
    with TickerProviderStateMixin {
  late AnnouncementHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AnnouncementHomeModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.getAnnouncements = await AnnouncementsCall.call();

      FFAppState().announcement = ((_model.getAnnouncements?.jsonBody ?? '')
              .toList()
              .map<AnnouncementStruct?>(AnnouncementStruct.maybeFromMap)
              .toList() as Iterable<AnnouncementStruct?>)
          .withoutNulls
          .toList()
          .cast<AnnouncementStruct>();
      safeSetState(() {});
      _model.isLoaded = true;
      safeSetState(() {});
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

    animationsMap.addAll({
      'containerOnPageLoadAnimation1': AnimationInfo(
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
      'containerOnPageLoadAnimation2': AnimationInfo(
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
            context.pushNamed(CreateAnnouncementWidget.routeName);
          },
          backgroundColor: FlutterFlowTheme.of(context).primary,
          elevation: 8,
          child: Icon(
            Icons.add_rounded,
            color: FlutterFlowTheme.of(context).offBlackWhite,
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
                      color: FlutterFlowTheme.of(context).primaryBackground,
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: Image.network(
                          'https://images.unsplash.com/photo-1512314889357-e157c22f938d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHNlYXJjaHwxfHxhbm5vdW5jZW1lbnR8ZW58MHx8fHwxNzUzOTQ1NzU0fDA&ixlib=rb-4.1.0&q=80&w=1080',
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                    context.pushNamed(HomePageWidget.routeName);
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
                                Text(
                                  FFLocalizations.of(context).getText(
                                    'zyyvr2vm' /* Announcements */,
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
                                        color: FlutterFlowTheme.of(context)
                                            .offBlackWhite,
                                        fontSize: 18,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .displaySmall
                                            .fontStyle,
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
                                          onChanged: (_) =>
                                              EasyDebounce.debounce(
                                            '_model.textController',
                                            Duration(milliseconds: 1000),
                                            () => safeSetState(() {}),
                                          ),
                                          autofocus: false,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            labelText:
                                                FFLocalizations.of(context)
                                                    .getText(
                                              '1bqvv9c6' /* Search item  here ... */,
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
                                              size: 18,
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
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .offBlackWhite,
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
                              ].divide(SizedBox(height: 6)),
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
              padding: EdgeInsetsDirectional.fromSTEB(0, 12, 0, 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: FFButtonWidget(
                      onPressed: () async {
                        _model.isBroadcasted = IsBroadcasted.no;
                        safeSetState(() {});
                      },
                      text: FFLocalizations.of(context).getText(
                        'e6uejisr' /* Local church */,
                      ),
                      options: FFButtonOptions(
                        height: 40,
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                        color: _model.isBroadcasted == IsBroadcasted.no
                            ? FlutterFlowTheme.of(context).primary
                            : FlutterFlowTheme.of(context).primaryBackground,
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
                              color: _model.isBroadcasted == IsBroadcasted.no
                                  ? FlutterFlowTheme.of(context)
                                      .primaryBackground
                                  : FlutterFlowTheme.of(context)
                                      .inactiveTextColor,
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontStyle,
                            ),
                        elevation: _model.isBroadcasted == IsBroadcasted.no
                            ? 4.0
                            : 0.0,
                        borderSide: BorderSide(
                          color: _model.isBroadcasted == IsBroadcasted.no
                              ? FlutterFlowTheme.of(context).primary
                              : FlutterFlowTheme.of(context).lineColor,
                        ),
                        borderRadius: BorderRadius.only(),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FFButtonWidget(
                      onPressed: () async {
                        _model.isBroadcasted = IsBroadcasted.yes;
                        safeSetState(() {});
                      },
                      text: FFLocalizations.of(context).getText(
                        'tnn9bkmx' /* Broadcasted  */,
                      ),
                      options: FFButtonOptions(
                        height: 40,
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                        color: _model.isBroadcasted == IsBroadcasted.yes
                            ? FlutterFlowTheme.of(context).primary
                            : FlutterFlowTheme.of(context).primaryBackground,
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
                              color: _model.isBroadcasted == IsBroadcasted.yes
                                  ? FlutterFlowTheme.of(context)
                                      .primaryBackground
                                  : FlutterFlowTheme.of(context)
                                      .inactiveTextColor,
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontStyle,
                            ),
                        elevation: _model.isBroadcasted == IsBroadcasted.yes
                            ? 4.0
                            : 0.0,
                        borderSide: BorderSide(
                          color: _model.isBroadcasted == IsBroadcasted.yes
                              ? FlutterFlowTheme.of(context).primary
                              : FlutterFlowTheme.of(context).lineColor,
                        ),
                        borderRadius: BorderRadius.only(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_model.isBroadcasted == IsBroadcasted.no) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.all;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange == DaysRange.all
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    5, 0, 5, 0),
                                            child: Text(
                                              FFLocalizations.of(context)
                                                  .getText(
                                                '2r3166f5' /* All */,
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
                                                    color: _model.daysRange ==
                                                            DaysRange.all
                                                        ? FlutterFlowTheme.of(
                                                                context)
                                                            .offBlackWhite
                                                        : FlutterFlowTheme.of(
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
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.today;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange == DaysRange.today
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              'bh4lgmc0' /* Today */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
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
                                                  color: _model.daysRange ==
                                                          DaysRange.today
                                                      ? FlutterFlowTheme.of(
                                                              context)
                                                          .offBlackWhite
                                                      : FlutterFlowTheme.of(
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.current_week;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange ==
                                              DaysRange.current_week
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              '00y03mcl' /* This week */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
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
                                                  color: _model.daysRange ==
                                                          DaysRange.current_week
                                                      ? FlutterFlowTheme.of(
                                                              context)
                                                          .offBlackWhite
                                                      : FlutterFlowTheme.of(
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.current_month;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange ==
                                              DaysRange.current_month
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              'jz9sneqg' /* This month */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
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
                                                  color: _model.daysRange ==
                                                          DaysRange
                                                              .current_month
                                                      ? FlutterFlowTheme.of(
                                                              context)
                                                          .offBlackWhite
                                                      : FlutterFlowTheme.of(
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ].divide(SizedBox(width: 18)),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            if (_model.daysRange == DaysRange.all)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'ol7cf1zg' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange.all) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                            if (_model.daysRange == DaysRange.today)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        '7etgrh3t' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange.today) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                            if (_model.daysRange == DaysRange.current_week)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'lr27m8dh' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange
                                                            .current_week) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                            if (_model.daysRange == DaysRange.current_month)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'zdq9caog' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange
                                                            .current_month) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                          ],
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .announcement
                                        .where((e) => e.visibility == 1)
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final announcementsLocal =
                                                FFAppState()
                                                    .announcement
                                                    .where((e) =>
                                                        e.visibility == 1)
                                                    .toList()
                                                    .sortedList(
                                                        keyOf: (e) => functions
                                                            .txtToTimestampp(
                                                                e.createdAt)!,
                                                        desc: false)
                                                    .toList();

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                12,
                                                0,
                                                44,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount:
                                                  announcementsLocal.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder: (context,
                                                  announcementsLocalIndex) {
                                                final announcementsLocalItem =
                                                    announcementsLocal[
                                                        announcementsLocalIndex];
                                                return Visibility(
                                                  visible: functions.searchItems(
                                                          announcementsLocalItem
                                                              .title,
                                                          _model.textController
                                                              .text) &&
                                                      (functions.returnTruIfDayIsWithinRange(
                                                              functions.txtToTimestampp(
                                                                  announcementsLocalItem
                                                                      .createdAt),
                                                              _model
                                                                  .daysRange) ==
                                                          true),
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 4,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Stack(
                                                        children: [
                                                          Container(
                                                            width:
                                                                double.infinity,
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
                                                                topRight: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomRight:
                                                                    Radius
                                                                        .circular(
                                                                            8),
                                                              ),
                                                            ),
                                                            child: Column(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Padding(
                                                                  padding: EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          0),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Expanded(
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 8),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Text(
                                                                                    dateTimeFormat(
                                                                                      "relative",
                                                                                      functions.txtToTimestampp(announcementsLocalItem.createdAt),
                                                                                      locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                    ),
                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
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
                                                                                  Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      StreamBuilder<List<AnnouncementViewsRow>>(
                                                                                        stream: _model.textSupabaseStream1 ??= SupaFlow.client
                                                                                            .from("announcement_views")
                                                                                            .stream(primaryKey: ['id'])
                                                                                            .eqOrNull(
                                                                                              'announcement_id',
                                                                                              announcementsLocalItem.id,
                                                                                            )
                                                                                            .map((list) => list.map((item) => AnnouncementViewsRow(item)).toList()),
                                                                                        builder: (context, snapshot) {
                                                                                          // Customize what your widget looks like when it's loading.
                                                                                          if (!snapshot.hasData) {
                                                                                            return Center(
                                                                                              child: SizedBox(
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
                                                                                          List<AnnouncementViewsRow> textAnnouncementViewsRowList = snapshot.data!;

                                                                                          return Text(
                                                                                            valueOrDefault<String>(
                                                                                              textAnnouncementViewsRowList.length.toString(),
                                                                                              '0',
                                                                                            ),
                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                ),
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                      Text(
                                                                                        FFLocalizations.of(context).getText(
                                                                                          'iuhp1wed' /* views */,
                                                                                        ),
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).offblack,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                      ),
                                                                                    ].divide(SizedBox(width: 4)),
                                                                                  ),
                                                                                ].divide(SizedBox(width: 8)),
                                                                              ),
                                                                            ),
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 4, 0, 0),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: Text(
                                                                                      announcementsLocalItem.title,
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            font: GoogleFonts.inter(
                                                                                              fontWeight: FontWeight.w500,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                            color: FlutterFlowTheme.of(context).primaryText,
                                                                                            fontSize: 14,
                                                                                            letterSpacing: 0.0,
                                                                                            fontWeight: FontWeight.w500,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ].divide(SizedBox(
                                                                        width:
                                                                            8)),
                                                                  ),
                                                                ),
                                                                StyledDivider(
                                                                  height: 1,
                                                                  thickness: 1,
                                                                  indent: 8,
                                                                  endIndent: 8,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .offblack,
                                                                  lineStyle:
                                                                      DividerLineStyle
                                                                          .dashed,
                                                                ),
                                                                Divider(
                                                                  height: 1,
                                                                  thickness: 1,
                                                                  indent: 8,
                                                                  endIndent: 8,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .offblack,
                                                                ),
                                                                Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .stretch,
                                                                  children: [
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              8,
                                                                              8,
                                                                              8,
                                                                              8),
                                                                      child:
                                                                          SingleChildScrollView(
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: InkWell(
                                                                                    splashColor: Colors.transparent,
                                                                                    focusColor: Colors.transparent,
                                                                                    hoverColor: Colors.transparent,
                                                                                    highlightColor: Colors.transparent,
                                                                                    onTap: () async {
                                                                                      _model.checkIfUserViewedAnnouncemnetLocal = await AnnouncementViewsTable().queryRows(
                                                                                        queryFn: (q) => q
                                                                                            .eqOrNull(
                                                                                              'announcement_id',
                                                                                              announcementsLocalItem.id,
                                                                                            )
                                                                                            .eqOrNull(
                                                                                              'user_id',
                                                                                              FFAppState().authUser.id,
                                                                                            ),
                                                                                      );
                                                                                      if ((_model.checkIfUserViewedAnnouncemnetLocal != null && (_model.checkIfUserViewedAnnouncemnetLocal)!.isNotEmpty) != true) {
                                                                                        _model.insertAnnouncementViewLocal = await AnnouncementViewsTable().insert({
                                                                                          'user_id': FFAppState().authUser.id,
                                                                                          'announcement_id': announcementsLocalItem.id,
                                                                                        });
                                                                                      }

                                                                                      safeSetState(() {});
                                                                                    },
                                                                                    child: custom_widgets.CustomReadMoreText(
                                                                                      width: double.infinity,
                                                                                      height: 100,
                                                                                      text: announcementsLocalItem.content,
                                                                                      trimLines: 8,
                                                                                      clickableTextColor: FlutterFlowTheme.of(context).secondary,
                                                                                      trimCollapsedText: FFLocalizations.of(context).getText(
                                                                                        'gsrozbp5' /* Read more */,
                                                                                      ),
                                                                                      trimExpandedText: FFLocalizations.of(context).getText(
                                                                                        '3xijnw0f' /* Read less */,
                                                                                      ),
                                                                                      fontSize: 14.0,
                                                                                      textColor: FlutterFlowTheme.of(context).offblack,
                                                                                      fontWeightValue: 300.0,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    if (((announcementsLocalItem.photos.isNotEmpty) ==
                                                                            true) ||
                                                                        ((announcementsLocalItem.pdfs.isNotEmpty) ==
                                                                            true))
                                                                      Padding(
                                                                        padding: EdgeInsetsDirectional.fromSTEB(
                                                                            8,
                                                                            0,
                                                                            8,
                                                                            8),
                                                                        child:
                                                                            Container(
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(8),
                                                                            border:
                                                                                Border.all(
                                                                              color: FlutterFlowTheme.of(context).lineColor,
                                                                            ),
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(8),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Column(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      Text(
                                                                                        FFLocalizations.of(context).getText(
                                                                                          'sckv9ghx' /* Attachments: */,
                                                                                        ),
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FontStyle.italic,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).offblack,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FontStyle.italic,
                                                                                            ),
                                                                                      ),
                                                                                      Builder(
                                                                                        builder: (context) {
                                                                                          final pdfsAnnouncements = announcementsLocalItem.pdfs.toList();

                                                                                          return SingleChildScrollView(
                                                                                            scrollDirection: Axis.horizontal,
                                                                                            child: Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: List.generate(pdfsAnnouncements.length, (pdfsAnnouncementsIndex) {
                                                                                                final pdfsAnnouncementsItem = pdfsAnnouncements[pdfsAnnouncementsIndex];
                                                                                                return InkWell(
                                                                                                  splashColor: Colors.transparent,
                                                                                                  focusColor: Colors.transparent,
                                                                                                  hoverColor: Colors.transparent,
                                                                                                  highlightColor: Colors.transparent,
                                                                                                  onTap: () async {
                                                                                                    context.pushNamed(
                                                                                                      ViewPdfUrlWidget.routeName,
                                                                                                      queryParameters: {
                                                                                                        'pdfLink': serializeParam(
                                                                                                          pdfsAnnouncementsItem,
                                                                                                          ParamType.String,
                                                                                                        ),
                                                                                                        'pdfTitle': serializeParam(
                                                                                                          functions.extractFileName(pdfsAnnouncementsItem),
                                                                                                          ParamType.String,
                                                                                                        ),
                                                                                                      }.withoutNulls,
                                                                                                    );
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    width: 165.15,
                                                                                                    decoration: BoxDecoration(
                                                                                                      color: FlutterFlowTheme.of(context).offSurface,
                                                                                                      borderRadius: BorderRadius.circular(6),
                                                                                                    ),
                                                                                                    child: Padding(
                                                                                                      padding: EdgeInsets.all(6),
                                                                                                      child: Row(
                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                        children: [
                                                                                                          Icon(
                                                                                                            Icons.picture_as_pdf_outlined,
                                                                                                            color: FlutterFlowTheme.of(context).offblack,
                                                                                                            size: 32,
                                                                                                          ),
                                                                                                          Expanded(
                                                                                                            child: Row(
                                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                                              children: [
                                                                                                                Expanded(
                                                                                                                  child: Text(
                                                                                                                    valueOrDefault<String>(
                                                                                                                      functions.extractFileName(pdfsAnnouncementsItem),
                                                                                                                      'Unknown',
                                                                                                                    ),
                                                                                                                    maxLines: 2,
                                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                          font: GoogleFonts.inter(
                                                                                                                            fontWeight: FontWeight.w500,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                                          fontSize: 13,
                                                                                                                          letterSpacing: 0.0,
                                                                                                                          fontWeight: FontWeight.w500,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              ],
                                                                                                            ),
                                                                                                          ),
                                                                                                        ].divide(SizedBox(width: 8)),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                );
                                                                                              }).divide(SizedBox(width: 12)).addToEnd(SizedBox(width: 44)),
                                                                                            ),
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                      Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
                                                                                        child: Builder(
                                                                                          builder: (context) {
                                                                                            final photosAnnouncements = announcementsLocalItem.photos.toList();

                                                                                            return SingleChildScrollView(
                                                                                              scrollDirection: Axis.horizontal,
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: List.generate(photosAnnouncements.length, (photosAnnouncementsIndex) {
                                                                                                  final photosAnnouncementsItem = photosAnnouncements[photosAnnouncementsIndex];
                                                                                                  return InkWell(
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
                                                                                                            image: OctoImage(
                                                                                                              placeholderBuilder: (_) {
                                                                                                                final blurHash = photosAnnouncementsItem.bashString;

                                                                                                                if (!validateBlurhash(blurHash)) {
                                                                                                                  return const SizedBox.shrink();
                                                                                                                }
                                                                                                                return SizedBox.expand(
                                                                                                                  child: Image(
                                                                                                                    image: BlurHashImage(blurHash),
                                                                                                                    fit: BoxFit.cover,
                                                                                                                  ),
                                                                                                                );
                                                                                                              },
                                                                                                              image: NetworkImage(
                                                                                                                valueOrDefault<String>(
                                                                                                                  photosAnnouncementsItem.imageUrl,
                                                                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png',
                                                                                                                ),
                                                                                                              ),
                                                                                                              fit: BoxFit.contain,
                                                                                                            ),
                                                                                                            allowRotation: false,
                                                                                                            tag: valueOrDefault<String>(
                                                                                                              photosAnnouncementsItem.imageUrl,
                                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png' + '$photosAnnouncementsIndex',
                                                                                                            ),
                                                                                                            useHeroAnimation: true,
                                                                                                          ),
                                                                                                        ),
                                                                                                      );
                                                                                                    },
                                                                                                    child: Hero(
                                                                                                      tag: valueOrDefault<String>(
                                                                                                        photosAnnouncementsItem.imageUrl,
                                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png' + '$photosAnnouncementsIndex',
                                                                                                      ),
                                                                                                      transitionOnUserGestures: true,
                                                                                                      child: ClipRRect(
                                                                                                        borderRadius: BorderRadius.circular(8),
                                                                                                        child: OctoImage(
                                                                                                          placeholderBuilder: (_) {
                                                                                                            final blurHash = photosAnnouncementsItem.bashString;

                                                                                                            if (!validateBlurhash(blurHash)) {
                                                                                                              return const SizedBox.shrink();
                                                                                                            }
                                                                                                            return SizedBox.expand(
                                                                                                              child: Image(
                                                                                                                image: BlurHashImage(blurHash),
                                                                                                                fit: BoxFit.cover,
                                                                                                              ),
                                                                                                            );
                                                                                                          },
                                                                                                          image: NetworkImage(
                                                                                                            valueOrDefault<String>(
                                                                                                              photosAnnouncementsItem.imageUrl,
                                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png',
                                                                                                            ),
                                                                                                          ),
                                                                                                          width: 60,
                                                                                                          height: 60,
                                                                                                          fit: BoxFit.cover,
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  );
                                                                                                }).divide(SizedBox(width: 12)).addToEnd(SizedBox(width: 44)),
                                                                                              ),
                                                                                            );
                                                                                          },
                                                                                        ),
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 8)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offSurface,
                                                                        borderRadius:
                                                                            BorderRadius.only(
                                                                          bottomLeft:
                                                                              Radius.circular(12),
                                                                          bottomRight:
                                                                              Radius.circular(12),
                                                                        ),
                                                                      ),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Container(
                                                                              decoration: BoxDecoration(
                                                                                color: FlutterFlowTheme.of(context).offSurface,
                                                                                borderRadius: BorderRadius.only(
                                                                                  bottomLeft: Radius.circular(8),
                                                                                  bottomRight: Radius.circular(8),
                                                                                ),
                                                                              ),
                                                                              child: Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                                  children: [
                                                                                    UserWithJustUsernameWidget(
                                                                                      key: Key('Keyob9_${announcementsLocalIndex}_of_${announcementsLocal.length}'),
                                                                                      userId: announcementsLocalItem.createdBy,
                                                                                    ),
                                                                                    Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            context.pushNamed(
                                                                                              EditAnnouncementWidget.routeName,
                                                                                              queryParameters: {
                                                                                                'visibility': serializeParam(
                                                                                                  announcementsLocalItem.visibility,
                                                                                                  ParamType.int,
                                                                                                ),
                                                                                                'title': serializeParam(
                                                                                                  announcementsLocalItem.title,
                                                                                                  ParamType.String,
                                                                                                ),
                                                                                                'content': serializeParam(
                                                                                                  announcementsLocalItem.content,
                                                                                                  ParamType.String,
                                                                                                ),
                                                                                                'pdfs': serializeParam(
                                                                                                  announcementsLocalItem.pdfs,
                                                                                                  ParamType.String,
                                                                                                  isList: true,
                                                                                                ),
                                                                                                'photos': serializeParam(
                                                                                                  announcementsLocalItem.photos,
                                                                                                  ParamType.DataStruct,
                                                                                                  isList: true,
                                                                                                ),
                                                                                                'announcementId': serializeParam(
                                                                                                  announcementsLocalItem.id,
                                                                                                  ParamType.int,
                                                                                                ),
                                                                                              }.withoutNulls,
                                                                                            );
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                              shape: BoxShape.circle,
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(6),
                                                                                              child: Icon(
                                                                                                Icons.edit,
                                                                                                color: FlutterFlowTheme.of(context).offblack,
                                                                                                size: 24,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            var confirmDialogResponse = await showDialog<bool>(
                                                                                                  context: context,
                                                                                                  builder: (alertDialogContext) {
                                                                                                    return AlertDialog(
                                                                                                      title: Text('Delete  announcement'),
                                                                                                      content: Text('Do you want to delete this announcement'),
                                                                                                      actions: [
                                                                                                        TextButton(
                                                                                                          onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                          child: Text('No'),
                                                                                                        ),
                                                                                                        TextButton(
                                                                                                          onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                          child: Text('Yes'),
                                                                                                        ),
                                                                                                      ],
                                                                                                    );
                                                                                                  },
                                                                                                ) ??
                                                                                                false;
                                                                                            if (confirmDialogResponse) {
                                                                                              for (int loop1Index = 0; loop1Index < announcementsLocalItem.photos.length; loop1Index++) {
                                                                                                final currentLoop1Item = announcementsLocalItem.photos[loop1Index];
                                                                                                await deleteSupabaseFileFromPublicUrl(currentLoop1Item.imageUrl);
                                                                                              }
                                                                                              for (int loop2Index = 0; loop2Index < announcementsLocalItem.pdfs.length; loop2Index++) {
                                                                                                final currentLoop2Item = announcementsLocalItem.pdfs[loop2Index];
                                                                                                await deleteSupabaseFileFromPublicUrl(currentLoop2Item);
                                                                                              }
                                                                                              await AnnouncementsTable().delete(
                                                                                                matchingRows: (rows) => rows.eqOrNull(
                                                                                                  'id',
                                                                                                  announcementsLocalItem.id,
                                                                                                ),
                                                                                              );
                                                                                              _model.getAnnouncements1b = await AnnouncementsCall.call();

                                                                                              FFAppState().announcement = ((_model.getAnnouncements?.jsonBody ?? '').toList().map<AnnouncementStruct?>(AnnouncementStruct.maybeFromMap).toList() as Iterable<AnnouncementStruct?>).withoutNulls.toList().cast<AnnouncementStruct>();
                                                                                              safeSetState(() {});
                                                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                                                SnackBar(
                                                                                                  content: Text(
                                                                                                    'Announcement deleted',
                                                                                                    style: TextStyle(
                                                                                                      color: FlutterFlowTheme.of(context).success,
                                                                                                    ),
                                                                                                  ),
                                                                                                  duration: Duration(milliseconds: 4000),
                                                                                                  backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                                ),
                                                                                              );
                                                                                            }

                                                                                            safeSetState(() {});
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                              shape: BoxShape.circle,
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(6),
                                                                                              child: Icon(
                                                                                                Icons.delete_forever,
                                                                                                color: FlutterFlowTheme.of(context).offblack,
                                                                                                size: 24,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ].divide(SizedBox(width: 12)),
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
                                                              ].divide(SizedBox(
                                                                  height: 4)),
                                                            ),
                                                          ).animateOnPageLoad(
                                                              animationsMap[
                                                                  'containerOnPageLoadAnimation1']!),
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
                                    } else if (!(FFAppState()
                                            .announcement
                                            .where((e) => e.visibility == 1)
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel1,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_none,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 45,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'kr59dokt' /* No  announcement */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '64ydd7u7' /* Once updated ,announcement wil... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 16, 16, 0),
                                        child: wrapWithModel(
                                          model: _model
                                              .libraryRequestShimmeringModel1,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child:
                                              LibraryRequestShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ].divide(SizedBox(height: 8)),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.all;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange == DaysRange.all
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    5, 0, 5, 0),
                                            child: Text(
                                              FFLocalizations.of(context)
                                                  .getText(
                                                'lan7py86' /* All */,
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
                                                    color: _model.daysRange ==
                                                            DaysRange.all
                                                        ? FlutterFlowTheme.of(
                                                                context)
                                                            .offBlackWhite
                                                        : FlutterFlowTheme.of(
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
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.today;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange == DaysRange.today
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              'o0jdt83q' /* Today */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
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
                                                  color: _model.daysRange ==
                                                          DaysRange.today
                                                      ? FlutterFlowTheme.of(
                                                              context)
                                                          .offBlackWhite
                                                      : FlutterFlowTheme.of(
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.current_week;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange ==
                                              DaysRange.current_week
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              'x4uyg5or' /* This week */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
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
                                                  color: _model.daysRange ==
                                                          DaysRange.current_week
                                                      ? FlutterFlowTheme.of(
                                                              context)
                                                          .offBlackWhite
                                                      : FlutterFlowTheme.of(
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.daysRange = DaysRange.current_month;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.daysRange ==
                                              DaysRange.current_month
                                          ? FlutterFlowTheme.of(context)
                                              .secondary
                                          : FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              'ainkppgn' /* This month */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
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
                                                  color: _model.daysRange ==
                                                          DaysRange
                                                              .current_month
                                                      ? FlutterFlowTheme.of(
                                                              context)
                                                          .offBlackWhite
                                                      : FlutterFlowTheme.of(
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ].divide(SizedBox(width: 18)),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            if (_model.daysRange == DaysRange.all)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'fx0tpcto' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange.all) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                            if (_model.daysRange == DaysRange.today)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'fpcb5d3p' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange.today) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                            if (_model.daysRange == DaysRange.current_week)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'ku8q2ryf' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange
                                                            .current_week) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                            if (_model.daysRange == DaysRange.current_month)
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16, 0, 16, 0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      FFLocalizations.of(context).getText(
                                        'jsxunpfl' /* Total: */,
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .offblack,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        FFAppState()
                                            .announcement
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (functions.returnTruIfDayIsWithinRange(
                                                        functions
                                                            .txtToTimestampp(
                                                                e.createdAt),
                                                        DaysRange
                                                            .current_month) ==
                                                    true))
                                            .toList()
                                            .length
                                            .toString(),
                                        '0',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ].divide(SizedBox(width: 8)),
                                ),
                              ),
                          ],
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .announcement
                                        .where((e) => e.visibility != 1)
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final announcementsBroadcasted =
                                                FFAppState()
                                                    .announcement
                                                    .where((e) =>
                                                        e.visibility != 1)
                                                    .toList()
                                                    .sortedList(
                                                        keyOf: (e) => functions
                                                            .txtToTimestampp(
                                                                e.createdAt)!,
                                                        desc: false)
                                                    .toList();

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                12,
                                                0,
                                                44,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount:
                                                  announcementsBroadcasted
                                                      .length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder: (context,
                                                  announcementsBroadcastedIndex) {
                                                final announcementsBroadcastedItem =
                                                    announcementsBroadcasted[
                                                        announcementsBroadcastedIndex];
                                                return Visibility(
                                                  visible: functions.searchItems(
                                                          announcementsBroadcastedItem
                                                              .title,
                                                          _model.textController
                                                              .text) &&
                                                      (functions.returnTruIfDayIsWithinRange(
                                                              functions.txtToTimestampp(
                                                                  announcementsBroadcastedItem
                                                                      .createdAt),
                                                              _model
                                                                  .daysRange) ==
                                                          true),
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 4,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Stack(
                                                        children: [
                                                          Container(
                                                            width:
                                                                double.infinity,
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
                                                                topRight: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        8),
                                                                bottomRight:
                                                                    Radius
                                                                        .circular(
                                                                            8),
                                                              ),
                                                            ),
                                                            child: Column(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Padding(
                                                                  padding: EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          0),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Expanded(
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 8),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Text(
                                                                                    dateTimeFormat(
                                                                                      "relative",
                                                                                      functions.txtToTimestampp(announcementsBroadcastedItem.createdAt),
                                                                                      locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                    ),
                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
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
                                                                                  StreamBuilder<List<AnnouncementViewsRow>>(
                                                                                    stream: _model.textSupabaseStream2 ??= SupaFlow.client
                                                                                        .from("announcement_views")
                                                                                        .stream(primaryKey: ['id'])
                                                                                        .eqOrNull(
                                                                                          'announcement_id',
                                                                                          announcementsBroadcastedItem.id,
                                                                                        )
                                                                                        .map((list) => list.map((item) => AnnouncementViewsRow(item)).toList()),
                                                                                    builder: (context, snapshot) {
                                                                                      // Customize what your widget looks like when it's loading.
                                                                                      if (!snapshot.hasData) {
                                                                                        return Center(
                                                                                          child: SizedBox(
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
                                                                                      List<AnnouncementViewsRow> textAnnouncementViewsRowList = snapshot.data!;

                                                                                      return Text(
                                                                                        '${valueOrDefault<String>(
                                                                                          formatNumber(
                                                                                            textAnnouncementViewsRowList.length,
                                                                                            formatType: FormatType.decimal,
                                                                                            decimalType: DecimalType.automatic,
                                                                                          ),
                                                                                          '0',
                                                                                        )}  Views',
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).offblack,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                      );
                                                                                    },
                                                                                  ),
                                                                                ].divide(SizedBox(width: 8)),
                                                                              ),
                                                                            ),
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 4, 0, 0),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: Text(
                                                                                      announcementsBroadcastedItem.title,
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            font: GoogleFonts.inter(
                                                                                              fontWeight: FontWeight.w500,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                            color: FlutterFlowTheme.of(context).primaryText,
                                                                                            fontSize: 14,
                                                                                            letterSpacing: 0.0,
                                                                                            fontWeight: FontWeight.w500,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ].divide(SizedBox(
                                                                        width:
                                                                            8)),
                                                                  ),
                                                                ),
                                                                StyledDivider(
                                                                  height: 1,
                                                                  thickness: 1,
                                                                  indent: 8,
                                                                  endIndent: 8,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .offblack,
                                                                  lineStyle:
                                                                      DividerLineStyle
                                                                          .dashed,
                                                                ),
                                                                Divider(
                                                                  height: 1,
                                                                  thickness: 1,
                                                                  indent: 8,
                                                                  endIndent: 8,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .offblack,
                                                                ),
                                                                Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .stretch,
                                                                  children: [
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              8,
                                                                              8,
                                                                              8,
                                                                              8),
                                                                      child:
                                                                          SingleChildScrollView(
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: InkWell(
                                                                                    splashColor: Colors.transparent,
                                                                                    focusColor: Colors.transparent,
                                                                                    hoverColor: Colors.transparent,
                                                                                    highlightColor: Colors.transparent,
                                                                                    onTap: () async {
                                                                                      _model.checkIfUserViewedAnnouncemnet1 = await AnnouncementViewsTable().queryRows(
                                                                                        queryFn: (q) => q
                                                                                            .eqOrNull(
                                                                                              'announcement_id',
                                                                                              announcementsBroadcastedItem.id,
                                                                                            )
                                                                                            .eqOrNull(
                                                                                              'user_id',
                                                                                              FFAppState().authUser.id,
                                                                                            ),
                                                                                      );
                                                                                      if ((_model.checkIfUserViewedAnnouncemnet1 != null && (_model.checkIfUserViewedAnnouncemnet1)!.isNotEmpty) != true) {
                                                                                        _model.insertAnnouncementView = await AnnouncementViewsTable().insert({
                                                                                          'user_id': FFAppState().authUser.id,
                                                                                          'announcement_id': announcementsBroadcastedItem.id,
                                                                                        });
                                                                                      }

                                                                                      safeSetState(() {});
                                                                                    },
                                                                                    child: custom_widgets.CustomReadMoreText(
                                                                                      width: double.infinity,
                                                                                      height: 100,
                                                                                      text: announcementsBroadcastedItem.content,
                                                                                      trimLines: 8,
                                                                                      clickableTextColor: FlutterFlowTheme.of(context).secondary,
                                                                                      trimCollapsedText: FFLocalizations.of(context).getText(
                                                                                        '5uzdwb53' /* Read more */,
                                                                                      ),
                                                                                      trimExpandedText: FFLocalizations.of(context).getText(
                                                                                        'ajd6lm0j' /* Read less */,
                                                                                      ),
                                                                                      fontSize: 14.0,
                                                                                      textColor: FlutterFlowTheme.of(context).offblack,
                                                                                      fontWeightValue: 300.0,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    if (((announcementsBroadcastedItem.pdfs.isNotEmpty) ==
                                                                            true) ||
                                                                        ((announcementsBroadcastedItem.photos.isNotEmpty) ==
                                                                            true))
                                                                      Padding(
                                                                        padding: EdgeInsetsDirectional.fromSTEB(
                                                                            8,
                                                                            0,
                                                                            8,
                                                                            8),
                                                                        child:
                                                                            Container(
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(8),
                                                                            border:
                                                                                Border.all(
                                                                              color: FlutterFlowTheme.of(context).lineColor,
                                                                            ),
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(8),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Column(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      Text(
                                                                                        FFLocalizations.of(context).getText(
                                                                                          '62urybw4' /* Attachments: */,
                                                                                        ),
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FontStyle.italic,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).offblack,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FontStyle.italic,
                                                                                            ),
                                                                                      ),
                                                                                      if ((announcementsBroadcastedItem.pdfs.isNotEmpty) == true)
                                                                                        Builder(
                                                                                          builder: (context) {
                                                                                            final pdfsAnnouncements = announcementsBroadcastedItem.pdfs.toList();

                                                                                            return SingleChildScrollView(
                                                                                              scrollDirection: Axis.horizontal,
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: List.generate(pdfsAnnouncements.length, (pdfsAnnouncementsIndex) {
                                                                                                  final pdfsAnnouncementsItem = pdfsAnnouncements[pdfsAnnouncementsIndex];
                                                                                                  return InkWell(
                                                                                                    splashColor: Colors.transparent,
                                                                                                    focusColor: Colors.transparent,
                                                                                                    hoverColor: Colors.transparent,
                                                                                                    highlightColor: Colors.transparent,
                                                                                                    onTap: () async {
                                                                                                      context.pushNamed(
                                                                                                        ViewPdfUrlWidget.routeName,
                                                                                                        queryParameters: {
                                                                                                          'pdfLink': serializeParam(
                                                                                                            pdfsAnnouncementsItem,
                                                                                                            ParamType.String,
                                                                                                          ),
                                                                                                          'pdfTitle': serializeParam(
                                                                                                            functions.extractFileName(pdfsAnnouncementsItem),
                                                                                                            ParamType.String,
                                                                                                          ),
                                                                                                        }.withoutNulls,
                                                                                                      );
                                                                                                    },
                                                                                                    child: Container(
                                                                                                      width: 165.15,
                                                                                                      decoration: BoxDecoration(
                                                                                                        color: FlutterFlowTheme.of(context).offSurface,
                                                                                                        borderRadius: BorderRadius.circular(6),
                                                                                                      ),
                                                                                                      child: Padding(
                                                                                                        padding: EdgeInsets.all(6),
                                                                                                        child: Row(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Icon(
                                                                                                              Icons.picture_as_pdf_outlined,
                                                                                                              color: FlutterFlowTheme.of(context).offblack,
                                                                                                              size: 32,
                                                                                                            ),
                                                                                                            Expanded(
                                                                                                              child: Row(
                                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                                children: [
                                                                                                                  Expanded(
                                                                                                                    child: Text(
                                                                                                                      valueOrDefault<String>(
                                                                                                                        functions.extractFileName(pdfsAnnouncementsItem),
                                                                                                                        'Unknown',
                                                                                                                      ),
                                                                                                                      maxLines: 2,
                                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                            font: GoogleFonts.inter(
                                                                                                                              fontWeight: FontWeight.w500,
                                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                            ),
                                                                                                                            color: FlutterFlowTheme.of(context).offblack,
                                                                                                                            fontSize: 13,
                                                                                                                            letterSpacing: 0.0,
                                                                                                                            fontWeight: FontWeight.w500,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                    ),
                                                                                                                  ),
                                                                                                                ],
                                                                                                              ),
                                                                                                            ),
                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  );
                                                                                                }).divide(SizedBox(width: 12)).addToEnd(SizedBox(width: 44)),
                                                                                              ),
                                                                                            );
                                                                                          },
                                                                                        ),
                                                                                      if ((announcementsBroadcastedItem.photos.isNotEmpty) == true)
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
                                                                                          child: Builder(
                                                                                            builder: (context) {
                                                                                              final photosAnnouncements = announcementsBroadcastedItem.photos.toList();

                                                                                              return SingleChildScrollView(
                                                                                                scrollDirection: Axis.horizontal,
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: List.generate(photosAnnouncements.length, (photosAnnouncementsIndex) {
                                                                                                    final photosAnnouncementsItem = photosAnnouncements[photosAnnouncementsIndex];
                                                                                                    return InkWell(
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
                                                                                                              image: OctoImage(
                                                                                                                placeholderBuilder: (_) {
                                                                                                                  final blurHash = photosAnnouncementsItem.bashString;

                                                                                                                  if (!validateBlurhash(blurHash)) {
                                                                                                                    return const SizedBox.shrink();
                                                                                                                  }
                                                                                                                  return SizedBox.expand(
                                                                                                                    child: Image(
                                                                                                                      image: BlurHashImage(blurHash),
                                                                                                                      fit: BoxFit.cover,
                                                                                                                    ),
                                                                                                                  );
                                                                                                                },
                                                                                                                image: NetworkImage(
                                                                                                                  valueOrDefault<String>(
                                                                                                                    photosAnnouncementsItem.imageUrl,
                                                                                                                    'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png',
                                                                                                                  ),
                                                                                                                ),
                                                                                                                fit: BoxFit.contain,
                                                                                                              ),
                                                                                                              allowRotation: false,
                                                                                                              tag: valueOrDefault<String>(
                                                                                                                photosAnnouncementsItem.imageUrl,
                                                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png' + '$photosAnnouncementsIndex',
                                                                                                              ),
                                                                                                              useHeroAnimation: true,
                                                                                                            ),
                                                                                                          ),
                                                                                                        );
                                                                                                      },
                                                                                                      child: Hero(
                                                                                                        tag: valueOrDefault<String>(
                                                                                                          photosAnnouncementsItem.imageUrl,
                                                                                                          'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png' + '$photosAnnouncementsIndex',
                                                                                                        ),
                                                                                                        transitionOnUserGestures: true,
                                                                                                        child: ClipRRect(
                                                                                                          borderRadius: BorderRadius.circular(8),
                                                                                                          child: OctoImage(
                                                                                                            placeholderBuilder: (_) {
                                                                                                              final blurHash = photosAnnouncementsItem.bashString;

                                                                                                              if (!validateBlurhash(blurHash)) {
                                                                                                                return const SizedBox.shrink();
                                                                                                              }
                                                                                                              return SizedBox.expand(
                                                                                                                child: Image(
                                                                                                                  image: BlurHashImage(blurHash),
                                                                                                                  fit: BoxFit.cover,
                                                                                                                ),
                                                                                                              );
                                                                                                            },
                                                                                                            image: NetworkImage(
                                                                                                              valueOrDefault<String>(
                                                                                                                photosAnnouncementsItem.imageUrl,
                                                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png',
                                                                                                              ),
                                                                                                            ),
                                                                                                            width: 60,
                                                                                                            height: 60,
                                                                                                            fit: BoxFit.cover,
                                                                                                          ),
                                                                                                        ),
                                                                                                      ),
                                                                                                    );
                                                                                                  }).divide(SizedBox(width: 12)).addToEnd(SizedBox(width: 44)),
                                                                                                ),
                                                                                              );
                                                                                            },
                                                                                          ),
                                                                                        ),
                                                                                    ].divide(SizedBox(height: 8)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .offSurface,
                                                                        borderRadius:
                                                                            BorderRadius.only(
                                                                          bottomLeft:
                                                                              Radius.circular(12),
                                                                          bottomRight:
                                                                              Radius.circular(12),
                                                                        ),
                                                                      ),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Container(
                                                                              decoration: BoxDecoration(
                                                                                color: FlutterFlowTheme.of(context).offSurface,
                                                                                borderRadius: BorderRadius.only(
                                                                                  bottomLeft: Radius.circular(8),
                                                                                  bottomRight: Radius.circular(8),
                                                                                ),
                                                                              ),
                                                                              child: Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                                  children: [
                                                                                    UserWithJustUsernameWidget(
                                                                                      key: Key('Keyynl_${announcementsBroadcastedIndex}_of_${announcementsBroadcasted.length}'),
                                                                                      userId: announcementsBroadcastedItem.createdBy,
                                                                                    ),
                                                                                    Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            context.pushNamed(
                                                                                              EditAnnouncementWidget.routeName,
                                                                                              queryParameters: {
                                                                                                'visibility': serializeParam(
                                                                                                  announcementsBroadcastedItem.visibility,
                                                                                                  ParamType.int,
                                                                                                ),
                                                                                                'title': serializeParam(
                                                                                                  announcementsBroadcastedItem.title,
                                                                                                  ParamType.String,
                                                                                                ),
                                                                                                'content': serializeParam(
                                                                                                  announcementsBroadcastedItem.content,
                                                                                                  ParamType.String,
                                                                                                ),
                                                                                                'pdfs': serializeParam(
                                                                                                  announcementsBroadcastedItem.pdfs,
                                                                                                  ParamType.String,
                                                                                                  isList: true,
                                                                                                ),
                                                                                                'photos': serializeParam(
                                                                                                  announcementsBroadcastedItem.photos,
                                                                                                  ParamType.DataStruct,
                                                                                                  isList: true,
                                                                                                ),
                                                                                                'announcementId': serializeParam(
                                                                                                  announcementsBroadcastedItem.id,
                                                                                                  ParamType.int,
                                                                                                ),
                                                                                              }.withoutNulls,
                                                                                            );
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                              shape: BoxShape.circle,
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(6),
                                                                                              child: Icon(
                                                                                                Icons.edit,
                                                                                                color: FlutterFlowTheme.of(context).offblack,
                                                                                                size: 24,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            var confirmDialogResponse = await showDialog<bool>(
                                                                                                  context: context,
                                                                                                  builder: (alertDialogContext) {
                                                                                                    return AlertDialog(
                                                                                                      title: Text('Delete  announcement'),
                                                                                                      content: Text('Do you want to delete this announcement'),
                                                                                                      actions: [
                                                                                                        TextButton(
                                                                                                          onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                          child: Text('No'),
                                                                                                        ),
                                                                                                        TextButton(
                                                                                                          onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                          child: Text('Yes'),
                                                                                                        ),
                                                                                                      ],
                                                                                                    );
                                                                                                  },
                                                                                                ) ??
                                                                                                false;
                                                                                            if (confirmDialogResponse) {
                                                                                              for (int loop1Index = 0; loop1Index < announcementsBroadcastedItem.photos.length; loop1Index++) {
                                                                                                final currentLoop1Item = announcementsBroadcastedItem.photos[loop1Index];
                                                                                                await deleteSupabaseFileFromPublicUrl(currentLoop1Item.imageUrl);
                                                                                              }
                                                                                              for (int loop2Index = 0; loop2Index < announcementsBroadcastedItem.pdfs.length; loop2Index++) {
                                                                                                final currentLoop2Item = announcementsBroadcastedItem.pdfs[loop2Index];
                                                                                                await deleteSupabaseFileFromPublicUrl(currentLoop2Item);
                                                                                              }
                                                                                              await AnnouncementsTable().delete(
                                                                                                matchingRows: (rows) => rows.eqOrNull(
                                                                                                  'id',
                                                                                                  announcementsBroadcastedItem.id,
                                                                                                ),
                                                                                              );
                                                                                              _model.getAnnouncements1l = await AnnouncementsCall.call();

                                                                                              FFAppState().announcement = ((_model.getAnnouncements?.jsonBody ?? '').toList().map<AnnouncementStruct?>(AnnouncementStruct.maybeFromMap).toList() as Iterable<AnnouncementStruct?>).withoutNulls.toList().cast<AnnouncementStruct>();
                                                                                              safeSetState(() {});
                                                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                                                SnackBar(
                                                                                                  content: Text(
                                                                                                    'Announcement deleted',
                                                                                                    style: TextStyle(
                                                                                                      color: FlutterFlowTheme.of(context).success,
                                                                                                    ),
                                                                                                  ),
                                                                                                  duration: Duration(milliseconds: 4000),
                                                                                                  backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                                ),
                                                                                              );
                                                                                            }

                                                                                            safeSetState(() {});
                                                                                          },
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                              shape: BoxShape.circle,
                                                                                            ),
                                                                                            child: Padding(
                                                                                              padding: EdgeInsets.all(6),
                                                                                              child: Icon(
                                                                                                Icons.delete_forever,
                                                                                                color: FlutterFlowTheme.of(context).offblack,
                                                                                                size: 24,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ].divide(SizedBox(width: 12)),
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
                                                              ].divide(SizedBox(
                                                                  height: 4)),
                                                            ),
                                                          ).animateOnPageLoad(
                                                              animationsMap[
                                                                  'containerOnPageLoadAnimation2']!),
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
                                    } else if (!(FFAppState()
                                            .announcement
                                            .where((e) => e.visibility != 1)
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel2,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_none,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 45,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'k6ezfu8n' /* No Broadcasted announcement */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '81cwu74q' /* Once updated, broadcasted anno... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 16, 16, 0),
                                        child: wrapWithModel(
                                          model: _model
                                              .libraryRequestShimmeringModel2,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child:
                                              LibraryRequestShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ].divide(SizedBox(height: 8)),
                          ),
                        ),
                      ],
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
