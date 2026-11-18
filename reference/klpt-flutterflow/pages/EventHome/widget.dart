import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/event/shimmer_local_church_events/shimmer_local_church_events_widget.dart';
import '/event/shimmering_broadcasted_events/shimmering_broadcasted_events_widget.dart';
import '/flutter_flow/flutter_flow_button_tabbar.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

import 'event_home_model.dart';
export 'event_home_model.dart';

class EventHomeWidget extends StatefulWidget {
  const EventHomeWidget({super.key});

  static String routeName = 'EventHome';
  static String routePath = 'eventHome';

  @override
  State<EventHomeWidget> createState() => _EventHomeWidgetState();
}

class _EventHomeWidgetState extends State<EventHomeWidget>
    with TickerProviderStateMixin {
  late EventHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EventHomeModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        Future(() async {
          _model.getAllEvents = await EventsCall.call();

          FFAppState().events = ((_model.getAllEvents?.jsonBody ?? '')
                  .toList()
                  .map<EventViewsStruct?>(EventViewsStruct.maybeFromMap)
                  .toList() as Iterable<EventViewsStruct?>)
              .withoutNulls
              .toList()
              .cast<EventViewsStruct>();
          safeSetState(() {});
        }),
        Future(() async {
          _model.eventAttendancyResponce =
              await EventAttendancyResponceCall.call();

          FFAppState().eventAttendancyResponce =
              ((_model.eventAttendancyResponce?.jsonBody ?? '')
                      .toList()
                      .map<EventAttendancyResponceStruct?>(
                          EventAttendancyResponceStruct.maybeFromMap)
                      .toList() as Iterable<EventAttendancyResponceStruct?>)
                  .withoutNulls
                  .toList()
                  .cast<EventAttendancyResponceStruct>();
          safeSetState(() {});
        }),
      ]);
      _model.isLoaded = true;
      safeSetState(() {});
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

    _model.tabBarController = TabController(
      vsync: this,
      length: 2,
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
        floatingActionButton: Visibility(
          visible: (FFAppState().authUser.isSeniorPastor == true) ||
              (functions.checkIfNumberExist(
                      35, FFAppState().userActionsId.toList()) ==
                  true),
          child: FloatingActionButton(
            onPressed: () async {
              context.pushNamed(CreateEventWidget.routeName);
            },
            backgroundColor: FlutterFlowTheme.of(context).primary,
            elevation: 8,
            child: Icon(
              Icons.add,
              color: FlutterFlowTheme.of(context).secondaryBackground,
              size: 24,
            ),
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
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: Image.network(
                          'https://images.unsplash.com/photo-1522158637959-30385a09e0da?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHNlYXJjaHwxMXx8ZXZlbnR8ZW58MHx8fHwxNzE5MDY4MzI5fDA&ixlib=rb-4.0.3&q=80&w=1080',
                        ).image,
                      ),
                    ),
                    child: Container(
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
                                EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  FFLocalizations.of(context).getText(
                                    'hcgq4w8a' /*   EVENTS */,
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
                                              'lz4kxie1' /* Search event name */,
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
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offBlackWhite,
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
                                                color: Color(0xBEFFFFFF),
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
                                            prefixIcon: Icon(
                                              Icons.search,
                                            ),
                                            suffixIcon: _model.textController!
                                                    .text.isNotEmpty
                                                ? InkWell(
                                                    onTap: () async {
                                                      _model.textController
                                                          ?.clear();
                                                      safeSetState(() {});
                                                    },
                                                    child: Icon(
                                                      Icons.clear,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryText,
                                                      size: 24,
                                                    ),
                                                  )
                                                : null,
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
                                                        .secondaryText,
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
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16, 16, 16, 0),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment(0, 0),
                      child: FlutterFlowButtonTabBar(
                        useToggleButtonStyle: true,
                        isScrollable: true,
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
                                  fontSize: 16,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleMedium
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleMedium
                                      .fontStyle,
                                ),
                        unselectedLabelStyle: TextStyle(),
                        labelColor:
                            FlutterFlowTheme.of(context).primaryBackground,
                        unselectedLabelColor:
                            FlutterFlowTheme.of(context).primaryText,
                        backgroundColor: FlutterFlowTheme.of(context).primary,
                        unselectedBackgroundColor:
                            FlutterFlowTheme.of(context).primaryBackground,
                        borderColor: FlutterFlowTheme.of(context).primary,
                        unselectedBorderColor:
                            FlutterFlowTheme.of(context).primaryBackground,
                        borderWidth: 2,
                        borderRadius: 8,
                        elevation: 4,
                        buttonMargin:
                            EdgeInsetsDirectional.fromSTEB(8, 0, 8, 0),
                        padding: EdgeInsets.all(4),
                        tabs: [
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              'zo6cqkyo' /*   Local church events  */,
                            ),
                            iconMargin: EdgeInsets.all(8),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              'eztrvjjy' /*  Broadcasted  events   */,
                            ),
                            iconMargin: EdgeInsets.all(8),
                          ),
                        ],
                        controller: _model.tabBarController,
                        onTap: (i) async {
                          [() async {}, () async {}][i]();
                        },
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _model.tabBarController,
                        children: [
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(0, 12, 0, 0),
                            child: SingleChildScrollView(
                              primary: false,
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Builder(
                                    builder: (context) {
                                      if (FFAppState()
                                          .events
                                          .where((e) =>
                                              (e.visibility == 1) &&
                                              (e.churchId ==
                                                  FFAppState()
                                                      .authUser
                                                      .currentChurchId))
                                          .toList()
                                          .isNotEmpty) {
                                        return Builder(
                                          builder: (context) {
                                            final localChurchEvents = FFAppState()
                                                .events
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId))
                                                .toList();

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                8,
                                                0,
                                                100,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount:
                                                  localChurchEvents.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 13),
                                              itemBuilder: (context,
                                                  localChurchEventsIndex) {
                                                final localChurchEventsItem =
                                                    localChurchEvents[
                                                        localChurchEventsIndex];
                                                return Visibility(
                                                  visible:
                                                      functions.searchItems(
                                                          localChurchEventsItem
                                                              .eventName,
                                                          _model.textController
                                                              .text),
                                                  child: InkWell(
                                                    splashColor:
                                                        Colors.transparent,
                                                    focusColor:
                                                        Colors.transparent,
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    onTap: () async {
                                                      context.pushNamed(
                                                        EventOpnedWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'eventID':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .id,
                                                            ParamType.int,
                                                          ),
                                                          'creadtedDate':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .createdDate,
                                                            ParamType.String,
                                                          ),
                                                          'viewers':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .viewers,
                                                            ParamType.String,
                                                            isList: true,
                                                          ),
                                                          'location':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .location,
                                                            ParamType.String,
                                                          ),
                                                          'start':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .start,
                                                            ParamType.String,
                                                          ),
                                                          'end': serializeParam(
                                                            localChurchEventsItem
                                                                .end,
                                                            ParamType.String,
                                                          ),
                                                          'title':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .eventName,
                                                            ParamType.String,
                                                          ),
                                                          'description':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .description,
                                                            ParamType.String,
                                                          ),
                                                          'contactPesronUsername':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .username,
                                                            ParamType.String,
                                                          ),
                                                          'contactPersonPhoto':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .profileImage,
                                                            ParamType.String,
                                                          ),
                                                          'eventImage':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .imageUrl,
                                                            ParamType
                                                                .DataStruct,
                                                          ),
                                                          'phonNumber':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .phoneNumber,
                                                            ParamType.String,
                                                          ),
                                                          'veriified':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .verified,
                                                            ParamType.bool,
                                                          ),
                                                          'isSeniorPastor':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .isSeniorPastor,
                                                            ParamType.bool,
                                                          ),
                                                          'userID':
                                                              serializeParam(
                                                            localChurchEventsItem
                                                                .userId,
                                                            ParamType.String,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    },
                                                    child: Container(
                                                      height: 180,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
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
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  ClipRRect(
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
                                                                    child:
                                                                        OctoImage(
                                                                      placeholderBuilder:
                                                                          (_) {
                                                                        final blurHash = localChurchEventsItem
                                                                            .imageUrl
                                                                            .bashString;

                                                                        if (!validateBlurhash(
                                                                            blurHash)) {
                                                                          return const SizedBox
                                                                              .shrink();
                                                                        }
                                                                        return SizedBox
                                                                            .expand(
                                                                          child:
                                                                              Image(
                                                                            image:
                                                                                BlurHashImage(blurHash),
                                                                            fit:
                                                                                BoxFit.cover,
                                                                          ),
                                                                        );
                                                                      },
                                                                      image:
                                                                          NetworkImage(
                                                                        localChurchEventsItem
                                                                            .imageUrl
                                                                            .imageUrl,
                                                                      ),
                                                                      width:
                                                                          149,
                                                                      height:
                                                                          180,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Expanded(
                                                                child: Stack(
                                                                  children: [
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              8,
                                                                              8,
                                                                              8),
                                                                      child:
                                                                          Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                5,
                                                                                0,
                                                                                0,
                                                                                0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Flexible(
                                                                                  child: Text(
                                                                                    localChurchEventsItem.eventName,
                                                                                    maxLines: 3,
                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                          font: GoogleFonts.inter(
                                                                                            fontWeight: FontWeight.w600,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                          color: FlutterFlowTheme.of(context).primaryText,
                                                                                          fontSize: 15,
                                                                                          letterSpacing: 0.0,
                                                                                          fontWeight: FontWeight.w600,
                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                        ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Icon(
                                                                                      Icons.location_on,
                                                                                      color: FlutterFlowTheme.of(context).secondary,
                                                                                      size: 18,
                                                                                    ),
                                                                                    Expanded(
                                                                                      child: Text(
                                                                                        localChurchEventsItem.location,
                                                                                        maxLines: 2,
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                              fontSize: 12,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ].divide(SizedBox(width: 5)),
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Icon(
                                                                                      Icons.calendar_month,
                                                                                      color: FlutterFlowTheme.of(context).secondary,
                                                                                      size: 18,
                                                                                    ),
                                                                                    Expanded(
                                                                                      child: Text(
                                                                                        dateTimeFormat(
                                                                                          "yMMMd",
                                                                                          functions.txtToTimestampp(localChurchEventsItem.start),
                                                                                          locale: FFLocalizations.of(context).languageCode,
                                                                                        ),
                                                                                        maxLines: 2,
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                              fontSize: 12,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ].divide(SizedBox(width: 5)),
                                                                                ),
                                                                              ),
                                                                            ].divide(SizedBox(height: 3)),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                5,
                                                                                0,
                                                                                0,
                                                                                0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                                              children: [
                                                                                Text(
                                                                                  dateTimeFormat(
                                                                                    "relative",
                                                                                    functions.txtToTimestampp(localChurchEventsItem.createdDate),
                                                                                    locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                  ),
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
                                                                                Flexible(
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    children: [
                                                                                      Icon(
                                                                                        Icons.remove_red_eye,
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        size: 18,
                                                                                      ),
                                                                                      Text(
                                                                                        valueOrDefault<String>(
                                                                                          localChurchEventsItem.viewers.length.toString(),
                                                                                          '0',
                                                                                        ),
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
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                                Flexible(
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    children: [
                                                                                      Icon(
                                                                                        Icons.people,
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        size: 18,
                                                                                      ),
                                                                                      Text(
                                                                                        valueOrDefault<String>(
                                                                                          formatNumber(
                                                                                            FFAppState().eventAttendancyResponce.where((e) => e.eventId == localChurchEventsItem.id).toList().length,
                                                                                            formatType: FormatType.compact,
                                                                                          ),
                                                                                          '0',
                                                                                        ),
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
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                5,
                                                                                0,
                                                                                0,
                                                                                0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Container(
                                                                                        width: 25,
                                                                                        height: 25,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(
                                                                                          shape: BoxShape.circle,
                                                                                        ),
                                                                                        child: Image.network(
                                                                                          valueOrDefault<String>(
                                                                                            localChurchEventsItem.profileImage,
                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                          ),
                                                                                          fit: BoxFit.cover,
                                                                                        ),
                                                                                      ),
                                                                                      Expanded(
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Padding(
                                                                                                padding: EdgeInsetsDirectional.fromSTEB(0, 0, 2, 0),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Text(
                                                                                                        localChurchEventsItem.username,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                                              font: GoogleFonts.plusJakartaSans(
                                                                                                                fontWeight: FontWeight.w500,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                                              ),
                                                                                                              color: Color(0xFF606A85),
                                                                                                              fontSize: 12,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w500,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                            if (localChurchEventsItem.isSeniorPastor == true)
                                                                                              Icon(
                                                                                                Icons.verified_user,
                                                                                                color: FlutterFlowTheme.of(context).primary,
                                                                                                size: 11,
                                                                                              ),
                                                                                            if (localChurchEventsItem.verified == true)
                                                                                              Icon(
                                                                                                Icons.verified_sharp,
                                                                                                color: FlutterFlowTheme.of(context).primary,
                                                                                                size: 11,
                                                                                              ),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                      Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        mainAxisAlignment: MainAxisAlignment.end,
                                                                                        children: [
                                                                                          if ((FFAppState().authUser.isSeniorPastor == true) || (functions.checkIfNumberExist(38, FFAppState().userActionsId.toList()) == true) || (localChurchEventsItem.userId == FFAppState().authUser.id))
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
                                                                                                          title: Text('Deleting Event'),
                                                                                                          content: Text('Are you sure you want to delete this event?'),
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
                                                                                                  await EventsTable().delete(
                                                                                                    matchingRows: (rows) => rows.eqOrNull(
                                                                                                      'id',
                                                                                                      localChurchEventsItem.id,
                                                                                                    ),
                                                                                                  );
                                                                                                  _model.getEventsAfterDeleting = await EventsCall.call();

                                                                                                  FFAppState().events = ((_model.getEventsAfterDeleting?.jsonBody ?? '').toList().map<EventViewsStruct?>(EventViewsStruct.maybeFromMap).toList() as Iterable<EventViewsStruct?>).withoutNulls.toList().cast<EventViewsStruct>();
                                                                                                  safeSetState(() {});
                                                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                                                    SnackBar(
                                                                                                      content: Text(
                                                                                                        'Event Deleted',
                                                                                                        style: TextStyle(
                                                                                                          color: FlutterFlowTheme.of(context).success,
                                                                                                        ),
                                                                                                      ),
                                                                                                      duration: Duration(milliseconds: 4000),
                                                                                                      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                    ),
                                                                                                  );
                                                                                                }

                                                                                                safeSetState(() {});
                                                                                              },
                                                                                              child: Container(
                                                                                                decoration: BoxDecoration(
                                                                                                  color: FlutterFlowTheme.of(context).offSurface,
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Padding(
                                                                                                  padding: EdgeInsets.all(4),
                                                                                                  child: Icon(
                                                                                                    Icons.delete_forever,
                                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                                    size: 18,
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          if ((FFAppState().authUser.isSeniorPastor == true) || (functions.checkIfNumberExist(37, FFAppState().userActionsId.toList()) == true) || (localChurchEventsItem.userId == FFAppState().authUser.id))
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                context.pushNamed(
                                                                                                  EditEventWidget.routeName,
                                                                                                  queryParameters: {
                                                                                                    'visibility': serializeParam(
                                                                                                      localChurchEventsItem.visibility,
                                                                                                      ParamType.int,
                                                                                                    ),
                                                                                                    'eventname': serializeParam(
                                                                                                      localChurchEventsItem.eventName,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'location': serializeParam(
                                                                                                      localChurchEventsItem.location,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'startDate': serializeParam(
                                                                                                      localChurchEventsItem.start,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'endDate': serializeParam(
                                                                                                      localChurchEventsItem.end,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'description': serializeParam(
                                                                                                      localChurchEventsItem.description,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'eventPhoto': serializeParam(
                                                                                                      localChurchEventsItem.imageUrl,
                                                                                                      ParamType.DataStruct,
                                                                                                    ),
                                                                                                    'eventID': serializeParam(
                                                                                                      localChurchEventsItem.id,
                                                                                                      ParamType.int,
                                                                                                    ),
                                                                                                  }.withoutNulls,
                                                                                                );
                                                                                              },
                                                                                              child: Container(
                                                                                                decoration: BoxDecoration(
                                                                                                  color: FlutterFlowTheme.of(context).offSurface,
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Padding(
                                                                                                  padding: EdgeInsets.all(4),
                                                                                                  child: Icon(
                                                                                                    Icons.edit,
                                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                                    size: 18,
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                              shape: BoxShape.circle,
                                                                                            ),
                                                                                          ),
                                                                                        ].divide(SizedBox(width: 4)),
                                                                                      ),
                                                                                    ].divide(SizedBox(width: 5)),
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
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        );
                                      } else if (!(FFAppState()
                                              .events
                                              .where((e) =>
                                                  (e.visibility == 1) &&
                                                  (e.churchId ==
                                                      FFAppState()
                                                          .authUser
                                                          .currentChurchId))
                                              .toList()
                                              .isNotEmpty) &&
                                          (_model.isLoaded == true)) {
                                        return Container(
                                          height: 200,
                                          child: wrapWithModel(
                                            model:
                                                _model.emptyStateDynamicModel1,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: EmptyStateDynamicWidget(
                                              icon: Icon(
                                                Icons.notifications_none,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .fABcolor,
                                                size: 45,
                                              ),
                                              title:
                                                  'No localchurch event shared',
                                              body:
                                                  'it seems that there is no local  church event shared, once shared will appear here ',
                                            ),
                                          ),
                                        );
                                      } else {
                                        return wrapWithModel(
                                          model: _model
                                              .shimmerLocalChurchEventsModel,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child:
                                              ShimmerLocalChurchEventsWidget(),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(0, 12, 0, 0),
                            child: SingleChildScrollView(
                              primary: false,
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Builder(
                                    builder: (context) {
                                      if (FFAppState()
                                          .events
                                          .where((e) =>
                                              (e.visibility != 1) &&
                                              (e.visibility == 2
                                                  ? (e.stateId ==
                                                      FFAppState()
                                                          .authUser
                                                          .currentChurchId)
                                                  : (e.visibility == 3)))
                                          .toList()
                                          .isNotEmpty) {
                                        return Builder(
                                          builder: (context) {
                                            final broadCastedEvents = FFAppState()
                                                .events
                                                .where((e) =>
                                                    (e.visibility != 1) &&
                                                    (e.visibility == 2
                                                        ? (e.stateId ==
                                                            FFAppState()
                                                                .authUser
                                                                .currentChurchId)
                                                        : (e.visibility == 3)))
                                                .toList();

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                8,
                                                0,
                                                100,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount:
                                                  broadCastedEvents.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 13),
                                              itemBuilder: (context,
                                                  broadCastedEventsIndex) {
                                                final broadCastedEventsItem =
                                                    broadCastedEvents[
                                                        broadCastedEventsIndex];
                                                return Visibility(
                                                  visible:
                                                      functions.searchItems(
                                                          broadCastedEventsItem
                                                              .eventName,
                                                          _model.textController
                                                              .text),
                                                  child: InkWell(
                                                    splashColor:
                                                        Colors.transparent,
                                                    focusColor:
                                                        Colors.transparent,
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    onTap: () async {
                                                      context.pushNamed(
                                                        EventOpnedWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'eventID':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .id,
                                                            ParamType.int,
                                                          ),
                                                          'creadtedDate':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .createdDate,
                                                            ParamType.String,
                                                          ),
                                                          'viewers':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .viewers,
                                                            ParamType.String,
                                                            isList: true,
                                                          ),
                                                          'location':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .location,
                                                            ParamType.String,
                                                          ),
                                                          'start':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .start,
                                                            ParamType.String,
                                                          ),
                                                          'end': serializeParam(
                                                            broadCastedEventsItem
                                                                .end,
                                                            ParamType.String,
                                                          ),
                                                          'title':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .eventName,
                                                            ParamType.String,
                                                          ),
                                                          'description':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .description,
                                                            ParamType.String,
                                                          ),
                                                          'contactPesronUsername':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .username,
                                                            ParamType.String,
                                                          ),
                                                          'contactPersonPhoto':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .profileImage,
                                                            ParamType.String,
                                                          ),
                                                          'eventImage':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .imageUrl,
                                                            ParamType
                                                                .DataStruct,
                                                          ),
                                                          'phonNumber':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .phoneNumber,
                                                            ParamType.String,
                                                          ),
                                                          'veriified':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .verified,
                                                            ParamType.bool,
                                                          ),
                                                          'isSeniorPastor':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .isSeniorPastor,
                                                            ParamType.bool,
                                                          ),
                                                          'userID':
                                                              serializeParam(
                                                            broadCastedEventsItem
                                                                .userId,
                                                            ParamType.String,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    },
                                                    child: Container(
                                                      width: 100,
                                                      height: 180,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius.only(
                                                          topRight:
                                                              Radius.circular(
                                                                  8),
                                                          bottomRight:
                                                              Radius.circular(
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
                                                              Expanded(
                                                                child: Stack(
                                                                  children: [
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              4,
                                                                              8,
                                                                              8,
                                                                              8),
                                                                      child:
                                                                          Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                5,
                                                                                0,
                                                                                0,
                                                                                0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Text(
                                                                                    broadCastedEventsItem.eventName,
                                                                                    maxLines: 3,
                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                          font: GoogleFonts.inter(
                                                                                            fontWeight: FontWeight.w600,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                          ),
                                                                                          color: FlutterFlowTheme.of(context).primaryText,
                                                                                          fontSize: 15,
                                                                                          letterSpacing: 0.0,
                                                                                          fontWeight: FontWeight.w600,
                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                        ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Icon(
                                                                                      Icons.location_on,
                                                                                      color: FlutterFlowTheme.of(context).secondary,
                                                                                      size: 18,
                                                                                    ),
                                                                                    Expanded(
                                                                                      child: Text(
                                                                                        broadCastedEventsItem.location,
                                                                                        maxLines: 2,
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                              fontSize: 12,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ].divide(SizedBox(width: 5)),
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Icon(
                                                                                      Icons.calendar_month,
                                                                                      color: FlutterFlowTheme.of(context).secondary,
                                                                                      size: 18,
                                                                                    ),
                                                                                    Expanded(
                                                                                      child: Text(
                                                                                        dateTimeFormat(
                                                                                          "yMMMd",
                                                                                          functions.txtToTimestampp(broadCastedEventsItem.start),
                                                                                          locale: FFLocalizations.of(context).languageCode,
                                                                                        ),
                                                                                        maxLines: 2,
                                                                                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                              font: GoogleFonts.inter(
                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                              ),
                                                                                              color: FlutterFlowTheme.of(context).lebelText,
                                                                                              fontSize: 12,
                                                                                              letterSpacing: 0.0,
                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ].divide(SizedBox(width: 5)),
                                                                                ),
                                                                              ),
                                                                            ].divide(SizedBox(height: 3)),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                5,
                                                                                0,
                                                                                0,
                                                                                0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                                              children: [
                                                                                Text(
                                                                                  dateTimeFormat(
                                                                                    "relative",
                                                                                    functions.txtToTimestampp(broadCastedEventsItem.createdDate),
                                                                                    locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                  ),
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
                                                                                Flexible(
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    children: [
                                                                                      Icon(
                                                                                        Icons.remove_red_eye,
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        size: 18,
                                                                                      ),
                                                                                      Text(
                                                                                        valueOrDefault<String>(
                                                                                          formatNumber(
                                                                                            broadCastedEventsItem.viewers.length,
                                                                                            formatType: FormatType.compact,
                                                                                          ),
                                                                                          '0',
                                                                                        ),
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
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                                Flexible(
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    children: [
                                                                                      Icon(
                                                                                        Icons.people,
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        size: 18,
                                                                                      ),
                                                                                      Text(
                                                                                        valueOrDefault<String>(
                                                                                          formatNumber(
                                                                                            FFAppState().eventAttendancyResponce.where((e) => e.eventId == broadCastedEventsItem.id).toList().length,
                                                                                            formatType: FormatType.compact,
                                                                                          ),
                                                                                          '0',
                                                                                        ),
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
                                                                                    ].divide(SizedBox(width: 5)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                5,
                                                                                0,
                                                                                0,
                                                                                0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Container(
                                                                                        width: 25,
                                                                                        height: 25,
                                                                                        clipBehavior: Clip.antiAlias,
                                                                                        decoration: BoxDecoration(
                                                                                          shape: BoxShape.circle,
                                                                                        ),
                                                                                        child: Image.network(
                                                                                          valueOrDefault<String>(
                                                                                            broadCastedEventsItem.profileImage,
                                                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                          ),
                                                                                          fit: BoxFit.cover,
                                                                                        ),
                                                                                      ),
                                                                                      Expanded(
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Padding(
                                                                                                padding: EdgeInsetsDirectional.fromSTEB(0, 0, 2, 0),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Text(
                                                                                                        broadCastedEventsItem.username,
                                                                                                        maxLines: 1,
                                                                                                        style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                                              font: GoogleFonts.plusJakartaSans(
                                                                                                                fontWeight: FontWeight.w500,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                                              ),
                                                                                                              color: Color(0xFF606A85),
                                                                                                              fontSize: 12,
                                                                                                              letterSpacing: 0.0,
                                                                                                              fontWeight: FontWeight.w500,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                                            ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                            if (broadCastedEventsItem.isSeniorPastor == true)
                                                                                              Icon(
                                                                                                Icons.verified_user,
                                                                                                color: FlutterFlowTheme.of(context).primary,
                                                                                                size: 11,
                                                                                              ),
                                                                                            if (broadCastedEventsItem.verified == true)
                                                                                              Icon(
                                                                                                Icons.verified_sharp,
                                                                                                color: FlutterFlowTheme.of(context).primary,
                                                                                                size: 11,
                                                                                              ),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                      if ((broadCastedEventsItem.userId == FFAppState().authUser.id) || ((FFAppState().authUser.isSeniorPastor == true) && (broadCastedEventsItem.churchId == FFAppState().authUser.currentChurchId)))
                                                                                        Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                                                          children: [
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
                                                                                                          title: Text('Deleting Event'),
                                                                                                          content: Text('Are you sure you want to delete this event?'),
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
                                                                                                  await EventsTable().delete(
                                                                                                    matchingRows: (rows) => rows.eqOrNull(
                                                                                                      'id',
                                                                                                      broadCastedEventsItem.id,
                                                                                                    ),
                                                                                                  );
                                                                                                  _model.getEVENTaFTEReVENT = await EventsCall.call();

                                                                                                  FFAppState().events = ((_model.getEVENTaFTEReVENT?.jsonBody ?? '').toList().map<EventViewsStruct?>(EventViewsStruct.maybeFromMap).toList() as Iterable<EventViewsStruct?>).withoutNulls.toList().cast<EventViewsStruct>();
                                                                                                  safeSetState(() {});
                                                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                                                    SnackBar(
                                                                                                      content: Text(
                                                                                                        'Event Deleted',
                                                                                                        style: TextStyle(
                                                                                                          color: FlutterFlowTheme.of(context).success,
                                                                                                        ),
                                                                                                      ),
                                                                                                      duration: Duration(milliseconds: 4000),
                                                                                                      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                    ),
                                                                                                  );
                                                                                                }

                                                                                                safeSetState(() {});
                                                                                              },
                                                                                              child: Container(
                                                                                                decoration: BoxDecoration(
                                                                                                  color: FlutterFlowTheme.of(context).offSurface,
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Padding(
                                                                                                  padding: EdgeInsets.all(4),
                                                                                                  child: Icon(
                                                                                                    Icons.delete_forever,
                                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                                    size: 18,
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
                                                                                                context.pushNamed(
                                                                                                  EditEventWidget.routeName,
                                                                                                  queryParameters: {
                                                                                                    'visibility': serializeParam(
                                                                                                      broadCastedEventsItem.visibility,
                                                                                                      ParamType.int,
                                                                                                    ),
                                                                                                    'eventname': serializeParam(
                                                                                                      broadCastedEventsItem.eventName,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'location': serializeParam(
                                                                                                      broadCastedEventsItem.location,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'startDate': serializeParam(
                                                                                                      broadCastedEventsItem.start,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'endDate': serializeParam(
                                                                                                      broadCastedEventsItem.end,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'description': serializeParam(
                                                                                                      broadCastedEventsItem.description,
                                                                                                      ParamType.String,
                                                                                                    ),
                                                                                                    'eventPhoto': serializeParam(
                                                                                                      broadCastedEventsItem.imageUrl,
                                                                                                      ParamType.DataStruct,
                                                                                                    ),
                                                                                                    'eventID': serializeParam(
                                                                                                      broadCastedEventsItem.id,
                                                                                                      ParamType.int,
                                                                                                    ),
                                                                                                  }.withoutNulls,
                                                                                                );
                                                                                              },
                                                                                              child: Container(
                                                                                                decoration: BoxDecoration(
                                                                                                  color: FlutterFlowTheme.of(context).offSurface,
                                                                                                  shape: BoxShape.circle,
                                                                                                ),
                                                                                                child: Padding(
                                                                                                  padding: EdgeInsets.all(4),
                                                                                                  child: Icon(
                                                                                                    Icons.edit,
                                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                                    size: 18,
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                            Container(
                                                                                              decoration: BoxDecoration(
                                                                                                color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                shape: BoxShape.circle,
                                                                                              ),
                                                                                            ),
                                                                                          ].divide(SizedBox(width: 4)),
                                                                                        ),
                                                                                    ].divide(SizedBox(width: 5)),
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
                                                              Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .only(
                                                                      topRight:
                                                                          Radius.circular(
                                                                              8),
                                                                      bottomRight:
                                                                          Radius.circular(
                                                                              8),
                                                                    ),
                                                                    child:
                                                                        OctoImage(
                                                                      placeholderBuilder:
                                                                          (_) {
                                                                        final blurHash = broadCastedEventsItem
                                                                            .imageUrl
                                                                            .bashString;

                                                                        if (!validateBlurhash(
                                                                            blurHash)) {
                                                                          return const SizedBox
                                                                              .shrink();
                                                                        }
                                                                        return SizedBox
                                                                            .expand(
                                                                          child:
                                                                              Image(
                                                                            image:
                                                                                BlurHashImage(blurHash),
                                                                            fit:
                                                                                BoxFit.cover,
                                                                          ),
                                                                        );
                                                                      },
                                                                      image:
                                                                          NetworkImage(
                                                                        broadCastedEventsItem
                                                                            .imageUrl
                                                                            .imageUrl,
                                                                      ),
                                                                      width:
                                                                          149,
                                                                      height:
                                                                          180,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    ),
                                                                  ),
                                                                ],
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
                                        );
                                      } else if (!(FFAppState()
                                              .events
                                              .where((e) =>
                                                  (e.visibility != 1) &&
                                                  (e.visibility == 2
                                                      ? (e.stateId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId)
                                                      : (e.visibility == 3)))
                                              .toList()
                                              .isNotEmpty) &&
                                          (_model.isLoaded == true)) {
                                        return Container(
                                          height: 200,
                                          child: wrapWithModel(
                                            model:
                                                _model.emptyStateDynamicModel2,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: EmptyStateDynamicWidget(
                                              icon: Icon(
                                                Icons.notifications_outlined,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .offblack,
                                                size: 45,
                                              ),
                                              title:
                                                  'No broadcasted event shared',
                                              body:
                                                  'it seems there is no broadcasted event shared, once shared willl appear here',
                                            ),
                                          ),
                                        );
                                      } else {
                                        return wrapWithModel(
                                          model: _model
                                              .shimmeringBroadcastedEventsModel,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child:
                                              ShimmeringBroadcastedEventsWidget(),
                                        );
                                      }
                                    },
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
