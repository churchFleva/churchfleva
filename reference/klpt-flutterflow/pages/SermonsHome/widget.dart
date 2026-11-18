import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empt_roles_widget.dart';
import '/components/empty_listsimple_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/sermons/sermon_views/sermon_views_widget.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'sermons_home_model.dart';
export 'sermons_home_model.dart';

class SermonsHomeWidget extends StatefulWidget {
  const SermonsHomeWidget({super.key});

  static String routeName = 'SermonsHome';
  static String routePath = 'sermonsHome';

  @override
  State<SermonsHomeWidget> createState() => _SermonsHomeWidgetState();
}

class _SermonsHomeWidgetState extends State<SermonsHomeWidget>
    with TickerProviderStateMixin {
  late SermonsHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SermonsHomeModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        Future(() async {
          _model.isBroadcasted = false;
          safeSetState(() {});
        }),
        Future(() async {
          _model.allSermons = await SermonsCall.call();

          FFAppState().sermons = ((_model.allSermons?.jsonBody ?? '')
                  .toList()
                  .map<SermonStruct?>(SermonStruct.maybeFromMap)
                  .toList() as Iterable<SermonStruct?>)
              .withoutNulls
              .toList()
              .cast<SermonStruct>();
          safeSetState(() {});
        }),
        Future(() async {
          _model.sermonsViewers = await SermonsViewsCall.call();

          FFAppState().allSermonsViewers =
              ((_model.sermonsViewers?.jsonBody ?? '')
                      .toList()
                      .map<SermonViewsStruct?>(SermonViewsStruct.maybeFromMap)
                      .toList() as Iterable<SermonViewsStruct?>)
                  .withoutNulls
                  .toList()
                  .cast<SermonViewsStruct>();
          safeSetState(() {});
          _model.view = FFAppState()
              .allSermonsViewers
              .where((e) => e.userId == FFAppState().authUser.id)
              .toList()
              .map((e) => e.sermonId)
              .toList()
              .toList()
              .cast<String>();
          safeSetState(() {});
        }),
      ]);
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

    _model.localChurchController = TabController(
      vsync: this,
      length: 5,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    _model.broadcastedSermonsController = TabController(
      vsync: this,
      length: 5,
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
                      41, FFAppState().userActionsId.toList()) ==
                  true),
          child: FloatingActionButton(
            onPressed: () async {
              context.pushNamed(CreateSermonWidget.routeName);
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
                      color: FlutterFlowTheme.of(context).primaryBackground,
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: Image.network(
                          'https://images.unsplash.com/photo-1481624362406-b7817fa45ecf?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHNlYXJjaHwyMnx8YmlibGUlMjBrbm93bGVnZXxlbnwwfHx8fDE3MTc2NjczOTF8MA&ixlib=rb-4.0.3&q=80&w=1080',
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
                                Text(
                                  FFLocalizations.of(context).getText(
                                    '0rw0fbb6' /* GET DEPTH IN KNOWLEDGE */,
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
                                            Duration(milliseconds: 2000),
                                            () => safeSetState(() {}),
                                          ),
                                          autofocus: false,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            labelText:
                                                FFLocalizations.of(context)
                                                    .getText(
                                              'r324ecdb' /* Search sermon name ... */,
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
                                                      size: 18,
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
                                                        .offBlackWhite,
                                                fontSize: 14,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.w500,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontStyle,
                                              ),
                                          cursorColor: Color(0xFF6F61EF),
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
                        _model.isBroadcasted = false;
                        safeSetState(() {});
                      },
                      text: FFLocalizations.of(context).getText(
                        'tre7l6td' /* Local church */,
                      ),
                      options: FFButtonOptions(
                        height: 40,
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                        color: _model.isBroadcasted == false
                            ? FlutterFlowTheme.of(context).primary
                            : FlutterFlowTheme.of(context).primaryBackground,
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
                                  color: _model.isBroadcasted == false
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
                        elevation: _model.isBroadcasted == false ? 4.0 : 0.0,
                        borderSide: BorderSide(
                          color: _model.isBroadcasted == false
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
                        _model.isBroadcasted = true;
                        safeSetState(() {});
                      },
                      text: FFLocalizations.of(context).getText(
                        'cp2i4n7r' /* Broadcasted  */,
                      ),
                      options: FFButtonOptions(
                        height: 40,
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        iconPadding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                        color: _model.isBroadcasted == true
                            ? FlutterFlowTheme.of(context).primary
                            : FlutterFlowTheme.of(context).primaryBackground,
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
                                  color: _model.isBroadcasted == true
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
                        elevation: _model.isBroadcasted == true ? 4.0 : 0.0,
                        borderSide: BorderSide(
                          color: _model.isBroadcasted == true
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
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
                child: Builder(
                  builder: (context) {
                    if (_model.isBroadcasted == false) {
                      return Column(
                        children: [
                          Align(
                            alignment: Alignment(0, 0),
                            child: TabBar(
                              isScrollable: true,
                              labelColor:
                                  FlutterFlowTheme.of(context).secondary,
                              unselectedLabelColor:
                                  FlutterFlowTheme.of(context).offblack,
                              labelStyle: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontStyle,
                                    ),
                                    letterSpacing: 0.0,
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontStyle,
                                  ),
                              unselectedLabelStyle: TextStyle(),
                              indicatorColor:
                                  FlutterFlowTheme.of(context).primary,
                              padding: EdgeInsets.all(4),
                              tabs: [
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'cfwlwzt3' /* All */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'g13de5e3' /* Single */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'vkfpf395' /* Series */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    '2fc9mvu0' /* Viewed */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'ori5uye0' /* Unviewed */,
                                  ),
                                ),
                              ],
                              controller: _model.localChurchController,
                              onTap: (i) async {
                                [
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
                              controller: _model.localChurchController,
                              children: [
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      14, 8, 14, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.visibility == 1))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    if (functions.searchItems(
                                                        allSermonssItem.title,
                                                        _model.textController
                                                            .text))
                                                      Expanded(
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        6,
                                                                        8,
                                                                        2),
                                                            child:
                                                                SingleChildScrollView(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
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
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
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
                                                                                      width: 40,
                                                                                      height: 40,
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                              FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                      maxChars: 16,
                                                                                                      replacement: 'â¦',
                                                                                                    ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).offblack,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FontWeight.normal,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                          Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            children: [
                                                                                              if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                  responsiveVisibility(
                                                                                                    context: context,
                                                                                                    desktop: false,
                                                                                                  ))
                                                                                                Icon(
                                                                                                  Icons.verified_user,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
                                                                                                ),
                                                                                              if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                Icon(
                                                                                                  Icons.verified_sharp,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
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
                                                                                              width: 100,
                                                                                              height: 20,
                                                                                              decoration: BoxDecoration(),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Builder(
                                                                                                      builder: (context) {
                                                                                                        final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                        if (preacherRoles.isEmpty) {
                                                                                                          return EmptRolesWidget();
                                                                                                        }

                                                                                                        return ListView.separated(
                                                                                                          padding: EdgeInsets.zero,
                                                                                                          scrollDirection: Axis.horizontal,
                                                                                                          itemCount: preacherRoles.length,
                                                                                                          separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                          itemBuilder: (context, preacherRolesIndex) {
                                                                                                            final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                            return Container(
                                                                                                              decoration: BoxDecoration(
                                                                                                                borderRadius: BorderRadius.circular(4),
                                                                                                                border: Border.all(
                                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                ),
                                                                                                              ),
                                                                                                              child: Padding(
                                                                                                                padding: EdgeInsets.all(2),
                                                                                                                child: Text(
                                                                                                                  preacherRolesItem,
                                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                        font: GoogleFonts.inter(
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                                        fontSize: 11,
                                                                                                                        letterSpacing: 0.0,
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                ),
                                                                                                              ),
                                                                                                            );
                                                                                                          },
                                                                                                        );
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 2)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Text(
                                                                            dateTimeFormat(
                                                                              "relative",
                                                                              functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                  font: GoogleFonts.readexPro(
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  fontSize: 12,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FontWeight.normal,
                                                                                  fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                ),
                                                                          ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Text(
                                                                                FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                      font: GoogleFonts.readexPro(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      fontSize: 14,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FontStyle.italic,
                                                                                    ),
                                                                              ),
                                                                              Icon(
                                                                                Icons.remove_red_eye_sharp,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                size: 18,
                                                                              ),
                                                                            ].divide(SizedBox(width: 5)),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            8,
                                                                            0,
                                                                            4),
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
                                                                        context
                                                                            .pushNamed(
                                                                          SermonOpenedWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'sermonId':
                                                                                serializeParam(
                                                                              allSermonssItem.id,
                                                                              ParamType.String,
                                                                            ),
                                                                            'sermonContent':
                                                                                serializeParam(
                                                                              allSermonssItem.content,
                                                                              ParamType.String,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );

                                                                        _model.isUserViewed =
                                                                            await SermonViewsTable().queryRows(
                                                                          queryFn: (q) => q
                                                                              .eqOrNull(
                                                                                'sermon_id',
                                                                                allSermonssItem.id,
                                                                              )
                                                                              .eqOrNull(
                                                                                'user_id',
                                                                                FFAppState().authUser.id,
                                                                              ),
                                                                        );
                                                                        if (!(_model.isUserViewed !=
                                                                                null &&
                                                                            (_model.isUserViewed)!.isNotEmpty)) {
                                                                          _model.addViewer =
                                                                              await SermonViewsTable().insert({
                                                                            'sermon_id':
                                                                                allSermonssItem.id,
                                                                            'user_id':
                                                                                FFAppState().authUser.id,
                                                                            'church_id':
                                                                                FFAppState().authUser.currentChurchId,
                                                                          });
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              allSermonssItem.title,
                                                                              maxLines: 2,
                                                                              style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                    font: GoogleFonts.outfit(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).primaryText,
                                                                                    fontSize: 16,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              true)
                                                                            Icon(
                                                                              Icons.keyboard_double_arrow_right,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              false)
                                                                            Icon(
                                                                              Icons.keyboard_arrow_right_sharp,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    allSermonssItem
                                                                        .content,
                                                                    maxLines: 3,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.readexPro(
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              Color(0xFF57636C),
                                                                          fontSize:
                                                                              14,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.normal,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            4,
                                                                            0,
                                                                            4),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    _model.allSermons1 = await SermonsCall.call();

                                                                                    FFAppState().sermons = ((_model.allSermons?.jsonBody ?? '').toList().map<SermonStruct?>(SermonStruct.maybeFromMap).toList() as Iterable<SermonStruct?>).withoutNulls.toList().cast<SermonStruct>();
                                                                                    safeSetState(() {});
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 2000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.hasEpisodes == true) &&
                                                                                ((allSermonssItem.preacherId == FFAppState().authUser.id) && (FFAppState().authUser.isSeniorPastor == true) && ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.add,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    CreateEpisodeWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'sermonTitle': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                          ].divide(SizedBox(width: 10)),
                                                                        ),
                                                                        if ((allSermonssItem.preacherId == FFAppState().authUser.id) ||
                                                                            (FFAppState().authUser.isSeniorPastor ==
                                                                                true) ||
                                                                            (((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true) ||
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    height: 550,
                                                                                                    width: 300,
                                                                                                    child: SermonViewsWidget(
                                                                                                      viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                      sermonId: allSermonssItem.id,
                                                                                                      sermonTitle: allSermonssItem.title,
                                                                                                      churchId: allSermonssItem.churchId,
                                                                                                      stateId: allSermonssItem.stateId,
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
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.visibility == 1) &&
                                                    (e.hasEpisodes == false))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    if (functions.searchItems(
                                                        allSermonssItem.title,
                                                        _model.textController
                                                            .text))
                                                      Expanded(
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        6,
                                                                        8,
                                                                        2),
                                                            child:
                                                                SingleChildScrollView(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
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
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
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
                                                                                      width: 40,
                                                                                      height: 40,
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                              FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                      maxChars: 16,
                                                                                                      replacement: 'â¦',
                                                                                                    ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).offblack,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FontWeight.normal,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                          Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            children: [
                                                                                              if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                  responsiveVisibility(
                                                                                                    context: context,
                                                                                                    desktop: false,
                                                                                                  ))
                                                                                                Icon(
                                                                                                  Icons.verified_user,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
                                                                                                ),
                                                                                              if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                Icon(
                                                                                                  Icons.verified_sharp,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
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
                                                                                              width: 100,
                                                                                              height: 20,
                                                                                              decoration: BoxDecoration(),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Builder(
                                                                                                      builder: (context) {
                                                                                                        final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                        if (preacherRoles.isEmpty) {
                                                                                                          return EmptRolesWidget();
                                                                                                        }

                                                                                                        return ListView.separated(
                                                                                                          padding: EdgeInsets.zero,
                                                                                                          scrollDirection: Axis.horizontal,
                                                                                                          itemCount: preacherRoles.length,
                                                                                                          separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                          itemBuilder: (context, preacherRolesIndex) {
                                                                                                            final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                            return Container(
                                                                                                              decoration: BoxDecoration(
                                                                                                                borderRadius: BorderRadius.circular(4),
                                                                                                                border: Border.all(
                                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                ),
                                                                                                              ),
                                                                                                              child: Padding(
                                                                                                                padding: EdgeInsets.all(2),
                                                                                                                child: Text(
                                                                                                                  preacherRolesItem,
                                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                        font: GoogleFonts.inter(
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                                        fontSize: 11,
                                                                                                                        letterSpacing: 0.0,
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                ),
                                                                                                              ),
                                                                                                            );
                                                                                                          },
                                                                                                        );
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 2)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Text(
                                                                            dateTimeFormat(
                                                                              "relative",
                                                                              functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                  font: GoogleFonts.readexPro(
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  fontSize: 12,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FontWeight.normal,
                                                                                  fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                ),
                                                                          ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Text(
                                                                                FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                      font: GoogleFonts.readexPro(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      fontSize: 14,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FontStyle.italic,
                                                                                    ),
                                                                              ),
                                                                              Icon(
                                                                                Icons.remove_red_eye_sharp,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                size: 18,
                                                                              ),
                                                                            ].divide(SizedBox(width: 5)),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            8,
                                                                            0,
                                                                            4),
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
                                                                        context
                                                                            .pushNamed(
                                                                          SermonOpenedWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'sermonId':
                                                                                serializeParam(
                                                                              allSermonssItem.id,
                                                                              ParamType.String,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );

                                                                        _model.isUserViewed2 =
                                                                            await SermonViewsTable().queryRows(
                                                                          queryFn: (q) => q
                                                                              .eqOrNull(
                                                                                'sermon_id',
                                                                                allSermonssItem.id,
                                                                              )
                                                                              .eqOrNull(
                                                                                'user_id',
                                                                                FFAppState().authUser.id,
                                                                              ),
                                                                        );
                                                                        if (!(_model.isUserViewed2 !=
                                                                                null &&
                                                                            (_model.isUserViewed2)!.isNotEmpty)) {
                                                                          _model.addViewer2 =
                                                                              await SermonViewsTable().insert({
                                                                            'sermon_id':
                                                                                allSermonssItem.id,
                                                                            'user_id':
                                                                                FFAppState().authUser.id,
                                                                            'church_id':
                                                                                FFAppState().authUser.currentChurchId,
                                                                          });
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              allSermonssItem.title,
                                                                              maxLines: 2,
                                                                              style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                    font: GoogleFonts.outfit(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).primaryText,
                                                                                    fontSize: 16,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              true)
                                                                            Icon(
                                                                              Icons.keyboard_double_arrow_right,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              false)
                                                                            Icon(
                                                                              Icons.keyboard_arrow_right_sharp,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    allSermonssItem
                                                                        .content,
                                                                    maxLines: 3,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.readexPro(
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              Color(0xFF57636C),
                                                                          fontSize:
                                                                              14,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.normal,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            4,
                                                                            0,
                                                                            4),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    _model.allSermons2 = await SermonsCall.call();

                                                                                    FFAppState().sermons = ((_model.allSermons?.jsonBody ?? '').toList().map<SermonStruct?>(SermonStruct.maybeFromMap).toList() as Iterable<SermonStruct?>).withoutNulls.toList().cast<SermonStruct>();
                                                                                    safeSetState(() {});
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 2000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.hasEpisodes == true) &&
                                                                                ((allSermonssItem.preacherId == FFAppState().authUser.id) && (FFAppState().authUser.isSeniorPastor == true) && ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.add,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    CreateEpisodeWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'sermonTitle': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                          ].divide(SizedBox(width: 10)),
                                                                        ),
                                                                        if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                            (FFAppState().authUser.isSeniorPastor ==
                                                                                true) &&
                                                                            (((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true) ||
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    height: 550,
                                                                                                    width: 300,
                                                                                                    child: SermonViewsWidget(
                                                                                                      viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                      sermonId: allSermonssItem.id,
                                                                                                      sermonTitle: allSermonssItem.title,
                                                                                                      churchId: allSermonssItem.churchId,
                                                                                                      stateId: allSermonssItem.stateId,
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
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.visibility == 1) &&
                                                    (e.hasEpisodes == true))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    if (functions.searchItems(
                                                        allSermonssItem.title,
                                                        _model.textController
                                                            .text))
                                                      Expanded(
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        6,
                                                                        8,
                                                                        2),
                                                            child:
                                                                SingleChildScrollView(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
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
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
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
                                                                                      width: 40,
                                                                                      height: 40,
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                              FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                      maxChars: 16,
                                                                                                      replacement: 'â¦',
                                                                                                    ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).offblack,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FontWeight.normal,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                          Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            children: [
                                                                                              if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                  responsiveVisibility(
                                                                                                    context: context,
                                                                                                    desktop: false,
                                                                                                  ))
                                                                                                Icon(
                                                                                                  Icons.verified_user,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
                                                                                                ),
                                                                                              if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                Icon(
                                                                                                  Icons.verified_sharp,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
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
                                                                                              width: 100,
                                                                                              height: 20,
                                                                                              decoration: BoxDecoration(),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Builder(
                                                                                                      builder: (context) {
                                                                                                        final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                        if (preacherRoles.isEmpty) {
                                                                                                          return EmptRolesWidget();
                                                                                                        }

                                                                                                        return ListView.separated(
                                                                                                          padding: EdgeInsets.zero,
                                                                                                          scrollDirection: Axis.horizontal,
                                                                                                          itemCount: preacherRoles.length,
                                                                                                          separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                          itemBuilder: (context, preacherRolesIndex) {
                                                                                                            final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                            return Container(
                                                                                                              decoration: BoxDecoration(
                                                                                                                borderRadius: BorderRadius.circular(4),
                                                                                                                border: Border.all(
                                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                ),
                                                                                                              ),
                                                                                                              child: Padding(
                                                                                                                padding: EdgeInsets.all(2),
                                                                                                                child: Text(
                                                                                                                  preacherRolesItem,
                                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                        font: GoogleFonts.inter(
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                                        fontSize: 11,
                                                                                                                        letterSpacing: 0.0,
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                ),
                                                                                                              ),
                                                                                                            );
                                                                                                          },
                                                                                                        );
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 2)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Text(
                                                                            dateTimeFormat(
                                                                              "relative",
                                                                              functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                  font: GoogleFonts.readexPro(
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  fontSize: 12,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FontWeight.normal,
                                                                                  fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                ),
                                                                          ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Text(
                                                                                FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                      font: GoogleFonts.readexPro(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      fontSize: 14,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FontStyle.italic,
                                                                                    ),
                                                                              ),
                                                                              Icon(
                                                                                Icons.remove_red_eye_sharp,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                size: 18,
                                                                              ),
                                                                            ].divide(SizedBox(width: 5)),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            8,
                                                                            0,
                                                                            4),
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
                                                                        context
                                                                            .pushNamed(
                                                                          SermonOpenedWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'sermonId':
                                                                                serializeParam(
                                                                              allSermonssItem.id,
                                                                              ParamType.String,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );

                                                                        _model.isUserViewed3 =
                                                                            await SermonViewsTable().queryRows(
                                                                          queryFn: (q) => q
                                                                              .eqOrNull(
                                                                                'sermon_id',
                                                                                allSermonssItem.id,
                                                                              )
                                                                              .eqOrNull(
                                                                                'user_id',
                                                                                FFAppState().authUser.id,
                                                                              ),
                                                                        );
                                                                        if (!(_model.isUserViewed3 !=
                                                                                null &&
                                                                            (_model.isUserViewed3)!.isNotEmpty)) {
                                                                          _model.addViewer3 =
                                                                              await SermonViewsTable().insert({
                                                                            'sermon_id':
                                                                                allSermonssItem.id,
                                                                            'user_id':
                                                                                FFAppState().authUser.id,
                                                                            'church_id':
                                                                                FFAppState().authUser.currentChurchId,
                                                                          });
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              allSermonssItem.title,
                                                                              maxLines: 2,
                                                                              style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                    font: GoogleFonts.outfit(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).primaryText,
                                                                                    fontSize: 16,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              true)
                                                                            Icon(
                                                                              Icons.keyboard_double_arrow_right,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              false)
                                                                            Icon(
                                                                              Icons.keyboard_arrow_right_sharp,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    allSermonssItem
                                                                        .content,
                                                                    maxLines: 3,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.readexPro(
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              Color(0xFF57636C),
                                                                          fontSize:
                                                                              14,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.normal,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            4,
                                                                            0,
                                                                            4),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    _model.allSermons3 = await SermonsCall.call();

                                                                                    FFAppState().sermons = ((_model.allSermons?.jsonBody ?? '').toList().map<SermonStruct?>(SermonStruct.maybeFromMap).toList() as Iterable<SermonStruct?>).withoutNulls.toList().cast<SermonStruct>();
                                                                                    safeSetState(() {});
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 2000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.hasEpisodes == true) &&
                                                                                ((allSermonssItem.preacherId == FFAppState().authUser.id) && (FFAppState().authUser.isSeniorPastor == true) && ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.add,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    CreateEpisodeWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'sermonTitle': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                          ].divide(SizedBox(width: 10)),
                                                                        ),
                                                                        if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                            (FFAppState().authUser.isSeniorPastor ==
                                                                                true) &&
                                                                            (((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true) ||
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    height: 550,
                                                                                                    width: 300,
                                                                                                    child: SermonViewsWidget(
                                                                                                      viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                      sermonId: allSermonssItem.id,
                                                                                                      sermonTitle: allSermonssItem.title,
                                                                                                      churchId: allSermonssItem.churchId,
                                                                                                      stateId: allSermonssItem.stateId,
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
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.visibility == 1) &&
                                                    _model.view.contains(e.id))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    if (functions.searchItems(
                                                        allSermonssItem.title,
                                                        _model.textController
                                                            .text))
                                                      Expanded(
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        6,
                                                                        8,
                                                                        2),
                                                            child:
                                                                SingleChildScrollView(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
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
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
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
                                                                                      width: 40,
                                                                                      height: 40,
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                              FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                      maxChars: 16,
                                                                                                      replacement: 'â¦',
                                                                                                    ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).offblack,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FontWeight.normal,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                          Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            children: [
                                                                                              if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                  responsiveVisibility(
                                                                                                    context: context,
                                                                                                    desktop: false,
                                                                                                  ))
                                                                                                Icon(
                                                                                                  Icons.verified_user,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
                                                                                                ),
                                                                                              if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                Icon(
                                                                                                  Icons.verified_sharp,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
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
                                                                                              width: 100,
                                                                                              height: 20,
                                                                                              decoration: BoxDecoration(),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Builder(
                                                                                                      builder: (context) {
                                                                                                        final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                        if (preacherRoles.isEmpty) {
                                                                                                          return EmptRolesWidget();
                                                                                                        }

                                                                                                        return ListView.separated(
                                                                                                          padding: EdgeInsets.zero,
                                                                                                          scrollDirection: Axis.horizontal,
                                                                                                          itemCount: preacherRoles.length,
                                                                                                          separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                          itemBuilder: (context, preacherRolesIndex) {
                                                                                                            final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                            return Container(
                                                                                                              decoration: BoxDecoration(
                                                                                                                borderRadius: BorderRadius.circular(4),
                                                                                                                border: Border.all(
                                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                ),
                                                                                                              ),
                                                                                                              child: Padding(
                                                                                                                padding: EdgeInsets.all(2),
                                                                                                                child: Text(
                                                                                                                  preacherRolesItem,
                                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                        font: GoogleFonts.inter(
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                                        fontSize: 11,
                                                                                                                        letterSpacing: 0.0,
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                ),
                                                                                                              ),
                                                                                                            );
                                                                                                          },
                                                                                                        );
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 2)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Text(
                                                                            dateTimeFormat(
                                                                              "relative",
                                                                              functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                  font: GoogleFonts.readexPro(
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  fontSize: 12,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FontWeight.normal,
                                                                                  fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                ),
                                                                          ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Text(
                                                                                FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                      font: GoogleFonts.readexPro(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      fontSize: 14,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FontStyle.italic,
                                                                                    ),
                                                                              ),
                                                                              Icon(
                                                                                Icons.remove_red_eye_sharp,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                size: 18,
                                                                              ),
                                                                            ].divide(SizedBox(width: 5)),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            8,
                                                                            0,
                                                                            4),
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
                                                                        context
                                                                            .pushNamed(
                                                                          SermonOpenedWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'sermonId':
                                                                                serializeParam(
                                                                              allSermonssItem.id,
                                                                              ParamType.String,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );

                                                                        _model.isUserViewed5 =
                                                                            await SermonViewsTable().queryRows(
                                                                          queryFn: (q) => q
                                                                              .eqOrNull(
                                                                                'sermon_id',
                                                                                allSermonssItem.id,
                                                                              )
                                                                              .eqOrNull(
                                                                                'user_id',
                                                                                FFAppState().authUser.id,
                                                                              ),
                                                                        );
                                                                        if (!(_model.isUserViewed5 !=
                                                                                null &&
                                                                            (_model.isUserViewed5)!.isNotEmpty)) {
                                                                          _model.addViewer5 =
                                                                              await SermonViewsTable().insert({
                                                                            'sermon_id':
                                                                                allSermonssItem.id,
                                                                            'user_id':
                                                                                FFAppState().authUser.id,
                                                                            'church_id':
                                                                                FFAppState().authUser.currentChurchId,
                                                                          });
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              allSermonssItem.title,
                                                                              maxLines: 2,
                                                                              style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                    font: GoogleFonts.outfit(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).primaryText,
                                                                                    fontSize: 16,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              true)
                                                                            Icon(
                                                                              Icons.keyboard_double_arrow_right,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              false)
                                                                            Icon(
                                                                              Icons.keyboard_arrow_right_sharp,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    allSermonssItem
                                                                        .content,
                                                                    maxLines: 3,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.readexPro(
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              Color(0xFF57636C),
                                                                          fontSize:
                                                                              14,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.normal,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            4,
                                                                            0,
                                                                            4),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    _model.allSermons5 = await SermonsCall.call();

                                                                                    FFAppState().sermons = ((_model.allSermons?.jsonBody ?? '').toList().map<SermonStruct?>(SermonStruct.maybeFromMap).toList() as Iterable<SermonStruct?>).withoutNulls.toList().cast<SermonStruct>();
                                                                                    safeSetState(() {});
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 2000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.hasEpisodes == true) &&
                                                                                ((allSermonssItem.preacherId == FFAppState().authUser.id) && (FFAppState().authUser.isSeniorPastor == true) && ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.add,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    CreateEpisodeWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'sermonTitle': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                          ].divide(SizedBox(width: 10)),
                                                                        ),
                                                                        if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                            (FFAppState().authUser.isSeniorPastor ==
                                                                                true) &&
                                                                            (((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true) ||
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    height: 550,
                                                                                                    width: 300,
                                                                                                    child: SermonViewsWidget(
                                                                                                      viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                      sermonId: allSermonssItem.id,
                                                                                                      sermonTitle: allSermonssItem.title,
                                                                                                      stateId: allSermonssItem.stateId,
                                                                                                      churchId: allSermonssItem.churchId,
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
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.visibility == 1) &&
                                                    !_model.view.contains(e.id))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    if (functions.searchItems(
                                                        allSermonssItem.title,
                                                        _model.textController
                                                            .text))
                                                      Expanded(
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        6,
                                                                        8,
                                                                        2),
                                                            child:
                                                                SingleChildScrollView(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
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
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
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
                                                                                      width: 40,
                                                                                      height: 40,
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                              FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                      maxChars: 16,
                                                                                                      replacement: 'â¦',
                                                                                                    ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).offblack,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FontWeight.normal,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                    ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                          Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            children: [
                                                                                              if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                  responsiveVisibility(
                                                                                                    context: context,
                                                                                                    desktop: false,
                                                                                                  ))
                                                                                                Icon(
                                                                                                  Icons.verified_user,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
                                                                                                ),
                                                                                              if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                Icon(
                                                                                                  Icons.verified_sharp,
                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                  size: 13,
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
                                                                                              width: 100,
                                                                                              height: 20,
                                                                                              decoration: BoxDecoration(),
                                                                                              child: Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Builder(
                                                                                                      builder: (context) {
                                                                                                        final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                        if (preacherRoles.isEmpty) {
                                                                                                          return EmptRolesWidget();
                                                                                                        }

                                                                                                        return ListView.separated(
                                                                                                          padding: EdgeInsets.zero,
                                                                                                          scrollDirection: Axis.horizontal,
                                                                                                          itemCount: preacherRoles.length,
                                                                                                          separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                          itemBuilder: (context, preacherRolesIndex) {
                                                                                                            final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                            return Container(
                                                                                                              decoration: BoxDecoration(
                                                                                                                borderRadius: BorderRadius.circular(4),
                                                                                                                border: Border.all(
                                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                ),
                                                                                                              ),
                                                                                                              child: Padding(
                                                                                                                padding: EdgeInsets.all(2),
                                                                                                                child: Text(
                                                                                                                  preacherRolesItem,
                                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                        font: GoogleFonts.inter(
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                                        fontSize: 11,
                                                                                                                        letterSpacing: 0.0,
                                                                                                                        fontWeight: FontWeight.w300,
                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                      ),
                                                                                                                ),
                                                                                                              ),
                                                                                                            );
                                                                                                          },
                                                                                                        );
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ].divide(SizedBox(height: 2)),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          Text(
                                                                            dateTimeFormat(
                                                                              "relative",
                                                                              functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                              locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                            ),
                                                                            style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                  font: GoogleFonts.readexPro(
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  fontSize: 12,
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FontWeight.normal,
                                                                                  fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                ),
                                                                          ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Text(
                                                                                FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                      font: GoogleFonts.readexPro(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                      fontSize: 14,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FontStyle.italic,
                                                                                    ),
                                                                              ),
                                                                              Icon(
                                                                                Icons.remove_red_eye_sharp,
                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                size: 18,
                                                                              ),
                                                                            ].divide(SizedBox(width: 5)),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            8,
                                                                            0,
                                                                            4),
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
                                                                        context
                                                                            .pushNamed(
                                                                          SermonOpenedWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'sermonId':
                                                                                serializeParam(
                                                                              allSermonssItem.id,
                                                                              ParamType.String,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );

                                                                        _model.isUserViewed4 =
                                                                            await SermonViewsTable().queryRows(
                                                                          queryFn: (q) => q
                                                                              .eqOrNull(
                                                                                'sermon_id',
                                                                                allSermonssItem.id,
                                                                              )
                                                                              .eqOrNull(
                                                                                'user_id',
                                                                                FFAppState().authUser.id,
                                                                              ),
                                                                        );
                                                                        if (!(_model.isUserViewed4 !=
                                                                                null &&
                                                                            (_model.isUserViewed4)!.isNotEmpty)) {
                                                                          _model.addViewer4 =
                                                                              await SermonViewsTable().insert({
                                                                            'sermon_id':
                                                                                allSermonssItem.id,
                                                                            'user_id':
                                                                                FFAppState().authUser.id,
                                                                            'church_id':
                                                                                FFAppState().authUser.currentChurchId,
                                                                          });
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              allSermonssItem.title,
                                                                              maxLines: 2,
                                                                              style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                    font: GoogleFonts.outfit(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).primaryText,
                                                                                    fontSize: 16,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              true)
                                                                            Icon(
                                                                              Icons.keyboard_double_arrow_right,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                          if (allSermonssItem.hasEpisodes ==
                                                                              false)
                                                                            Icon(
                                                                              Icons.keyboard_arrow_right_sharp,
                                                                              color: FlutterFlowTheme.of(context).secondary,
                                                                              size: 24,
                                                                            ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    allSermonssItem
                                                                        .content,
                                                                    maxLines: 3,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.readexPro(
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                          color:
                                                                              Color(0xFF57636C),
                                                                          fontSize:
                                                                              14,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.normal,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .labelMedium
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            0,
                                                                            4,
                                                                            0,
                                                                            4),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    _model.allSermons4 = await SermonsCall.call();

                                                                                    FFAppState().sermons = ((_model.allSermons?.jsonBody ?? '').toList().map<SermonStruct?>(SermonStruct.maybeFromMap).toList() as Iterable<SermonStruct?>).withoutNulls.toList().cast<SermonStruct>();
                                                                                    safeSetState(() {});
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 2000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                                (FFAppState().authUser.isSeniorPastor == true) &&
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                            if ((allSermonssItem.hasEpisodes == true) &&
                                                                                ((allSermonssItem.preacherId == FFAppState().authUser.id) && (FFAppState().authUser.isSeniorPastor == true) && ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.add,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    CreateEpisodeWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'sermonTitle': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                          ].divide(SizedBox(width: 10)),
                                                                        ),
                                                                        if ((allSermonssItem.preacherId == FFAppState().authUser.id) &&
                                                                            (FFAppState().authUser.isSeniorPastor ==
                                                                                true) &&
                                                                            (((FFAppState().userActionsId.where((e) => e == 44).toList().isNotEmpty) == true) ||
                                                                                ((FFAppState().userActionsId.where((e) => e == 43).toList().isNotEmpty) == true)))
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    height: 550,
                                                                                                    width: 300,
                                                                                                    child: SermonViewsWidget(
                                                                                                      viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                      sermonId: allSermonssItem.id,
                                                                                                      sermonTitle: allSermonssItem.title,
                                                                                                      churchId: allSermonssItem.churchId,
                                                                                                      stateId: allSermonssItem.stateId,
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
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              },
                                            );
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
                      );
                    } else {
                      return Column(
                        children: [
                          Align(
                            alignment: Alignment(0, 0),
                            child: TabBar(
                              isScrollable: true,
                              labelColor:
                                  FlutterFlowTheme.of(context).secondary,
                              unselectedLabelColor:
                                  FlutterFlowTheme.of(context).offblack,
                              labelStyle: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontWeight,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontStyle,
                                    ),
                                    letterSpacing: 0.0,
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontStyle,
                                  ),
                              unselectedLabelStyle: TextStyle(),
                              indicatorColor:
                                  FlutterFlowTheme.of(context).primary,
                              padding: EdgeInsets.all(4),
                              tabs: [
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'qdg8n5yu' /* All */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    '4wi2jnif' /* Single */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'keswh8u3' /* Series */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'i1zbn8hd' /* Viewed */,
                                  ),
                                ),
                                Tab(
                                  text: FFLocalizations.of(context).getText(
                                    'qv6t2cuh' /* Unviewed */,
                                  ),
                                ),
                              ],
                              controller: _model.broadcastedSermonsController,
                              onTap: (i) async {
                                [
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
                              controller: _model.broadcastedSermonsController,
                              children: [
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      14, 8, 14, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) => e.visibility != 1)
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Visibility(
                                                  visible: allSermonssItem
                                                              .visibility ==
                                                          2
                                                      ? (allSermonssItem
                                                              .stateId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId)
                                                      : (FFAppState()
                                                              .authUser
                                                              .visitorBeliefStatus ==
                                                          'true'),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      if (functions.searchItems(
                                                          allSermonssItem.title,
                                                          _model.textController
                                                              .text))
                                                        Expanded(
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          6,
                                                                          8,
                                                                          2),
                                                              child:
                                                                  SingleChildScrollView(
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Row(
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
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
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
                                                                                        width: 40,
                                                                                        height: 40,
                                                                                        decoration: BoxDecoration(
                                                                                          color: FlutterFlowTheme.of(context).offSurface,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
                                                                                                ' https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              width: 40,
                                                                                              height: 40,
                                                                                              fit: BoxFit.cover,
                                                                                            ),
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
                                                                                                  FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                        maxChars: 16,
                                                                                                        replacement: 'â¦',
                                                                                                      ),
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.normal,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                    responsiveVisibility(
                                                                                                      context: context,
                                                                                                      desktop: false,
                                                                                                    ))
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
                                                                                                  ),
                                                                                                if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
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
                                                                                                width: 100,
                                                                                                height: 20,
                                                                                                decoration: BoxDecoration(),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Builder(
                                                                                                        builder: (context) {
                                                                                                          final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                          if (preacherRoles.isEmpty) {
                                                                                                            return EmptRolesWidget();
                                                                                                          }

                                                                                                          return ListView.separated(
                                                                                                            padding: EdgeInsets.zero,
                                                                                                            scrollDirection: Axis.horizontal,
                                                                                                            itemCount: preacherRoles.length,
                                                                                                            separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                            itemBuilder: (context, preacherRolesIndex) {
                                                                                                              final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                              return Container(
                                                                                                                decoration: BoxDecoration(
                                                                                                                  borderRadius: BorderRadius.circular(4),
                                                                                                                  border: Border.all(
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                  ),
                                                                                                                ),
                                                                                                                child: Padding(
                                                                                                                  padding: EdgeInsets.all(2),
                                                                                                                  child: Text(
                                                                                                                    preacherRolesItem,
                                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                          font: GoogleFonts.inter(
                                                                                                                            fontWeight: FontWeight.w300,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                                          fontSize: 11,
                                                                                                                          letterSpacing: 0.0,
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              );
                                                                                                            },
                                                                                                          );
                                                                                                        },
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ].divide(SizedBox(height: 2)),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.end,
                                                                          children: [
                                                                            Text(
                                                                              dateTimeFormat(
                                                                                "relative",
                                                                                functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                                locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                              ),
                                                                              style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                    font: GoogleFonts.readexPro(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    fontSize: 12,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                            ),
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Text(
                                                                                  FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                  style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                        font: GoogleFonts.readexPro(
                                                                                          fontWeight: FontWeight.normal,
                                                                                          fontStyle: FontStyle.italic,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        fontSize: 14,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                ),
                                                                                Icon(
                                                                                  Icons.remove_red_eye_sharp,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                              ].divide(SizedBox(width: 5)),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              8,
                                                                              0,
                                                                              4),
                                                                      child:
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
                                                                          context
                                                                              .pushNamed(
                                                                            SermonOpenedWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'sermonId': serializeParam(
                                                                                allSermonssItem.id,
                                                                                ParamType.String,
                                                                              ),
                                                                              'sermonContent': serializeParam(
                                                                                allSermonssItem.content,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );

                                                                          _model.isUserViewedBroadccasted =
                                                                              await SermonViewsTable().queryRows(
                                                                            queryFn: (q) => q
                                                                                .eqOrNull(
                                                                                  'sermon_id',
                                                                                  allSermonssItem.id,
                                                                                )
                                                                                .eqOrNull(
                                                                                  'user_id',
                                                                                  FFAppState().authUser.id,
                                                                                ),
                                                                          );
                                                                          if (!(_model.isUserViewedBroadccasted != null &&
                                                                              (_model.isUserViewedBroadccasted)!.isNotEmpty)) {
                                                                            _model.addViewerBroadcasted =
                                                                                await SermonViewsTable().insert({
                                                                              'sermon_id': allSermonssItem.id,
                                                                              'user_id': FFAppState().authUser.id,
                                                                              'church_id': FFAppState().authUser.currentChurchId,
                                                                            });
                                                                          }

                                                                          safeSetState(
                                                                              () {});
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Text(
                                                                                allSermonssItem.title,
                                                                                maxLines: 2,
                                                                                style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                      font: GoogleFonts.outfit(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                      fontSize: 16,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                              ),
                                                                            ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                true)
                                                                              Icon(
                                                                                Icons.keyboard_double_arrow_right,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                false)
                                                                              Icon(
                                                                                Icons.keyboard_arrow_right_sharp,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      allSermonssItem
                                                                          .content,
                                                                      maxLines:
                                                                          3,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.readexPro(
                                                                              fontWeight: FontWeight.normal,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                Color(0xFF57636C),
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              4,
                                                                              0,
                                                                              4),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 4000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  } else {
                                                                                    context.safePop();
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                              if (allSermonssItem.hasEpisodes == true)
                                                                                FlutterFlowIconButton(
                                                                                  borderRadius: 8,
                                                                                  borderWidth: 1,
                                                                                  buttonSize: 33,
                                                                                  fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                  icon: Icon(
                                                                                    Icons.add,
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    size: 18,
                                                                                  ),
                                                                                  onPressed: () async {
                                                                                    context.pushNamed(
                                                                                      CreateEpisodeWidget.routeName,
                                                                                      queryParameters: {
                                                                                        'sermonId': serializeParam(
                                                                                          allSermonssItem.id,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                        'sermonTitle': serializeParam(
                                                                                          allSermonssItem.title,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                      }.withoutNulls,
                                                                                    );
                                                                                  },
                                                                                ),
                                                                            ].divide(SizedBox(width: 10)),
                                                                          ),
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: Container(
                                                                                                    height: double.infinity,
                                                                                                    width: double.infinity,
                                                                                                    child: SermonViewsWidget(
                                                                                                      viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                      sermonId: allSermonssItem.id,
                                                                                                      sermonTitle: allSermonssItem.title,
                                                                                                      churchId: allSermonssItem.churchId,
                                                                                                      stateId: allSermonssItem.stateId,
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
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.hasEpisodes == false) &&
                                                    (e.visibility != 1))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Visibility(
                                                  visible: allSermonssItem
                                                              .visibility ==
                                                          2
                                                      ? (allSermonssItem
                                                              .stateId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId)
                                                      : (FFAppState()
                                                              .authUser
                                                              .visitorBeliefStatus ==
                                                          'true'),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      if (functions.searchItems(
                                                          allSermonssItem.title,
                                                          _model.textController
                                                              .text))
                                                        Expanded(
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          6,
                                                                          8,
                                                                          2),
                                                              child:
                                                                  SingleChildScrollView(
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Row(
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
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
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
                                                                                        width: 40,
                                                                                        height: 40,
                                                                                        decoration: BoxDecoration(
                                                                                          color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
                                                                                                ' https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              width: 40,
                                                                                              height: 40,
                                                                                              fit: BoxFit.cover,
                                                                                            ),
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
                                                                                                  FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                        maxChars: 16,
                                                                                                        replacement: 'â¦',
                                                                                                      ),
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.normal,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                    responsiveVisibility(
                                                                                                      context: context,
                                                                                                      desktop: false,
                                                                                                    ))
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
                                                                                                  ),
                                                                                                if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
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
                                                                                                width: 100,
                                                                                                height: 20,
                                                                                                decoration: BoxDecoration(),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Builder(
                                                                                                        builder: (context) {
                                                                                                          final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                          if (preacherRoles.isEmpty) {
                                                                                                            return EmptRolesWidget();
                                                                                                          }

                                                                                                          return ListView.separated(
                                                                                                            padding: EdgeInsets.zero,
                                                                                                            scrollDirection: Axis.horizontal,
                                                                                                            itemCount: preacherRoles.length,
                                                                                                            separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                            itemBuilder: (context, preacherRolesIndex) {
                                                                                                              final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                              return Container(
                                                                                                                decoration: BoxDecoration(
                                                                                                                  borderRadius: BorderRadius.circular(4),
                                                                                                                  border: Border.all(
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                  ),
                                                                                                                ),
                                                                                                                child: Padding(
                                                                                                                  padding: EdgeInsets.all(2),
                                                                                                                  child: Text(
                                                                                                                    preacherRolesItem,
                                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                          font: GoogleFonts.inter(
                                                                                                                            fontWeight: FontWeight.w300,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                                          fontSize: 11,
                                                                                                                          letterSpacing: 0.0,
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              );
                                                                                                            },
                                                                                                          );
                                                                                                        },
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ].divide(SizedBox(height: 2)),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.end,
                                                                          children: [
                                                                            Text(
                                                                              dateTimeFormat(
                                                                                "relative",
                                                                                functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                                locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                              ),
                                                                              style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                    font: GoogleFonts.readexPro(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    fontSize: 12,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                            ),
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Text(
                                                                                  FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                  style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                        font: GoogleFonts.readexPro(
                                                                                          fontWeight: FontWeight.normal,
                                                                                          fontStyle: FontStyle.italic,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        fontSize: 14,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                ),
                                                                                Icon(
                                                                                  Icons.remove_red_eye_sharp,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                              ].divide(SizedBox(width: 5)),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              8,
                                                                              0,
                                                                              4),
                                                                      child:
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
                                                                          context
                                                                              .pushNamed(
                                                                            SermonOpenedWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'sermonId': serializeParam(
                                                                                allSermonssItem.id,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );

                                                                          _model.isUserViewed2BroadCasted =
                                                                              await SermonViewsTable().queryRows(
                                                                            queryFn: (q) => q
                                                                                .eqOrNull(
                                                                                  'sermon_id',
                                                                                  allSermonssItem.id,
                                                                                )
                                                                                .eqOrNull(
                                                                                  'user_id',
                                                                                  FFAppState().authUser.id,
                                                                                ),
                                                                          );
                                                                          if (!(_model.isUserViewed2BroadCasted != null &&
                                                                              (_model.isUserViewed2BroadCasted)!.isNotEmpty)) {
                                                                            _model.addViewer2BroadCasted =
                                                                                await SermonViewsTable().insert({
                                                                              'sermon_id': allSermonssItem.id,
                                                                              'user_id': FFAppState().authUser.id,
                                                                              'church_id': FFAppState().authUser.currentChurchId,
                                                                            });
                                                                          }

                                                                          safeSetState(
                                                                              () {});
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Text(
                                                                                allSermonssItem.title,
                                                                                maxLines: 2,
                                                                                style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                      font: GoogleFonts.outfit(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                      fontSize: 16,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                              ),
                                                                            ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                true)
                                                                              Icon(
                                                                                Icons.keyboard_double_arrow_right,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                false)
                                                                              Icon(
                                                                                Icons.keyboard_arrow_right_sharp,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      allSermonssItem
                                                                          .content,
                                                                      maxLines:
                                                                          3,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.readexPro(
                                                                              fontWeight: FontWeight.normal,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                Color(0xFF57636C),
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              4,
                                                                              0,
                                                                              4),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 4000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  } else {
                                                                                    context.safePop();
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                              if (allSermonssItem.hasEpisodes == true)
                                                                                FlutterFlowIconButton(
                                                                                  borderRadius: 8,
                                                                                  borderWidth: 1,
                                                                                  buttonSize: 33,
                                                                                  fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                  icon: Icon(
                                                                                    Icons.add,
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    size: 18,
                                                                                  ),
                                                                                  onPressed: () async {
                                                                                    context.pushNamed(
                                                                                      CreateEpisodeWidget.routeName,
                                                                                      queryParameters: {
                                                                                        'sermonId': serializeParam(
                                                                                          allSermonssItem.id,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                        'sermonTitle': serializeParam(
                                                                                          allSermonssItem.title,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                      }.withoutNulls,
                                                                                    );
                                                                                  },
                                                                                ),
                                                                            ].divide(SizedBox(width: 10)),
                                                                          ),
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: SermonViewsWidget(
                                                                                                    viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                    sermonId: allSermonssItem.id,
                                                                                                    sermonTitle: allSermonssItem.title,
                                                                                                    churchId: allSermonssItem.churchId,
                                                                                                    stateId: allSermonssItem.stateId,
                                                                                                  ),
                                                                                                ),
                                                                                              );
                                                                                            },
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    (e.hasEpisodes == true) &&
                                                    (e.visibility != 1))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Visibility(
                                                  visible: allSermonssItem
                                                              .visibility ==
                                                          2
                                                      ? (allSermonssItem
                                                              .stateId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId)
                                                      : (FFAppState()
                                                              .authUser
                                                              .visitorBeliefStatus ==
                                                          'true'),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      if (functions.searchItems(
                                                          allSermonssItem.title,
                                                          _model.textController
                                                              .text))
                                                        Expanded(
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          6,
                                                                          8,
                                                                          2),
                                                              child:
                                                                  SingleChildScrollView(
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Row(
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
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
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
                                                                                        width: 40,
                                                                                        height: 40,
                                                                                        decoration: BoxDecoration(
                                                                                          color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
                                                                                                ' https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              width: 40,
                                                                                              height: 40,
                                                                                              fit: BoxFit.cover,
                                                                                            ),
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
                                                                                                  FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                        maxChars: 16,
                                                                                                        replacement: 'â¦',
                                                                                                      ),
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.normal,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                    responsiveVisibility(
                                                                                                      context: context,
                                                                                                      desktop: false,
                                                                                                    ))
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
                                                                                                  ),
                                                                                                if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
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
                                                                                                width: 100,
                                                                                                height: 20,
                                                                                                decoration: BoxDecoration(),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Builder(
                                                                                                        builder: (context) {
                                                                                                          final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                          if (preacherRoles.isEmpty) {
                                                                                                            return EmptRolesWidget();
                                                                                                          }

                                                                                                          return ListView.separated(
                                                                                                            padding: EdgeInsets.zero,
                                                                                                            scrollDirection: Axis.horizontal,
                                                                                                            itemCount: preacherRoles.length,
                                                                                                            separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                            itemBuilder: (context, preacherRolesIndex) {
                                                                                                              final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                              return Container(
                                                                                                                decoration: BoxDecoration(
                                                                                                                  borderRadius: BorderRadius.circular(4),
                                                                                                                  border: Border.all(
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                  ),
                                                                                                                ),
                                                                                                                child: Padding(
                                                                                                                  padding: EdgeInsets.all(2),
                                                                                                                  child: Text(
                                                                                                                    preacherRolesItem,
                                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                          font: GoogleFonts.inter(
                                                                                                                            fontWeight: FontWeight.w300,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                                          fontSize: 11,
                                                                                                                          letterSpacing: 0.0,
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              );
                                                                                                            },
                                                                                                          );
                                                                                                        },
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ].divide(SizedBox(height: 2)),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.end,
                                                                          children: [
                                                                            Text(
                                                                              dateTimeFormat(
                                                                                "relative",
                                                                                functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                                locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                              ),
                                                                              style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                    font: GoogleFonts.readexPro(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    fontSize: 12,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                            ),
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Text(
                                                                                  FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                  style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                        font: GoogleFonts.readexPro(
                                                                                          fontWeight: FontWeight.normal,
                                                                                          fontStyle: FontStyle.italic,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        fontSize: 14,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                ),
                                                                                Icon(
                                                                                  Icons.remove_red_eye_sharp,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                              ].divide(SizedBox(width: 5)),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              8,
                                                                              0,
                                                                              4),
                                                                      child:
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
                                                                          context
                                                                              .pushNamed(
                                                                            SermonOpenedWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'sermonId': serializeParam(
                                                                                allSermonssItem.id,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );

                                                                          _model.isUserViewed3Broadcasted =
                                                                              await SermonViewsTable().queryRows(
                                                                            queryFn: (q) => q
                                                                                .eqOrNull(
                                                                                  'sermon_id',
                                                                                  allSermonssItem.id,
                                                                                )
                                                                                .eqOrNull(
                                                                                  'user_id',
                                                                                  FFAppState().authUser.id,
                                                                                ),
                                                                          );
                                                                          if (!(_model.isUserViewed3Broadcasted != null &&
                                                                              (_model.isUserViewed3Broadcasted)!.isNotEmpty)) {
                                                                            _model.addViewer3Broadcasted =
                                                                                await SermonViewsTable().insert({
                                                                              'sermon_id': allSermonssItem.id,
                                                                              'user_id': FFAppState().authUser.id,
                                                                              'church_id': FFAppState().authUser.currentChurchId,
                                                                            });
                                                                          }

                                                                          safeSetState(
                                                                              () {});
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Text(
                                                                                allSermonssItem.title,
                                                                                maxLines: 2,
                                                                                style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                      font: GoogleFonts.outfit(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                      fontSize: 16,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                              ),
                                                                            ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                true)
                                                                              Icon(
                                                                                Icons.keyboard_double_arrow_right,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                false)
                                                                              Icon(
                                                                                Icons.keyboard_arrow_right_sharp,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      allSermonssItem
                                                                          .content,
                                                                      maxLines:
                                                                          3,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.readexPro(
                                                                              fontWeight: FontWeight.normal,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                Color(0xFF57636C),
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              4,
                                                                              0,
                                                                              4),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 4000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  } else {
                                                                                    context.safePop();
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                              if (allSermonssItem.hasEpisodes == true)
                                                                                FlutterFlowIconButton(
                                                                                  borderRadius: 8,
                                                                                  borderWidth: 1,
                                                                                  buttonSize: 33,
                                                                                  fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                  icon: Icon(
                                                                                    Icons.add,
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    size: 18,
                                                                                  ),
                                                                                  onPressed: () async {
                                                                                    context.pushNamed(
                                                                                      CreateEpisodeWidget.routeName,
                                                                                      queryParameters: {
                                                                                        'sermonId': serializeParam(
                                                                                          allSermonssItem.id,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                        'sermonTitle': serializeParam(
                                                                                          allSermonssItem.title,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                      }.withoutNulls,
                                                                                    );
                                                                                  },
                                                                                ),
                                                                            ].divide(SizedBox(width: 10)),
                                                                          ),
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: SermonViewsWidget(
                                                                                                    viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                    sermonId: allSermonssItem.id,
                                                                                                    sermonTitle: allSermonssItem.title,
                                                                                                    churchId: allSermonssItem.churchId,
                                                                                                    stateId: allSermonssItem.stateId,
                                                                                                  ),
                                                                                                ),
                                                                                              );
                                                                                            },
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    _model.view
                                                        .contains(e.id) &&
                                                    (e.visibility != 1))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Visibility(
                                                  visible: allSermonssItem
                                                              .visibility ==
                                                          2
                                                      ? (allSermonssItem
                                                              .stateId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId)
                                                      : (FFAppState()
                                                              .authUser
                                                              .visitorBeliefStatus ==
                                                          'true'),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      if (functions.searchItems(
                                                          allSermonssItem.title,
                                                          _model.textController
                                                              .text))
                                                        Expanded(
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          6,
                                                                          8,
                                                                          2),
                                                              child:
                                                                  SingleChildScrollView(
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Row(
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
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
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
                                                                                        width: 40,
                                                                                        height: 40,
                                                                                        decoration: BoxDecoration(
                                                                                          color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
                                                                                                ' https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              width: 40,
                                                                                              height: 40,
                                                                                              fit: BoxFit.cover,
                                                                                            ),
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
                                                                                                  FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                        maxChars: 16,
                                                                                                        replacement: 'â¦',
                                                                                                      ),
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.normal,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                    responsiveVisibility(
                                                                                                      context: context,
                                                                                                      desktop: false,
                                                                                                    ))
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
                                                                                                  ),
                                                                                                if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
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
                                                                                                width: 100,
                                                                                                height: 20,
                                                                                                decoration: BoxDecoration(),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Builder(
                                                                                                        builder: (context) {
                                                                                                          final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                          if (preacherRoles.isEmpty) {
                                                                                                            return EmptRolesWidget();
                                                                                                          }

                                                                                                          return ListView.separated(
                                                                                                            padding: EdgeInsets.zero,
                                                                                                            scrollDirection: Axis.horizontal,
                                                                                                            itemCount: preacherRoles.length,
                                                                                                            separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                            itemBuilder: (context, preacherRolesIndex) {
                                                                                                              final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                              return Container(
                                                                                                                decoration: BoxDecoration(
                                                                                                                  borderRadius: BorderRadius.circular(4),
                                                                                                                  border: Border.all(
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                  ),
                                                                                                                ),
                                                                                                                child: Padding(
                                                                                                                  padding: EdgeInsets.all(2),
                                                                                                                  child: Text(
                                                                                                                    preacherRolesItem,
                                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                          font: GoogleFonts.inter(
                                                                                                                            fontWeight: FontWeight.w300,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                                          fontSize: 11,
                                                                                                                          letterSpacing: 0.0,
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              );
                                                                                                            },
                                                                                                          );
                                                                                                        },
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ].divide(SizedBox(height: 2)),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.end,
                                                                          children: [
                                                                            Text(
                                                                              dateTimeFormat(
                                                                                "relative",
                                                                                functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                                locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                              ),
                                                                              style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                    font: GoogleFonts.readexPro(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    fontSize: 12,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                            ),
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Text(
                                                                                  FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                  style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                        font: GoogleFonts.readexPro(
                                                                                          fontWeight: FontWeight.normal,
                                                                                          fontStyle: FontStyle.italic,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        fontSize: 14,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                ),
                                                                                Icon(
                                                                                  Icons.remove_red_eye_sharp,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                              ].divide(SizedBox(width: 5)),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              8,
                                                                              0,
                                                                              4),
                                                                      child:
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
                                                                          context
                                                                              .pushNamed(
                                                                            SermonOpenedWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'sermonId': serializeParam(
                                                                                allSermonssItem.id,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );

                                                                          _model.isUserViewed5Broadcasted =
                                                                              await SermonViewsTable().queryRows(
                                                                            queryFn: (q) => q
                                                                                .eqOrNull(
                                                                                  'sermon_id',
                                                                                  allSermonssItem.id,
                                                                                )
                                                                                .eqOrNull(
                                                                                  'user_id',
                                                                                  FFAppState().authUser.id,
                                                                                ),
                                                                          );
                                                                          if (!(_model.isUserViewed5Broadcasted != null &&
                                                                              (_model.isUserViewed5Broadcasted)!.isNotEmpty)) {
                                                                            _model.addViewer5Broadcasted =
                                                                                await SermonViewsTable().insert({
                                                                              'sermon_id': allSermonssItem.id,
                                                                              'user_id': FFAppState().authUser.id,
                                                                              'church_id': FFAppState().authUser.currentChurchId,
                                                                            });
                                                                          }

                                                                          safeSetState(
                                                                              () {});
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Text(
                                                                                allSermonssItem.title,
                                                                                maxLines: 2,
                                                                                style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                      font: GoogleFonts.outfit(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                      fontSize: 16,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                              ),
                                                                            ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                true)
                                                                              Icon(
                                                                                Icons.keyboard_double_arrow_right,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                false)
                                                                              Icon(
                                                                                Icons.keyboard_arrow_right_sharp,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      allSermonssItem
                                                                          .content,
                                                                      maxLines:
                                                                          3,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.readexPro(
                                                                              fontWeight: FontWeight.normal,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                Color(0xFF57636C),
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              4,
                                                                              0,
                                                                              4),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 4000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  } else {
                                                                                    context.safePop();
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                              if (allSermonssItem.hasEpisodes == true)
                                                                                FlutterFlowIconButton(
                                                                                  borderRadius: 8,
                                                                                  borderWidth: 1,
                                                                                  buttonSize: 33,
                                                                                  fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                  icon: Icon(
                                                                                    Icons.add,
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    size: 18,
                                                                                  ),
                                                                                  onPressed: () async {
                                                                                    context.pushNamed(
                                                                                      CreateEpisodeWidget.routeName,
                                                                                      queryParameters: {
                                                                                        'sermonId': serializeParam(
                                                                                          allSermonssItem.id,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                        'sermonTitle': serializeParam(
                                                                                          allSermonssItem.title,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                      }.withoutNulls,
                                                                                    );
                                                                                  },
                                                                                ),
                                                                            ].divide(SizedBox(width: 10)),
                                                                          ),
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: SermonViewsWidget(
                                                                                                    viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                    sermonId: allSermonssItem.id,
                                                                                                    sermonTitle: allSermonssItem.title,
                                                                                                    stateId: allSermonssItem.stateId,
                                                                                                    churchId: allSermonssItem.churchId,
                                                                                                  ),
                                                                                                ),
                                                                                              );
                                                                                            },
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16, 8, 16, 0),
                                  child: SingleChildScrollView(
                                    primary: false,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Builder(
                                          builder: (context) {
                                            final allSermonss = FFAppState()
                                                .sermons
                                                .where((e) =>
                                                    !_model.view
                                                        .contains(e.id) &&
                                                    (e.visibility != 1))
                                                .toList();
                                            if (allSermonss.isEmpty) {
                                              return Center(
                                                child: EmptyListsimpleWidget(),
                                              );
                                            }

                                            return ListView.separated(
                                              padding: EdgeInsets.fromLTRB(
                                                0,
                                                16,
                                                0,
                                                0,
                                              ),
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount: allSermonss.length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 16),
                                              itemBuilder:
                                                  (context, allSermonssIndex) {
                                                final allSermonssItem =
                                                    allSermonss[
                                                        allSermonssIndex];
                                                return Visibility(
                                                  visible: allSermonssItem
                                                              .visibility ==
                                                          2
                                                      ? (allSermonssItem
                                                              .stateId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId)
                                                      : (FFAppState()
                                                              .authUser
                                                              .visitorBeliefStatus ==
                                                          'true'),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      if (functions.searchItems(
                                                          allSermonssItem.title,
                                                          _model.textController
                                                              .text))
                                                        Expanded(
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          6,
                                                                          8,
                                                                          2),
                                                              child:
                                                                  SingleChildScrollView(
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Row(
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
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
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
                                                                                        width: 40,
                                                                                        height: 40,
                                                                                        decoration: BoxDecoration(
                                                                                          color: FlutterFlowTheme.of(context).primaryBackground,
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
                                                                                                FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.preacherPhoto,
                                                                                                ' https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                                              ),
                                                                                              width: 40,
                                                                                              height: 40,
                                                                                              fit: BoxFit.cover,
                                                                                            ),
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
                                                                                                  FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull!.preacherName.maybeHandleOverflow(
                                                                                                        maxChars: 16,
                                                                                                        replacement: 'â¦',
                                                                                                      ),
                                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                        font: GoogleFonts.inter(
                                                                                                          fontWeight: FontWeight.normal,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                        color: FlutterFlowTheme.of(context).offblack,
                                                                                                        letterSpacing: 0.0,
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                if ((FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.isSeniorPastor == true) &&
                                                                                                    responsiveVisibility(
                                                                                                      context: context,
                                                                                                      desktop: false,
                                                                                                    ))
                                                                                                  Icon(
                                                                                                    Icons.verified_user,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
                                                                                                  ),
                                                                                                if (FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().firstOrNull?.verified == true)
                                                                                                  Icon(
                                                                                                    Icons.verified_sharp,
                                                                                                    color: FlutterFlowTheme.of(context).primary,
                                                                                                    size: 13,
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
                                                                                                width: 100,
                                                                                                height: 20,
                                                                                                decoration: BoxDecoration(),
                                                                                                child: Row(
                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                  children: [
                                                                                                    Expanded(
                                                                                                      child: Builder(
                                                                                                        builder: (context) {
                                                                                                          final preacherRoles = FFAppState().sermonViewSlider.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.roles.firstOrNull).withoutNulls.toList();
                                                                                                          if (preacherRoles.isEmpty) {
                                                                                                            return EmptRolesWidget();
                                                                                                          }

                                                                                                          return ListView.separated(
                                                                                                            padding: EdgeInsets.zero,
                                                                                                            scrollDirection: Axis.horizontal,
                                                                                                            itemCount: preacherRoles.length,
                                                                                                            separatorBuilder: (_, __) => SizedBox(width: 5),
                                                                                                            itemBuilder: (context, preacherRolesIndex) {
                                                                                                              final preacherRolesItem = preacherRoles[preacherRolesIndex];
                                                                                                              return Container(
                                                                                                                decoration: BoxDecoration(
                                                                                                                  borderRadius: BorderRadius.circular(4),
                                                                                                                  border: Border.all(
                                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                  ),
                                                                                                                ),
                                                                                                                child: Padding(
                                                                                                                  padding: EdgeInsets.all(2),
                                                                                                                  child: Text(
                                                                                                                    preacherRolesItem,
                                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                          font: GoogleFonts.inter(
                                                                                                                            fontWeight: FontWeight.w300,
                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                          ),
                                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                                          fontSize: 11,
                                                                                                                          letterSpacing: 0.0,
                                                                                                                          fontWeight: FontWeight.w300,
                                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                        ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              );
                                                                                                            },
                                                                                                          );
                                                                                                        },
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ].divide(SizedBox(height: 2)),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.end,
                                                                          children: [
                                                                            Text(
                                                                              dateTimeFormat(
                                                                                "relative",
                                                                                functions.txtToTimestampp(allSermonssItem.createdAt),
                                                                                locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                              ),
                                                                              style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                    font: GoogleFonts.readexPro(
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                    ),
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    fontSize: 12,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FontWeight.normal,
                                                                                    fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                  ),
                                                                            ),
                                                                            Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Text(
                                                                                  FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
                                                                                  style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                        font: GoogleFonts.readexPro(
                                                                                          fontWeight: FontWeight.normal,
                                                                                          fontStyle: FontStyle.italic,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).lebelText,
                                                                                        fontSize: 14,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FontStyle.italic,
                                                                                      ),
                                                                                ),
                                                                                Icon(
                                                                                  Icons.remove_red_eye_sharp,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                              ].divide(SizedBox(width: 5)),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              8,
                                                                              0,
                                                                              4),
                                                                      child:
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
                                                                          context
                                                                              .pushNamed(
                                                                            SermonOpenedWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'sermonId': serializeParam(
                                                                                allSermonssItem.id,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );

                                                                          _model.isUserViewed4Broadcasted =
                                                                              await SermonViewsTable().queryRows(
                                                                            queryFn: (q) => q
                                                                                .eqOrNull(
                                                                                  'sermon_id',
                                                                                  allSermonssItem.id,
                                                                                )
                                                                                .eqOrNull(
                                                                                  'user_id',
                                                                                  FFAppState().authUser.id,
                                                                                ),
                                                                          );
                                                                          if (!(_model.isUserViewed4Broadcasted != null &&
                                                                              (_model.isUserViewed4Broadcasted)!.isNotEmpty)) {
                                                                            _model.addViewer4Broadcasted =
                                                                                await SermonViewsTable().insert({
                                                                              'sermon_id': allSermonssItem.id,
                                                                              'user_id': FFAppState().authUser.id,
                                                                              'church_id': FFAppState().authUser.currentChurchId,
                                                                            });
                                                                          }

                                                                          safeSetState(
                                                                              () {});
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Text(
                                                                                allSermonssItem.title,
                                                                                maxLines: 2,
                                                                                style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                      font: GoogleFonts.outfit(
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                      ),
                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                      fontSize: 16,
                                                                                      letterSpacing: 0.0,
                                                                                      fontWeight: FontWeight.normal,
                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                    ),
                                                                              ),
                                                                            ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                true)
                                                                              Icon(
                                                                                Icons.keyboard_double_arrow_right,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                            if (allSermonssItem.hasEpisodes ==
                                                                                false)
                                                                              Icon(
                                                                                Icons.keyboard_arrow_right_sharp,
                                                                                color: FlutterFlowTheme.of(context).secondary,
                                                                                size: 24,
                                                                              ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      allSermonssItem
                                                                          .content,
                                                                      maxLines:
                                                                          3,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.readexPro(
                                                                              fontWeight: FontWeight.normal,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                Color(0xFF57636C),
                                                                            fontSize:
                                                                                14,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.normal,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              4,
                                                                              0,
                                                                              4),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  var confirmDialogResponse = await showDialog<bool>(
                                                                                        context: context,
                                                                                        builder: (alertDialogContext) {
                                                                                          return AlertDialog(
                                                                                            title: Text('Deleting Sermon'),
                                                                                            content: Text('confirm?'),
                                                                                            actions: [
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                                child: Text('Cancel'),
                                                                                              ),
                                                                                              TextButton(
                                                                                                onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                                child: Text('Confirm'),
                                                                                              ),
                                                                                            ],
                                                                                          );
                                                                                        },
                                                                                      ) ??
                                                                                      false;
                                                                                  if (confirmDialogResponse) {
                                                                                    await SermonsTable().delete(
                                                                                      matchingRows: (rows) => rows.eqOrNull(
                                                                                        'id',
                                                                                        allSermonssItem.id,
                                                                                      ),
                                                                                    );
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'sermon deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 4000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  } else {
                                                                                    context.safePop();
                                                                                  }

                                                                                  safeSetState(() {});
                                                                                },
                                                                              ),
                                                                              FlutterFlowIconButton(
                                                                                borderRadius: 8,
                                                                                borderWidth: 1,
                                                                                buttonSize: 33,
                                                                                fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                icon: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                  size: 18,
                                                                                ),
                                                                                onPressed: () async {
                                                                                  context.pushNamed(
                                                                                    EditSermonWidget.routeName,
                                                                                    queryParameters: {
                                                                                      'sermonId': serializeParam(
                                                                                        allSermonssItem.id,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'visibility': serializeParam(
                                                                                        allSermonssItem.visibility,
                                                                                        ParamType.int,
                                                                                      ),
                                                                                      'preacherId': serializeParam(
                                                                                        allSermonssItem.preacherId,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'hasEpisodes': serializeParam(
                                                                                        allSermonssItem.hasEpisodes,
                                                                                        ParamType.bool,
                                                                                      ),
                                                                                      'pdfs': serializeParam(
                                                                                        allSermonssItem.pdfs,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'audios': serializeParam(
                                                                                        allSermonssItem.audios,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'youtubeLinks': serializeParam(
                                                                                        allSermonssItem.youTubeLinks,
                                                                                        ParamType.String,
                                                                                        isList: true,
                                                                                      ),
                                                                                      'preacherName': serializeParam(
                                                                                        allSermonssItem.preacherName,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'createdById': serializeParam(
                                                                                        allSermonssItem.createdById,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'title': serializeParam(
                                                                                        allSermonssItem.title,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'content': serializeParam(
                                                                                        allSermonssItem.content,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                      'introduction': serializeParam(
                                                                                        allSermonssItem.introduction,
                                                                                        ParamType.String,
                                                                                      ),
                                                                                    }.withoutNulls,
                                                                                  );
                                                                                },
                                                                              ),
                                                                              if (allSermonssItem.hasEpisodes == true)
                                                                                FlutterFlowIconButton(
                                                                                  borderRadius: 8,
                                                                                  borderWidth: 1,
                                                                                  buttonSize: 33,
                                                                                  fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                  icon: Icon(
                                                                                    Icons.add,
                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                    size: 18,
                                                                                  ),
                                                                                  onPressed: () async {
                                                                                    context.pushNamed(
                                                                                      CreateEpisodeWidget.routeName,
                                                                                      queryParameters: {
                                                                                        'sermonId': serializeParam(
                                                                                          allSermonssItem.id,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                        'sermonTitle': serializeParam(
                                                                                          allSermonssItem.title,
                                                                                          ParamType.String,
                                                                                        ),
                                                                                      }.withoutNulls,
                                                                                    );
                                                                                  },
                                                                                ),
                                                                            ].divide(SizedBox(width: 10)),
                                                                          ),
                                                                          Container(
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(4),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Builder(
                                                                                    builder: (context) => Padding(
                                                                                      padding: EdgeInsets.all(2),
                                                                                      child: FlutterFlowIconButton(
                                                                                        borderRadius: 8,
                                                                                        borderWidth: 1,
                                                                                        buttonSize: 33,
                                                                                        fillColor: FlutterFlowTheme.of(context).offSurface,
                                                                                        icon: Icon(
                                                                                          Icons.remove_red_eye,
                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                          size: 18,
                                                                                        ),
                                                                                        onPressed: () async {
                                                                                          await showDialog(
                                                                                            barrierColor: FlutterFlowTheme.of(context).transparent,
                                                                                            context: context,
                                                                                            builder: (dialogContext) {
                                                                                              return Dialog(
                                                                                                elevation: 0,
                                                                                                insetPadding: EdgeInsets.zero,
                                                                                                backgroundColor: Colors.transparent,
                                                                                                alignment: AlignmentDirectional(0, 0).resolve(Directionality.of(context)),
                                                                                                child: GestureDetector(
                                                                                                  onTap: () {
                                                                                                    FocusScope.of(dialogContext).unfocus();
                                                                                                    FocusManager.instance.primaryFocus?.unfocus();
                                                                                                  },
                                                                                                  child: SermonViewsWidget(
                                                                                                    viewersId: FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().map((e) => e.userId).toList(),
                                                                                                    sermonId: allSermonssItem.id,
                                                                                                    sermonTitle: allSermonssItem.title,
                                                                                                    churchId: allSermonssItem.churchId,
                                                                                                    stateId: allSermonssItem.stateId,
                                                                                                  ),
                                                                                                ),
                                                                                              );
                                                                                            },
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  Text(
                                                                                    FFAppState().allSermonsViewers.where((e) => e.sermonId == allSermonssItem.id).toList().length.toString(),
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
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            );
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
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
