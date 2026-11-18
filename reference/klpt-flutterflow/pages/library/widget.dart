import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/rectangle_shimmerring_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/library/library_shimmering/library_shimmering_widget.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:badges/badges.dart' as badges;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

import 'library_model.dart';
export 'library_model.dart';

class LibraryWidget extends StatefulWidget {
  const LibraryWidget({super.key});

  static String routeName = 'library';
  static String routePath = 'library';

  @override
  State<LibraryWidget> createState() => _LibraryWidgetState();
}

class _LibraryWidgetState extends State<LibraryWidget> {
  late LibraryModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LibraryModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        Future(() async {
          _model.getLibraryItems = await LibraryCall.call();

          FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '')
                  .toList()
                  .map<LibraryStruct?>(LibraryStruct.maybeFromMap)
                  .toList() as Iterable<LibraryStruct?>)
              .withoutNulls
              .toList()
              .cast<LibraryStruct>();
          safeSetState(() {});
        }),
        Future(() async {
          _model.getLibraryUserAccess = await LibraryUserAccessCall.call();

          FFAppState().libraryUserAccess =
              ((_model.getLibraryUserAccess?.jsonBody ?? '')
                      .toList()
                      .map<LibraryUserAccessStruct?>(
                          LibraryUserAccessStruct.maybeFromMap)
                      .toList() as Iterable<LibraryUserAccessStruct?>)
                  .withoutNulls
                  .toList()
                  .cast<LibraryUserAccessStruct>();
          safeSetState(() {});
        }),
      ]);
      _model.isLoaded = true;
      safeSetState(() {});
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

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
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            context.pushNamed(AddLibraryItemWidget.routeName);
          },
          backgroundColor: FlutterFlowTheme.of(context).offSurface,
          elevation: 8,
          label: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              FutureBuilder<List<LibraryAccessRequestsRow>>(
                future: LibraryAccessRequestsTable().queryRows(
                  queryFn: (q) => q
                      .eqOrNull(
                        'author_id',
                        FFAppState().authUser.id,
                      )
                      .eqOrNull(
                        'status',
                        0,
                      ),
                ),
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
                  List<LibraryAccessRequestsRow>
                      badgeLibraryAccessRequestsRowList = snapshot.data!;

                  return badges.Badge(
                    badgeContent: Text(
                      valueOrDefault<String>(
                        badgeLibraryAccessRequestsRowList.length.toString(),
                        '0',
                      ),
                      style: FlutterFlowTheme.of(context).titleSmall.override(
                            font: GoogleFonts.inter(
                              fontWeight: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .fontStyle,
                            ),
                            color: Colors.white,
                            fontSize: 12,
                            letterSpacing: 0.0,
                            fontWeight: FlutterFlowTheme.of(context)
                                .titleSmall
                                .fontWeight,
                            fontStyle: FlutterFlowTheme.of(context)
                                .titleSmall
                                .fontStyle,
                          ),
                    ),
                    showBadge: true,
                    shape: badges.BadgeShape.circle,
                    badgeColor: FlutterFlowTheme.of(context).primary,
                    elevation: 4,
                    padding: EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
                    position: badges.BadgePosition.topEnd(),
                    animationType: badges.BadgeAnimationType.scale,
                    toAnimate: true,
                    child: FlutterFlowIconButton(
                      borderColor: FlutterFlowTheme.of(context).primary,
                      borderRadius: 20,
                      buttonSize: 40,
                      fillColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                      icon: Icon(
                        Icons.list_alt,
                        color: FlutterFlowTheme.of(context).primary,
                        size: 24,
                      ),
                      onPressed: () async {
                        context.pushNamed(LibraryAccessRequestWidget.routeName);
                      },
                    ),
                  );
                },
              ),
              FlutterFlowIconButton(
                borderColor: FlutterFlowTheme.of(context).primary,
                borderRadius: 20,
                buttonSize: 40,
                fillColor: FlutterFlowTheme.of(context).secondaryBackground,
                icon: Icon(
                  Icons.add,
                  color: FlutterFlowTheme.of(context).primary,
                  size: 24,
                ),
                onPressed: () async {
                  context.pushNamed(AddLibraryItemWidget.routeName);
                },
              ),
            ].divide(SizedBox(width: 18)),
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
                          'https://images.unsplash.com/photo-1748136575573-a69d27638849?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHNlYXJjaHwxN3x8Ym9va3MlMjBhdWRpb3N8ZW58MHx8fHwxNzUyNTc2MTgyfDA&ixlib=rb-4.1.0&q=80&w=1080',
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
                                    'dsd0ic8j' /* LIBRARY */,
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
                                              'frn1etev' /* Search item  here ... */,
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
                        'v07p0h8s' /* Local church */,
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
                        'q6w9a4qs' /* Broadcasted  */,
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
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(16, 24, 16, 24),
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
                                    _model.library = Library.book;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.book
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
                                              '4ysl7rzp' /* Books */,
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
                                                  color: _model.library ==
                                                          Library.book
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
                                    _model.library = Library.audio;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.audio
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
                                              'ckgkje5o' /* Audios */,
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
                                                  color: _model.library ==
                                                          Library.audio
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
                                    _model.library = Library.youtube;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Library.youtube == _model.library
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
                                              'l8hiu433' /* Youtube */,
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
                                                  color: _model.library ==
                                                          Library.youtube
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
                                    _model.library = Library.link;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.link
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
                                              'medlxm6c' /* Links */,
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
                                                  color: _model.library ==
                                                          Library.link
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
                                    _model.library = Library.article;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.article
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
                                              '854w1hj8' /* Articles */,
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
                                                  color: _model.library ==
                                                          Library.article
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
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              if (_model.library == Library.link) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility == 1) &&
                                            (e.churchId ==
                                                FFAppState()
                                                    .authUser
                                                    .currentChurchId) &&
                                            (e.category == 2))
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            8, 0, 8, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final linksLibrary = FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.category == 2))
                                                .toList()
                                                .sortedList(
                                                    keyOf: (e) => functions
                                                        .txtToTimestampp(
                                                            e.createdAt)!,
                                                    desc: true)
                                                .toList();

                                            return GridView.builder(
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                                childAspectRatio: 1,
                                              ),
                                              scrollDirection: Axis.vertical,
                                              itemCount: linksLibrary.length,
                                              itemBuilder:
                                                  (context, linksLibraryIndex) {
                                                final linksLibraryItem =
                                                    linksLibrary[
                                                        linksLibraryIndex];
                                                return Visibility(
                                                  visible:
                                                      functions.searchItems(
                                                          linksLibraryItem
                                                              .title,
                                                          _model.textController
                                                              .text),
                                                  child: Stack(
                                                    children: [
                                                      custom_widgets
                                                          .LinkPreview(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        link: linksLibraryItem
                                                            .url,
                                                      ),
                                                      Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                                0, 0),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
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
                                                                      var confirmDialogResponse = await showDialog<
                                                                              bool>(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (alertDialogContext) {
                                                                              return AlertDialog(
                                                                                title: Text('Delete Link'),
                                                                                content: Text('Do you want to delete this link?'),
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
                                                                        await LibraryTable()
                                                                            .delete(
                                                                          matchingRows: (rows) =>
                                                                              rows.eqOrNull(
                                                                            'id',
                                                                            linksLibraryItem.id,
                                                                          ),
                                                                        );
                                                                        await Future
                                                                            .wait([
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryItems5B =
                                                                                await LibraryCall.call();

                                                                            FFAppState().library =
                                                                                ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryUserAccess5B =
                                                                                await LibraryUserAccessCall.call();

                                                                            FFAppState().libraryUserAccess =
                                                                                ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                        ]);
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          SnackBar(
                                                                            content:
                                                                                Text(
                                                                              'Link deleted',
                                                                              style: TextStyle(
                                                                                color: FlutterFlowTheme.of(context).success,
                                                                              ),
                                                                            ),
                                                                            duration:
                                                                                Duration(milliseconds: 2000),
                                                                            backgroundColor:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                          ),
                                                                        );
                                                                      }

                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.delete_forever_sharp,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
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
                                                                        EditLibraryItemWidget
                                                                            .routeName,
                                                                        queryParameters:
                                                                            {
                                                                          'targetedAudience':
                                                                              serializeParam(
                                                                            linksLibraryItem.visibility,
                                                                            ParamType.int,
                                                                          ),
                                                                          'category':
                                                                              serializeParam(
                                                                            linksLibraryItem.category,
                                                                            ParamType.int,
                                                                          ),
                                                                          'title':
                                                                              serializeParam(
                                                                            linksLibraryItem.category.toString(),
                                                                            ParamType.String,
                                                                          ),
                                                                          'descriptions':
                                                                              serializeParam(
                                                                            linksLibraryItem.descriptions,
                                                                            ParamType.String,
                                                                          ),
                                                                          'bookImageUrl':
                                                                              serializeParam(
                                                                            linksLibraryItem.bookImage,
                                                                            ParamType.DataStruct,
                                                                          ),
                                                                          'itemUrl':
                                                                              serializeParam(
                                                                            linksLibraryItem.url,
                                                                            ParamType.String,
                                                                          ),
                                                                          'isPaid':
                                                                              serializeParam(
                                                                            linksLibraryItem.isPaid,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'downloadable':
                                                                              serializeParam(
                                                                            linksLibraryItem.isDownloadable,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'readOnlinePrice':
                                                                              serializeParam(
                                                                            linksLibraryItem.readOnlinePrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'downloadingPricing':
                                                                              serializeParam(
                                                                            linksLibraryItem.downloadingPrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'paymentDetails':
                                                                              serializeParam(
                                                                            linksLibraryItem.paymentDetails,
                                                                            ParamType.String,
                                                                          ),
                                                                          'itemId':
                                                                              serializeParam(
                                                                            linksLibraryItem.id,
                                                                            ParamType.int,
                                                                          ),
                                                                        }.withoutNulls,
                                                                      );
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.edit,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Container(
                                                              decoration:
                                                                  BoxDecoration(),
                                                              child: ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            0),
                                                                child:
                                                                    BackdropFilter(
                                                                  filter:
                                                                      ImageFilter
                                                                          .blur(
                                                                    sigmaX: 2,
                                                                    sigmaY: 2,
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .all(8),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            valueOrDefault<String>(
                                                                              linksLibraryItem.title,
                                                                              'Title',
                                                                            ),
                                                                            maxLines:
                                                                                2,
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
                                                                      ],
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
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    } else if (!(FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (e.churchId ==
                                                    FFAppState()
                                                        .authUser
                                                        .currentChurchId) &&
                                                (e.category == 2))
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
                                                  Icons.notifications_outlined,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '7jnegr71' /* No link shared yet */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '0odbipla' /* Once a link is shared will be ... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model: _model.libraryShimmeringModel1,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: LibraryShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else if (_model.library == Library.audio) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility == 1) &&
                                            (e.category == 3) &&
                                            (e.churchId ==
                                                FFAppState()
                                                    .authUser
                                                    .currentChurchId))
                                        .toList()
                                        .isNotEmpty) {
                                      return Builder(
                                        builder: (context) {
                                          final audioLibrary = FFAppState()
                                              .library
                                              .where((e) =>
                                                  (e.visibility == 1) &&
                                                  (e.category == 3) &&
                                                  (e.churchId ==
                                                      FFAppState()
                                                          .authUser
                                                          .currentChurchId))
                                              .toList()
                                              .sortedList(
                                                  keyOf: (e) =>
                                                      functions.txtToTimestampp(
                                                          e.createdAt)!,
                                                  desc: true)
                                              .toList();

                                          return ListView.separated(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            scrollDirection: Axis.vertical,
                                            itemCount: audioLibrary.length,
                                            separatorBuilder: (_, __) =>
                                                SizedBox(height: 8),
                                            itemBuilder:
                                                (context, audioLibraryIndex) {
                                              final audioLibraryItem =
                                                  audioLibrary[
                                                      audioLibraryIndex];
                                              return Visibility(
                                                visible: functions.searchItems(
                                                    audioLibraryItem.title,
                                                    _model.textController.text),
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(16, 0, 16, 0),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .secondaryBackground,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        Padding(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              8),
                                                                      child:
                                                                          Container(
                                                                        width: double
                                                                            .infinity,
                                                                        height:
                                                                            50,
                                                                        child: custom_widgets
                                                                            .AudioPlayerCustom(
                                                                          width:
                                                                              double.infinity,
                                                                          height:
                                                                              50,
                                                                          audioUrl:
                                                                              'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/sermon/audios/1750432252237_Recording%202025-06-20%2018:10.aac',
                                                                          title:
                                                                              'This is the title',
                                                                          showSpeedControl:
                                                                              true,
                                                                          backGroundColor:
                                                                              FlutterFlowTheme.of(context).secondaryBackground,
                                                                          buttonsColor:
                                                                              FlutterFlowTheme.of(context).secondary,
                                                                          showDownloadButton:
                                                                              true,
                                                                          seekBarActiveColor:
                                                                              FlutterFlowTheme.of(context).secondary,
                                                                          seekBarInactiveColor:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          titleColor:
                                                                              FlutterFlowTheme.of(context).offblack,
                                                                          onClickDownload:
                                                                              (fileUrl) async {},
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            12,
                                                                            6,
                                                                            12,
                                                                            6),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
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
                                                                        var confirmDialogResponse = await showDialog<bool>(
                                                                              context: context,
                                                                              builder: (alertDialogContext) {
                                                                                return AlertDialog(
                                                                                  title: Text('Delete Audio'),
                                                                                  content: Text('Do you want to delete this audio?'),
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
                                                                          await deleteSupabaseFileFromPublicUrl(
                                                                              audioLibraryItem.url);
                                                                          await LibraryTable()
                                                                              .delete(
                                                                            matchingRows: (rows) =>
                                                                                rows.eqOrNull(
                                                                              'id',
                                                                              audioLibraryItem.id,
                                                                            ),
                                                                          );
                                                                          await Future
                                                                              .wait([
                                                                            Future(() async {
                                                                              _model.getLibraryItems3B = await LibraryCall.call();

                                                                              FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                            Future(() async {
                                                                              _model.getLibraryUserAccess3B = await LibraryUserAccessCall.call();

                                                                              FFAppState().libraryUserAccess = ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                          ]);
                                                                          ScaffoldMessenger.of(context)
                                                                              .showSnackBar(
                                                                            SnackBar(
                                                                              content: Text(
                                                                                'Audio deleted',
                                                                                style: TextStyle(
                                                                                  color: FlutterFlowTheme.of(context).success,
                                                                                ),
                                                                              ),
                                                                              duration: Duration(milliseconds: 2000),
                                                                              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                            ),
                                                                          );
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.delete_forever,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).offblack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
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
                                                                          EditLibraryItemWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'targetedAudience':
                                                                                serializeParam(
                                                                              audioLibraryItem.visibility,
                                                                              ParamType.int,
                                                                            ),
                                                                            'category':
                                                                                serializeParam(
                                                                              audioLibraryItem.category,
                                                                              ParamType.int,
                                                                            ),
                                                                            'title':
                                                                                serializeParam(
                                                                              audioLibraryItem.title,
                                                                              ParamType.String,
                                                                            ),
                                                                            'descriptions':
                                                                                serializeParam(
                                                                              audioLibraryItem.descriptions,
                                                                              ParamType.String,
                                                                            ),
                                                                            'bookImageUrl':
                                                                                serializeParam(
                                                                              audioLibraryItem.bookImage,
                                                                              ParamType.DataStruct,
                                                                            ),
                                                                            'itemUrl':
                                                                                serializeParam(
                                                                              audioLibraryItem.url,
                                                                              ParamType.String,
                                                                            ),
                                                                            'isPaid':
                                                                                serializeParam(
                                                                              audioLibraryItem.isPaid,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'downloadable':
                                                                                serializeParam(
                                                                              audioLibraryItem.isDownloadable,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'readOnlinePrice':
                                                                                serializeParam(
                                                                              audioLibraryItem.readOnlinePrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'downloadingPricing':
                                                                                serializeParam(
                                                                              audioLibraryItem.downloadingPrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'paymentDetails':
                                                                                serializeParam(
                                                                              audioLibraryItem.paymentDetails,
                                                                              ParamType.String,
                                                                            ),
                                                                            'itemId':
                                                                                serializeParam(
                                                                              audioLibraryItem.id,
                                                                              ParamType.int,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.edit,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).paleOffBlack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              24)),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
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
                                            .library
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (e.category == 3) &&
                                                (e.churchId ==
                                                    FFAppState()
                                                        .authUser
                                                        .currentChurchId))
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
                                                  Icons.notifications_outlined,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'e0np39zt' /* No audio shared yet */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'waastf08' /* Once audio is shared will be s... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model:
                                              _model.rectangleShimmerringModel1,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: RectangleShimmerringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else if (_model.library == Library.book) {
                                return Builder(
                                  builder: (context) {
                                    if ((_model.isLoaded == true) &&
                                        (FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.category == 4))
                                                .toList()
                                                .length !=
                                            0)) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final localChurchBooks = FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.category == 4))
                                                .toList()
                                                .sortedList(
                                                    keyOf: (e) => functions
                                                        .txtToTimestampp(
                                                            e.createdAt)!,
                                                    desc: true)
                                                .toList();

                                            return GridView.builder(
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                                childAspectRatio: 1,
                                              ),
                                              scrollDirection: Axis.vertical,
                                              itemCount:
                                                  localChurchBooks.length,
                                              itemBuilder: (context,
                                                  localChurchBooksIndex) {
                                                final localChurchBooksItem =
                                                    localChurchBooks[
                                                        localChurchBooksIndex];
                                                return Visibility(
                                                  visible:
                                                      functions.searchItems(
                                                          localChurchBooksItem
                                                              .title,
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
                                                        LibraryBookOpenedWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'title':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .title,
                                                            ParamType.String,
                                                          ),
                                                          'descriptions':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .descriptions,
                                                            ParamType.String,
                                                          ),
                                                          'downloadable':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .isDownloadable,
                                                            ParamType.bool,
                                                          ),
                                                          'readOnlinePrice':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .readOnlinePrice,
                                                            ParamType.double,
                                                          ),
                                                          'downloadPrice':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .downloadingPrice,
                                                            ParamType.double,
                                                          ),
                                                          'author':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .createdBy,
                                                            ParamType.String,
                                                          ),
                                                          'url': serializeParam(
                                                            localChurchBooksItem
                                                                .url,
                                                            ParamType.String,
                                                          ),
                                                          'itemId':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .id,
                                                            ParamType.int,
                                                          ),
                                                          'isPaid':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .isPaid,
                                                            ParamType.bool,
                                                          ),
                                                          'bookImage':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .bookImage,
                                                            ParamType
                                                                .DataStruct,
                                                          ),
                                                          'paymentDetails':
                                                              serializeParam(
                                                            localChurchBooksItem
                                                                .paymentDetails,
                                                            ParamType.String,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    },
                                                    child: Container(
                                                      width: 100,
                                                      height: 100,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Expanded(
                                                            child: Stack(
                                                              children: [
                                                                ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                  child:
                                                                      OctoImage(
                                                                    placeholderBuilder:
                                                                        (_) {
                                                                      final blurHash = localChurchBooksItem
                                                                          .bookImage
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
                                                                          fit: BoxFit
                                                                              .cover,
                                                                        ),
                                                                      );
                                                                    },
                                                                    image:
                                                                        NetworkImage(
                                                                      localChurchBooksItem
                                                                          .bookImage
                                                                          .imageUrl,
                                                                    ),
                                                                    width: double
                                                                        .infinity,
                                                                    height: 200,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                ),
                                                                Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: Color(
                                                                        0x751A1A1A),
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(6),
                                                                  ),
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      Padding(
                                                                        padding: EdgeInsetsDirectional.fromSTEB(
                                                                            8,
                                                                            8,
                                                                            8,
                                                                            0),
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                              ),
                                                                              child: ClipRRect(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                                child: BackdropFilter(
                                                                                  filter: ImageFilter.blur(
                                                                                    sigmaX: 6,
                                                                                    sigmaY: 6,
                                                                                  ),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Expanded(
                                                                                        child: Padding(
                                                                                          padding: EdgeInsets.all(4),
                                                                                          child: Text(
                                                                                            localChurchBooksItem.isPaid == true
                                                                                                ? formatNumber(
                                                                                                    localChurchBooksItem.readOnlinePrice,
                                                                                                    formatType: FormatType.decimal,
                                                                                                    decimalType: DecimalType.automatic,
                                                                                                    currency: 'TZS ',
                                                                                                  )
                                                                                                : 'FREE',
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
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                              ),
                                                                              child: ClipRRect(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                                child: BackdropFilter(
                                                                                  filter: ImageFilter.blur(
                                                                                    sigmaX: 6,
                                                                                    sigmaY: 6,
                                                                                  ),
                                                                                  child: Padding(
                                                                                    padding: EdgeInsets.all(4),
                                                                                    child: Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Icon(
                                                                                          Icons.download_outlined,
                                                                                          color: FlutterFlowTheme.of(context).whiteAll,
                                                                                          size: 16,
                                                                                        ),
                                                                                        Expanded(
                                                                                          child: Text(
                                                                                            valueOrDefault<String>(
                                                                                              FFAppState().libraryUserAccess.where((e) => e.itemId == localChurchBooksItem.id).toList().length.toString(),
                                                                                              '0',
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
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Container(
                                                                        decoration:
                                                                            BoxDecoration(),
                                                                        child:
                                                                            ClipRRect(
                                                                          borderRadius:
                                                                              BorderRadius.circular(0),
                                                                          child:
                                                                              BackdropFilter(
                                                                            filter:
                                                                                ImageFilter.blur(
                                                                              sigmaX: 4,
                                                                              sigmaY: 4,
                                                                            ),
                                                                            child:
                                                                                Column(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(6, 0, 6, 6),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Expanded(
                                                                                        child: Text(
                                                                                          localChurchBooksItem.title,
                                                                                          maxLines: 3,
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
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(6, 0, 6, 6),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                                                                                    title: Text('Delete Book'),
                                                                                                    content: Text('Do you want to delete this book?'),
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
                                                                                            await deleteSupabaseFileFromPublicUrl(localChurchBooksItem.bookImage.imageUrl);
                                                                                            await deleteSupabaseFileFromPublicUrl(localChurchBooksItem.url);
                                                                                            await LibraryTable().delete(
                                                                                              matchingRows: (rows) => rows.eqOrNull(
                                                                                                'id',
                                                                                                localChurchBooksItem.id,
                                                                                              ),
                                                                                            );
                                                                                            await Future.wait([
                                                                                              Future(() async {
                                                                                                _model.getLibraryItems1B = await LibraryCall.call();

                                                                                                FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                                                safeSetState(() {});
                                                                                              }),
                                                                                              Future(() async {
                                                                                                _model.getLibraryUserAccess1B = await LibraryUserAccessCall.call();

                                                                                                FFAppState().libraryUserAccess = ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                                                safeSetState(() {});
                                                                                              }),
                                                                                            ]);
                                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                              SnackBar(
                                                                                                content: Text(
                                                                                                  'Book deleted',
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
                                                                                        child: Container(
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Padding(
                                                                                            padding: EdgeInsets.all(4),
                                                                                            child: Icon(
                                                                                              Icons.delete_forever,
                                                                                              color: FlutterFlowTheme.of(context).whiteAll,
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
                                                                                            EditLibraryItemWidget.routeName,
                                                                                            queryParameters: {
                                                                                              'targetedAudience': serializeParam(
                                                                                                localChurchBooksItem.visibility,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                              'category': serializeParam(
                                                                                                localChurchBooksItem.category,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                              'title': serializeParam(
                                                                                                localChurchBooksItem.title,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'descriptions': serializeParam(
                                                                                                localChurchBooksItem.descriptions,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'bookImageUrl': serializeParam(
                                                                                                localChurchBooksItem.bookImage,
                                                                                                ParamType.DataStruct,
                                                                                              ),
                                                                                              'itemUrl': serializeParam(
                                                                                                localChurchBooksItem.url,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'isPaid': serializeParam(
                                                                                                localChurchBooksItem.isPaid,
                                                                                                ParamType.bool,
                                                                                              ),
                                                                                              'downloadable': serializeParam(
                                                                                                localChurchBooksItem.isDownloadable,
                                                                                                ParamType.bool,
                                                                                              ),
                                                                                              'readOnlinePrice': serializeParam(
                                                                                                localChurchBooksItem.readOnlinePrice,
                                                                                                ParamType.double,
                                                                                              ),
                                                                                              'downloadingPricing': serializeParam(
                                                                                                localChurchBooksItem.downloadingPrice,
                                                                                                ParamType.double,
                                                                                              ),
                                                                                              'paymentDetails': serializeParam(
                                                                                                localChurchBooksItem.paymentDetails,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'itemId': serializeParam(
                                                                                                localChurchBooksItem.id,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                            }.withoutNulls,
                                                                                          );
                                                                                        },
                                                                                        child: Container(
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Padding(
                                                                                            padding: EdgeInsets.all(4),
                                                                                            child: Icon(
                                                                                              Icons.edit,
                                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                                              size: 18,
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
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    } else if ((_model.isLoaded == true) &&
                                        (FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.category == 4))
                                                .toList()
                                                .length ==
                                            0)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel3,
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
                                                  'c9xmvzuc' /* No shared book */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '5zxm3hrg' /* Once a book is shared will be ... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model: _model.libraryShimmeringModel2,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: LibraryShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else if (_model.library == Library.article) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (e.churchId ==
                                                    FFAppState()
                                                        .authUser
                                                        .currentChurchId) &&
                                                (e.category == 5))
                                            .toList()
                                            .length !=
                                        0) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Builder(
                                              builder: (context) {
                                                final pdfLibrary = FFAppState()
                                                    .library
                                                    .where((e) =>
                                                        (e.visibility == 1) &&
                                                        (e.churchId ==
                                                            FFAppState()
                                                                .authUser
                                                                .currentChurchId) &&
                                                        (e.category == 5))
                                                    .toList()
                                                    .sortedList(
                                                        keyOf: (e) => functions
                                                            .txtToTimestampp(
                                                                e.createdAt)!,
                                                        desc: true)
                                                    .toList();

                                                return ListView.separated(
                                                  padding: EdgeInsets.zero,
                                                  shrinkWrap: true,
                                                  scrollDirection:
                                                      Axis.vertical,
                                                  itemCount: pdfLibrary.length,
                                                  separatorBuilder: (_, __) =>
                                                      SizedBox(height: 8),
                                                  itemBuilder: (context,
                                                      pdfLibraryIndex) {
                                                    final pdfLibraryItem =
                                                        pdfLibrary[
                                                            pdfLibraryIndex];
                                                    return Visibility(
                                                      visible:
                                                          functions.searchItems(
                                                              pdfLibraryItem
                                                                  .title,
                                                              _model
                                                                  .textController
                                                                  .text),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(16, 0,
                                                                    16, 0),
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
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(6),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Expanded(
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
                                                                            ViewPdfUrlWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'pdfLink': serializeParam(
                                                                                pdfLibraryItem.url,
                                                                                ParamType.String,
                                                                              ),
                                                                              'pdfTitle': serializeParam(
                                                                                pdfLibraryItem.title,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );
                                                                        },
                                                                        child:
                                                                            Container(
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).secondaryBackground,
                                                                            borderRadius:
                                                                                BorderRadius.circular(4),
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                8,
                                                                                8,
                                                                                8,
                                                                                8),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              children: [
                                                                                Icon(
                                                                                  Icons.picture_as_pdf_outlined,
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  size: 24,
                                                                                ),
                                                                                Expanded(
                                                                                  child: Padding(
                                                                                    padding: EdgeInsetsDirectional.fromSTEB(4, 0, 4, 0),
                                                                                    child: Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Expanded(
                                                                                          child: Text(
                                                                                            pdfLibraryItem.title,
                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FontWeight.w500,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FontWeight.w500,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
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
                                                                      ),
                                                                    ),
                                                                    FlutterFlowIconButton(
                                                                      borderRadius:
                                                                          20,
                                                                      buttonSize:
                                                                          35,
                                                                      fillColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offSurface,
                                                                      icon:
                                                                          Icon(
                                                                        Icons
                                                                            .download_outlined,
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .secondary,
                                                                        size:
                                                                            18,
                                                                      ),
                                                                      onPressed:
                                                                          () {
                                                                        print(
                                                                            'IconButton pressed ...');
                                                                      },
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              8)),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            8,
                                                                            0,
                                                                            8,
                                                                            6),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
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
                                                                        var confirmDialogResponse = await showDialog<bool>(
                                                                              context: context,
                                                                              builder: (alertDialogContext) {
                                                                                return AlertDialog(
                                                                                  title: Text('Delete Article'),
                                                                                  content: Text('Do you want to delete this article?'),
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
                                                                          await deleteSupabaseFileFromPublicUrl(
                                                                              pdfLibraryItem.url);
                                                                          await LibraryTable()
                                                                              .delete(
                                                                            matchingRows: (rows) =>
                                                                                rows.eqOrNull(
                                                                              'id',
                                                                              pdfLibraryItem.id,
                                                                            ),
                                                                          );
                                                                          await Future
                                                                              .wait([
                                                                            Future(() async {
                                                                              _model.getLibraryItems2B = await LibraryCall.call();

                                                                              FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                            Future(() async {
                                                                              _model.getLibraryUserAccess2B = await LibraryUserAccessCall.call();

                                                                              FFAppState().libraryUserAccess = ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                          ]);
                                                                          ScaffoldMessenger.of(context)
                                                                              .showSnackBar(
                                                                            SnackBar(
                                                                              content: Text(
                                                                                'Article deleted',
                                                                                style: TextStyle(
                                                                                  color: FlutterFlowTheme.of(context).success,
                                                                                ),
                                                                              ),
                                                                              duration: Duration(milliseconds: 2000),
                                                                              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                            ),
                                                                          );
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.delete_forever,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).offblack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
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
                                                                          EditLibraryItemWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'targetedAudience':
                                                                                serializeParam(
                                                                              pdfLibraryItem.visibility,
                                                                              ParamType.int,
                                                                            ),
                                                                            'category':
                                                                                serializeParam(
                                                                              pdfLibraryItem.category,
                                                                              ParamType.int,
                                                                            ),
                                                                            'title':
                                                                                serializeParam(
                                                                              pdfLibraryItem.title,
                                                                              ParamType.String,
                                                                            ),
                                                                            'descriptions':
                                                                                serializeParam(
                                                                              pdfLibraryItem.descriptions,
                                                                              ParamType.String,
                                                                            ),
                                                                            'bookImageUrl':
                                                                                serializeParam(
                                                                              pdfLibraryItem.bookImage,
                                                                              ParamType.DataStruct,
                                                                            ),
                                                                            'itemUrl':
                                                                                serializeParam(
                                                                              pdfLibraryItem.url,
                                                                              ParamType.String,
                                                                            ),
                                                                            'isPaid':
                                                                                serializeParam(
                                                                              pdfLibraryItem.isPaid,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'downloadable':
                                                                                serializeParam(
                                                                              pdfLibraryItem.isDownloadable,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'readOnlinePrice':
                                                                                serializeParam(
                                                                              pdfLibraryItem.readOnlinePrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'downloadingPricing':
                                                                                serializeParam(
                                                                              pdfLibraryItem.downloadingPrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'paymentDetails':
                                                                                serializeParam(
                                                                              pdfLibraryItem.paymentDetails,
                                                                              ParamType.String,
                                                                            ),
                                                                            'itemId':
                                                                                serializeParam(
                                                                              pdfLibraryItem.id,
                                                                              ParamType.int,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.edit,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).offblack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              20)),
                                                                ),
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
                                        ],
                                      );
                                    } else if ((FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId) &&
                                                    (e.category == 5))
                                                .toList()
                                                .length ==
                                            0) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel4,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_none,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '0sc0i76a' /* No Article or Pdf shared */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '564b84pq' /* Once pdf or article shared wil... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model:
                                              _model.rectangleShimmerringModel2,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: RectangleShimmerringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility == 1) &&
                                            (e.category == 1) &&
                                            (e.churchId ==
                                                FFAppState()
                                                    .authUser
                                                    .currentChurchId))
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            8, 0, 8, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final youtubeLibrary = FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.category == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId))
                                                .toList()
                                                .sortedList(
                                                    keyOf: (e) => functions
                                                        .txtToTimestampp(
                                                            e.createdAt)!,
                                                    desc: true)
                                                .toList();

                                            return GridView.builder(
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                                childAspectRatio: 1,
                                              ),
                                              scrollDirection: Axis.vertical,
                                              itemCount: youtubeLibrary.length,
                                              itemBuilder: (context,
                                                  youtubeLibraryIndex) {
                                                final youtubeLibraryItem =
                                                    youtubeLibrary[
                                                        youtubeLibraryIndex];
                                                return Visibility(
                                                  visible:
                                                      functions.searchItems(
                                                          youtubeLibraryItem
                                                              .title,
                                                          _model.textController
                                                              .text),
                                                  child: Stack(
                                                    children: [
                                                      custom_widgets
                                                          .YouTubePlayer(
                                                        mute: true,
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        youtubeUrl:
                                                            'https://www.youtube.com/watch?v=qCEIO5megeU&pp=ygUTZnJlZSBjaHVyY2ggbWFzYW5qYQ%3D%3D',
                                                        barColor:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .secondary,
                                                        autoPlay: false,
                                                      ),
                                                      Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                                0, 0),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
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
                                                                      var confirmDialogResponse = await showDialog<
                                                                              bool>(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (alertDialogContext) {
                                                                              return AlertDialog(
                                                                                title: Text('Delete youtube link'),
                                                                                content: Text('Do you want to delete this youtube link?'),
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
                                                                        await LibraryTable()
                                                                            .delete(
                                                                          matchingRows: (rows) =>
                                                                              rows.eqOrNull(
                                                                            'id',
                                                                            youtubeLibraryItem.id,
                                                                          ),
                                                                        );
                                                                        await Future
                                                                            .wait([
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryItems4B =
                                                                                await LibraryCall.call();

                                                                            FFAppState().library =
                                                                                ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryUserAccess4B =
                                                                                await LibraryUserAccessCall.call();

                                                                            FFAppState().libraryUserAccess =
                                                                                ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                        ]);
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          SnackBar(
                                                                            content:
                                                                                Text(
                                                                              'Youtube link deleted',
                                                                              style: TextStyle(
                                                                                color: FlutterFlowTheme.of(context).success,
                                                                              ),
                                                                            ),
                                                                            duration:
                                                                                Duration(milliseconds: 2000),
                                                                            backgroundColor:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                          ),
                                                                        );
                                                                      }

                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.delete_forever_sharp,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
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
                                                                        EditLibraryItemWidget
                                                                            .routeName,
                                                                        queryParameters:
                                                                            {
                                                                          'targetedAudience':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.visibility,
                                                                            ParamType.int,
                                                                          ),
                                                                          'category':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.category,
                                                                            ParamType.int,
                                                                          ),
                                                                          'title':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.title,
                                                                            ParamType.String,
                                                                          ),
                                                                          'descriptions':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.descriptions,
                                                                            ParamType.String,
                                                                          ),
                                                                          'bookImageUrl':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.bookImage,
                                                                            ParamType.DataStruct,
                                                                          ),
                                                                          'itemUrl':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.url,
                                                                            ParamType.String,
                                                                          ),
                                                                          'isPaid':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.isPaid,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'downloadable':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.isDownloadable,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'readOnlinePrice':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.readOnlinePrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'downloadingPricing':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.downloadingPrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'paymentDetails':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.paymentDetails,
                                                                            ParamType.String,
                                                                          ),
                                                                          'itemId':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.id,
                                                                            ParamType.int,
                                                                          ),
                                                                        }.withoutNulls,
                                                                      );
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.edit,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Container(
                                                              decoration:
                                                                  BoxDecoration(),
                                                              child: ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            0),
                                                                child:
                                                                    BackdropFilter(
                                                                  filter:
                                                                      ImageFilter
                                                                          .blur(
                                                                    sigmaX: 2,
                                                                    sigmaY: 2,
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .all(8),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            valueOrDefault<String>(
                                                                              youtubeLibraryItem.title,
                                                                              'Title',
                                                                            ),
                                                                            maxLines:
                                                                                2,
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
                                                                      ],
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
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    } else if (!(FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility == 1) &&
                                                (e.category == 1) &&
                                                (e.churchId ==
                                                    FFAppState()
                                                        .authUser
                                                        .currentChurchId))
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel5,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_none,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'j5txjna9' /* No shared youtube  video  */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'bjt5n454' /* Once youtube video shared will... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model: _model.libraryShimmeringModel3,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: LibraryShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Padding(
                          padding:
                              EdgeInsetsDirectional.fromSTEB(16, 24, 16, 24),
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
                                    _model.library = Library.book;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.book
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
                                              '3ekb5xuu' /* Books */,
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
                                                  color: _model.library ==
                                                          Library.book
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
                                    _model.library = Library.audio;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.audio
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
                                              'uk351vni' /* Audios */,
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
                                                  color: _model.library ==
                                                          Library.audio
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
                                    _model.library = Library.youtube;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Library.youtube == _model.library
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
                                              'nw91eej1' /* Youtube */,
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
                                                  color: _model.library ==
                                                          Library.youtube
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
                                    _model.library = Library.link;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.link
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
                                              '8to3qdi7' /* Links */,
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
                                                  color: _model.library ==
                                                          Library.link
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
                                    _model.library = Library.article;
                                    safeSetState(() {});
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _model.library == Library.article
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
                                              's44wx43a' /* Articles */,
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
                                                  color: _model.library ==
                                                          Library.article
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
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              if (_model.library == Library.link) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility != 1) &&
                                            (e.category == 2))
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            8, 0, 8, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final linksLibrary = FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility != 1) &&
                                                    (e.category == 2))
                                                .toList()
                                                .sortedList(
                                                    keyOf: (e) => functions
                                                        .txtToTimestampp(
                                                            e.createdAt)!,
                                                    desc: true)
                                                .toList();

                                            return GridView.builder(
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                                childAspectRatio: 1,
                                              ),
                                              scrollDirection: Axis.vertical,
                                              itemCount: linksLibrary.length,
                                              itemBuilder:
                                                  (context, linksLibraryIndex) {
                                                final linksLibraryItem =
                                                    linksLibrary[
                                                        linksLibraryIndex];
                                                return Visibility(
                                                  visible: functions.searchItems(
                                                          linksLibraryItem
                                                              .title,
                                                          _model.textController
                                                              .text) &&
                                                      ((linksLibraryItem
                                                                  .stateId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId) ||
                                                          (linksLibraryItem
                                                                  .visibility ==
                                                              3)),
                                                  child: Stack(
                                                    children: [
                                                      custom_widgets
                                                          .LinkPreview(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        link: linksLibraryItem
                                                            .url,
                                                      ),
                                                      Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                                0, 0),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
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
                                                                      var confirmDialogResponse = await showDialog<
                                                                              bool>(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (alertDialogContext) {
                                                                              return AlertDialog(
                                                                                title: Text('Delete Link'),
                                                                                content: Text('Do you want to delete this link?'),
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
                                                                        await LibraryTable()
                                                                            .delete(
                                                                          matchingRows: (rows) =>
                                                                              rows.eqOrNull(
                                                                            'id',
                                                                            linksLibraryItem.id,
                                                                          ),
                                                                        );
                                                                        await Future
                                                                            .wait([
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryItems1L =
                                                                                await LibraryCall.call();

                                                                            FFAppState().library =
                                                                                ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryUserAccess1L =
                                                                                await LibraryUserAccessCall.call();

                                                                            FFAppState().libraryUserAccess =
                                                                                ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                        ]);
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          SnackBar(
                                                                            content:
                                                                                Text(
                                                                              'Link deleted',
                                                                              style: TextStyle(
                                                                                color: FlutterFlowTheme.of(context).success,
                                                                              ),
                                                                            ),
                                                                            duration:
                                                                                Duration(milliseconds: 2000),
                                                                            backgroundColor:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                          ),
                                                                        );
                                                                      }

                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.delete_forever_sharp,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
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
                                                                        EditLibraryItemWidget
                                                                            .routeName,
                                                                        queryParameters:
                                                                            {
                                                                          'targetedAudience':
                                                                              serializeParam(
                                                                            linksLibraryItem.visibility,
                                                                            ParamType.int,
                                                                          ),
                                                                          'category':
                                                                              serializeParam(
                                                                            linksLibraryItem.category,
                                                                            ParamType.int,
                                                                          ),
                                                                          'title':
                                                                              serializeParam(
                                                                            linksLibraryItem.category.toString(),
                                                                            ParamType.String,
                                                                          ),
                                                                          'descriptions':
                                                                              serializeParam(
                                                                            linksLibraryItem.descriptions,
                                                                            ParamType.String,
                                                                          ),
                                                                          'bookImageUrl':
                                                                              serializeParam(
                                                                            linksLibraryItem.bookImage,
                                                                            ParamType.DataStruct,
                                                                          ),
                                                                          'itemUrl':
                                                                              serializeParam(
                                                                            linksLibraryItem.url,
                                                                            ParamType.String,
                                                                          ),
                                                                          'isPaid':
                                                                              serializeParam(
                                                                            linksLibraryItem.isPaid,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'downloadable':
                                                                              serializeParam(
                                                                            linksLibraryItem.isDownloadable,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'readOnlinePrice':
                                                                              serializeParam(
                                                                            linksLibraryItem.readOnlinePrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'downloadingPricing':
                                                                              serializeParam(
                                                                            linksLibraryItem.downloadingPrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'paymentDetails':
                                                                              serializeParam(
                                                                            linksLibraryItem.paymentDetails,
                                                                            ParamType.String,
                                                                          ),
                                                                          'itemId':
                                                                              serializeParam(
                                                                            linksLibraryItem.id,
                                                                            ParamType.int,
                                                                          ),
                                                                        }.withoutNulls,
                                                                      );
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.edit,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Container(
                                                              decoration:
                                                                  BoxDecoration(),
                                                              child: ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            0),
                                                                child:
                                                                    BackdropFilter(
                                                                  filter:
                                                                      ImageFilter
                                                                          .blur(
                                                                    sigmaX: 2,
                                                                    sigmaY: 2,
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .all(8),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            valueOrDefault<String>(
                                                                              linksLibraryItem.title,
                                                                              'Title',
                                                                            ),
                                                                            maxLines:
                                                                                2,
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
                                                                      ],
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
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    } else if (!(FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (e.category == 2))
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel6,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_outlined,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'j2oz5i1u' /* No link shared yet */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '2gf6llav' /* Once a link is shared will be ... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model: _model.libraryShimmeringModel4,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: LibraryShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else if (_model.library == Library.audio) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility != 1) &&
                                            (e.category == 3))
                                        .toList()
                                        .isNotEmpty) {
                                      return Builder(
                                        builder: (context) {
                                          final audioLibrary = FFAppState()
                                              .library
                                              .where((e) =>
                                                  (e.visibility != 1) &&
                                                  (e.category == 3))
                                              .toList()
                                              .sortedList(
                                                  keyOf: (e) =>
                                                      functions.txtToTimestampp(
                                                          e.createdAt)!,
                                                  desc: true)
                                              .toList();

                                          return ListView.separated(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            scrollDirection: Axis.vertical,
                                            itemCount: audioLibrary.length,
                                            separatorBuilder: (_, __) =>
                                                SizedBox(height: 8),
                                            itemBuilder:
                                                (context, audioLibraryIndex) {
                                              final audioLibraryItem =
                                                  audioLibrary[
                                                      audioLibraryIndex];
                                              return Visibility(
                                                visible: functions.searchItems(
                                                        audioLibraryItem.title,
                                                        _model.textController
                                                            .text) &&
                                                    ((audioLibraryItem
                                                                .stateId ==
                                                            FFAppState()
                                                                .authUser
                                                                .currentChurchId) ||
                                                        (audioLibraryItem
                                                                .visibility ==
                                                            3)),
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(16, 0, 16, 0),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .secondaryBackground,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        Padding(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              8),
                                                                      child:
                                                                          Container(
                                                                        width: double
                                                                            .infinity,
                                                                        height:
                                                                            50,
                                                                        child: custom_widgets
                                                                            .AudioPlayerCustom(
                                                                          width:
                                                                              double.infinity,
                                                                          height:
                                                                              50,
                                                                          audioUrl:
                                                                              'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/sermon/audios/1750432252237_Recording%202025-06-20%2018:10.aac',
                                                                          title:
                                                                              'This is the title',
                                                                          showSpeedControl:
                                                                              true,
                                                                          backGroundColor:
                                                                              FlutterFlowTheme.of(context).secondaryBackground,
                                                                          buttonsColor:
                                                                              FlutterFlowTheme.of(context).secondary,
                                                                          showDownloadButton:
                                                                              true,
                                                                          seekBarActiveColor:
                                                                              FlutterFlowTheme.of(context).secondary,
                                                                          seekBarInactiveColor:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          titleColor:
                                                                              FlutterFlowTheme.of(context).offblack,
                                                                          onClickDownload:
                                                                              (fileUrl) async {},
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            12,
                                                                            6,
                                                                            12,
                                                                            6),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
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
                                                                        var confirmDialogResponse = await showDialog<bool>(
                                                                              context: context,
                                                                              builder: (alertDialogContext) {
                                                                                return AlertDialog(
                                                                                  title: Text('Delete Audio'),
                                                                                  content: Text('Do you want to delete this audio?'),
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
                                                                          await deleteSupabaseFileFromPublicUrl(
                                                                              audioLibraryItem.url);
                                                                          await LibraryTable()
                                                                              .delete(
                                                                            matchingRows: (rows) =>
                                                                                rows.eqOrNull(
                                                                              'id',
                                                                              audioLibraryItem.id,
                                                                            ),
                                                                          );
                                                                          await Future
                                                                              .wait([
                                                                            Future(() async {
                                                                              _model.getLibraryItems2L = await LibraryCall.call();

                                                                              FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                            Future(() async {
                                                                              _model.getLibraryUserAccess2L = await LibraryUserAccessCall.call();

                                                                              FFAppState().libraryUserAccess = ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                          ]);
                                                                          ScaffoldMessenger.of(context)
                                                                              .showSnackBar(
                                                                            SnackBar(
                                                                              content: Text(
                                                                                'Audio deleted',
                                                                                style: TextStyle(
                                                                                  color: FlutterFlowTheme.of(context).success,
                                                                                ),
                                                                              ),
                                                                              duration: Duration(milliseconds: 2000),
                                                                              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                            ),
                                                                          );
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.delete_forever,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).offblack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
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
                                                                          EditLibraryItemWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'targetedAudience':
                                                                                serializeParam(
                                                                              audioLibraryItem.visibility,
                                                                              ParamType.int,
                                                                            ),
                                                                            'category':
                                                                                serializeParam(
                                                                              audioLibraryItem.category,
                                                                              ParamType.int,
                                                                            ),
                                                                            'title':
                                                                                serializeParam(
                                                                              audioLibraryItem.title,
                                                                              ParamType.String,
                                                                            ),
                                                                            'descriptions':
                                                                                serializeParam(
                                                                              audioLibraryItem.descriptions,
                                                                              ParamType.String,
                                                                            ),
                                                                            'bookImageUrl':
                                                                                serializeParam(
                                                                              audioLibraryItem.bookImage,
                                                                              ParamType.DataStruct,
                                                                            ),
                                                                            'itemUrl':
                                                                                serializeParam(
                                                                              audioLibraryItem.url,
                                                                              ParamType.String,
                                                                            ),
                                                                            'isPaid':
                                                                                serializeParam(
                                                                              audioLibraryItem.isPaid,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'downloadable':
                                                                                serializeParam(
                                                                              audioLibraryItem.isDownloadable,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'readOnlinePrice':
                                                                                serializeParam(
                                                                              audioLibraryItem.readOnlinePrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'downloadingPricing':
                                                                                serializeParam(
                                                                              audioLibraryItem.downloadingPrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'paymentDetails':
                                                                                serializeParam(
                                                                              audioLibraryItem.paymentDetails,
                                                                              ParamType.String,
                                                                            ),
                                                                            'itemId':
                                                                                serializeParam(
                                                                              audioLibraryItem.id,
                                                                              ParamType.int,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.edit,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).paleOffBlack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              24)),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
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
                                            .library
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (e.category == 3))
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel7,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_outlined,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'jxh9itdp' /* No audio shared yet */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'nzmn3dsi' /* Once audio is shared will be s... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model:
                                              _model.rectangleShimmerringModel3,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: RectangleShimmerringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else if (_model.library == Library.book) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility != 1) &&
                                            (e.category == 4))
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final broacastedBooks = FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility != 1) &&
                                                    (e.category == 4))
                                                .toList()
                                                .sortedList(
                                                    keyOf: (e) => functions
                                                        .txtToTimestampp(
                                                            e.createdAt)!,
                                                    desc: true)
                                                .toList();

                                            return GridView.builder(
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                                childAspectRatio: 1,
                                              ),
                                              scrollDirection: Axis.vertical,
                                              itemCount: broacastedBooks.length,
                                              itemBuilder: (context,
                                                  broacastedBooksIndex) {
                                                final broacastedBooksItem =
                                                    broacastedBooks[
                                                        broacastedBooksIndex];
                                                return Visibility(
                                                  visible: functions.searchItems(
                                                          broacastedBooksItem
                                                              .title,
                                                          _model.textController
                                                              .text) &&
                                                      ((broacastedBooksItem
                                                                  .stateId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId) ||
                                                          (broacastedBooksItem
                                                                  .visibility ==
                                                              3)),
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
                                                        LibraryBookOpenedWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'title':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .title,
                                                            ParamType.String,
                                                          ),
                                                          'descriptions':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .descriptions,
                                                            ParamType.String,
                                                          ),
                                                          'downloadable':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .isDownloadable,
                                                            ParamType.bool,
                                                          ),
                                                          'readOnlinePrice':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .readOnlinePrice,
                                                            ParamType.double,
                                                          ),
                                                          'downloadPrice':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .downloadingPrice,
                                                            ParamType.double,
                                                          ),
                                                          'author':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .createdBy,
                                                            ParamType.String,
                                                          ),
                                                          'url': serializeParam(
                                                            broacastedBooksItem
                                                                .url,
                                                            ParamType.String,
                                                          ),
                                                          'itemId':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .id,
                                                            ParamType.int,
                                                          ),
                                                          'isPaid':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .isPaid,
                                                            ParamType.bool,
                                                          ),
                                                          'bookImage':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .bookImage,
                                                            ParamType
                                                                .DataStruct,
                                                          ),
                                                          'paymentDetails':
                                                              serializeParam(
                                                            broacastedBooksItem
                                                                .paymentDetails,
                                                            ParamType.String,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    },
                                                    child: Container(
                                                      width: 100,
                                                      height: 100,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Expanded(
                                                            child: Stack(
                                                              children: [
                                                                ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                  child:
                                                                      OctoImage(
                                                                    placeholderBuilder:
                                                                        (_) {
                                                                      final blurHash = broacastedBooksItem
                                                                          .bookImage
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
                                                                          fit: BoxFit
                                                                              .cover,
                                                                        ),
                                                                      );
                                                                    },
                                                                    image:
                                                                        NetworkImage(
                                                                      broacastedBooksItem
                                                                          .bookImage
                                                                          .imageUrl,
                                                                    ),
                                                                    width: double
                                                                        .infinity,
                                                                    height: 200,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                ),
                                                                Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: Color(
                                                                        0x751A1A1A),
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(6),
                                                                  ),
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      Padding(
                                                                        padding: EdgeInsetsDirectional.fromSTEB(
                                                                            8,
                                                                            8,
                                                                            8,
                                                                            0),
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                              ),
                                                                              child: ClipRRect(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                                child: BackdropFilter(
                                                                                  filter: ImageFilter.blur(
                                                                                    sigmaX: 6,
                                                                                    sigmaY: 6,
                                                                                  ),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Expanded(
                                                                                        child: Padding(
                                                                                          padding: EdgeInsets.all(4),
                                                                                          child: Text(
                                                                                            broacastedBooksItem.isPaid == true
                                                                                                ? formatNumber(
                                                                                                    broacastedBooksItem.readOnlinePrice,
                                                                                                    formatType: FormatType.decimal,
                                                                                                    decimalType: DecimalType.automatic,
                                                                                                    currency: 'TZS ',
                                                                                                  )
                                                                                                : 'FREE',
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
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                              ),
                                                                              child: ClipRRect(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                                child: BackdropFilter(
                                                                                  filter: ImageFilter.blur(
                                                                                    sigmaX: 6,
                                                                                    sigmaY: 6,
                                                                                  ),
                                                                                  child: Padding(
                                                                                    padding: EdgeInsets.all(4),
                                                                                    child: Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Icon(
                                                                                          Icons.download_outlined,
                                                                                          color: FlutterFlowTheme.of(context).whiteAll,
                                                                                          size: 16,
                                                                                        ),
                                                                                        Expanded(
                                                                                          child: Text(
                                                                                            valueOrDefault<String>(
                                                                                              FFAppState().libraryUserAccess.where((e) => e.itemId == broacastedBooksItem.id).toList().length.toString(),
                                                                                              '0',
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
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Container(
                                                                        decoration:
                                                                            BoxDecoration(),
                                                                        child:
                                                                            ClipRRect(
                                                                          borderRadius:
                                                                              BorderRadius.circular(0),
                                                                          child:
                                                                              BackdropFilter(
                                                                            filter:
                                                                                ImageFilter.blur(
                                                                              sigmaX: 4,
                                                                              sigmaY: 4,
                                                                            ),
                                                                            child:
                                                                                Column(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              children: [
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(6, 0, 6, 6),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Expanded(
                                                                                        child: Text(
                                                                                          broacastedBooksItem.title,
                                                                                          maxLines: 3,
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
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(6, 0, 6, 6),
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                                                                                    title: Text('Delete Book'),
                                                                                                    content: Text('Do you want to delete this book?'),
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
                                                                                            await deleteSupabaseFileFromPublicUrl(broacastedBooksItem.bookImage.imageUrl);
                                                                                            await deleteSupabaseFileFromPublicUrl(broacastedBooksItem.url);
                                                                                            await LibraryTable().delete(
                                                                                              matchingRows: (rows) => rows.eqOrNull(
                                                                                                'id',
                                                                                                broacastedBooksItem.id,
                                                                                              ),
                                                                                            );
                                                                                            await Future.wait([
                                                                                              Future(() async {
                                                                                                _model.getLibraryItems3L = await LibraryCall.call();

                                                                                                FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                                                safeSetState(() {});
                                                                                              }),
                                                                                              Future(() async {
                                                                                                _model.getLibraryUserAccess3L = await LibraryUserAccessCall.call();

                                                                                                FFAppState().libraryUserAccess = ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                                                safeSetState(() {});
                                                                                              }),
                                                                                            ]);
                                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                              SnackBar(
                                                                                                content: Text(
                                                                                                  'Book deleted',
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
                                                                                        child: Container(
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Padding(
                                                                                            padding: EdgeInsets.all(4),
                                                                                            child: Icon(
                                                                                              Icons.delete_forever,
                                                                                              color: FlutterFlowTheme.of(context).whiteAll,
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
                                                                                            EditLibraryItemWidget.routeName,
                                                                                            queryParameters: {
                                                                                              'targetedAudience': serializeParam(
                                                                                                broacastedBooksItem.visibility,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                              'category': serializeParam(
                                                                                                broacastedBooksItem.category,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                              'title': serializeParam(
                                                                                                broacastedBooksItem.title,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'descriptions': serializeParam(
                                                                                                broacastedBooksItem.descriptions,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'bookImageUrl': serializeParam(
                                                                                                broacastedBooksItem.bookImage,
                                                                                                ParamType.DataStruct,
                                                                                              ),
                                                                                              'itemUrl': serializeParam(
                                                                                                broacastedBooksItem.url,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'isPaid': serializeParam(
                                                                                                broacastedBooksItem.isPaid,
                                                                                                ParamType.bool,
                                                                                              ),
                                                                                              'downloadable': serializeParam(
                                                                                                broacastedBooksItem.isDownloadable,
                                                                                                ParamType.bool,
                                                                                              ),
                                                                                              'readOnlinePrice': serializeParam(
                                                                                                broacastedBooksItem.readOnlinePrice,
                                                                                                ParamType.double,
                                                                                              ),
                                                                                              'downloadingPricing': serializeParam(
                                                                                                broacastedBooksItem.downloadingPrice,
                                                                                                ParamType.double,
                                                                                              ),
                                                                                              'paymentDetails': serializeParam(
                                                                                                broacastedBooksItem.paymentDetails,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'itemId': serializeParam(
                                                                                                broacastedBooksItem.id,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                            }.withoutNulls,
                                                                                          );
                                                                                        },
                                                                                        child: Container(
                                                                                          decoration: BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                          ),
                                                                                          child: Padding(
                                                                                            padding: EdgeInsets.all(4),
                                                                                            child: Icon(
                                                                                              Icons.edit,
                                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                                              size: 18,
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
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    } else if ((_model.isLoaded == true) &&
                                        !(FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (e.category == 4))
                                            .toList()
                                            .isNotEmpty)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel8,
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
                                                  '328781cy' /* No shared book */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'om6vigis' /* Once a book is shared will be ... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model: _model.libraryShimmeringModel5,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: LibraryShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else if (_model.library == Library.article) {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility != 1) &&
                                            (e.category == 5))
                                        .toList()
                                        .isNotEmpty) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Builder(
                                              builder: (context) {
                                                final articlesLibrary = FFAppState()
                                                    .library
                                                    .where((e) =>
                                                        (e.visibility != 1) &&
                                                        (e.category == 5))
                                                    .toList()
                                                    .sortedList(
                                                        keyOf: (e) => functions
                                                            .txtToTimestampp(
                                                                e.createdAt)!,
                                                        desc: true)
                                                    .toList();

                                                return ListView.separated(
                                                  padding: EdgeInsets.zero,
                                                  shrinkWrap: true,
                                                  scrollDirection:
                                                      Axis.vertical,
                                                  itemCount:
                                                      articlesLibrary.length,
                                                  separatorBuilder: (_, __) =>
                                                      SizedBox(height: 8),
                                                  itemBuilder: (context,
                                                      articlesLibraryIndex) {
                                                    final articlesLibraryItem =
                                                        articlesLibrary[
                                                            articlesLibraryIndex];
                                                    return Visibility(
                                                      visible: functions.searchItems(
                                                              articlesLibraryItem
                                                                  .title,
                                                              _model
                                                                  .textController
                                                                  .text) &&
                                                          ((articlesLibraryItem
                                                                      .stateId ==
                                                                  FFAppState()
                                                                      .authUser
                                                                      .currentChurchId) ||
                                                              (articlesLibraryItem
                                                                      .visibility ==
                                                                  3)),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(16, 0,
                                                                    16, 0),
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
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(6),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Expanded(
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
                                                                            ViewPdfUrlWidget.routeName,
                                                                            queryParameters:
                                                                                {
                                                                              'pdfLink': serializeParam(
                                                                                articlesLibraryItem.url,
                                                                                ParamType.String,
                                                                              ),
                                                                              'pdfTitle': serializeParam(
                                                                                articlesLibraryItem.url,
                                                                                ParamType.String,
                                                                              ),
                                                                            }.withoutNulls,
                                                                          );
                                                                        },
                                                                        child:
                                                                            Container(
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).secondaryBackground,
                                                                            borderRadius:
                                                                                BorderRadius.circular(4),
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                8,
                                                                                8,
                                                                                8,
                                                                                8),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              children: [
                                                                                Icon(
                                                                                  Icons.picture_as_pdf_outlined,
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  size: 24,
                                                                                ),
                                                                                Expanded(
                                                                                  child: Padding(
                                                                                    padding: EdgeInsetsDirectional.fromSTEB(4, 0, 4, 0),
                                                                                    child: Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Expanded(
                                                                                          child: Text(
                                                                                            articlesLibraryItem.title,
                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FontWeight.w500,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FontWeight.w500,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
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
                                                                      ),
                                                                    ),
                                                                    FlutterFlowIconButton(
                                                                      borderRadius:
                                                                          20,
                                                                      buttonSize:
                                                                          35,
                                                                      fillColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .offSurface,
                                                                      icon:
                                                                          Icon(
                                                                        Icons
                                                                            .download_outlined,
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .secondary,
                                                                        size:
                                                                            18,
                                                                      ),
                                                                      onPressed:
                                                                          () {
                                                                        print(
                                                                            'IconButton pressed ...');
                                                                      },
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              8)),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            8,
                                                                            0,
                                                                            8,
                                                                            6),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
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
                                                                        var confirmDialogResponse = await showDialog<bool>(
                                                                              context: context,
                                                                              builder: (alertDialogContext) {
                                                                                return AlertDialog(
                                                                                  title: Text('Delete Article'),
                                                                                  content: Text('Do you want to delete this article?'),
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
                                                                          await deleteSupabaseFileFromPublicUrl(
                                                                              articlesLibraryItem.url);
                                                                          await LibraryTable()
                                                                              .delete(
                                                                            matchingRows: (rows) =>
                                                                                rows.eqOrNull(
                                                                              'id',
                                                                              articlesLibraryItem.id,
                                                                            ),
                                                                          );
                                                                          await Future
                                                                              .wait([
                                                                            Future(() async {
                                                                              _model.getLibraryItems4L = await LibraryCall.call();

                                                                              FFAppState().library = ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                            Future(() async {
                                                                              _model.getLibraryUserAccess4L = await LibraryUserAccessCall.call();

                                                                              FFAppState().libraryUserAccess = ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                              safeSetState(() {});
                                                                            }),
                                                                          ]);
                                                                          ScaffoldMessenger.of(context)
                                                                              .showSnackBar(
                                                                            SnackBar(
                                                                              content: Text(
                                                                                'Article deleted',
                                                                                style: TextStyle(
                                                                                  color: FlutterFlowTheme.of(context).success,
                                                                                ),
                                                                              ),
                                                                              duration: Duration(milliseconds: 2000),
                                                                              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                            ),
                                                                          );
                                                                        }

                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.delete_forever,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).offblack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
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
                                                                          EditLibraryItemWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'targetedAudience':
                                                                                serializeParam(
                                                                              articlesLibraryItem.visibility,
                                                                              ParamType.int,
                                                                            ),
                                                                            'category':
                                                                                serializeParam(
                                                                              articlesLibraryItem.category,
                                                                              ParamType.int,
                                                                            ),
                                                                            'title':
                                                                                serializeParam(
                                                                              articlesLibraryItem.title,
                                                                              ParamType.String,
                                                                            ),
                                                                            'descriptions':
                                                                                serializeParam(
                                                                              articlesLibraryItem.descriptions,
                                                                              ParamType.String,
                                                                            ),
                                                                            'bookImageUrl':
                                                                                serializeParam(
                                                                              articlesLibraryItem.bookImage,
                                                                              ParamType.DataStruct,
                                                                            ),
                                                                            'itemUrl':
                                                                                serializeParam(
                                                                              articlesLibraryItem.url,
                                                                              ParamType.String,
                                                                            ),
                                                                            'isPaid':
                                                                                serializeParam(
                                                                              articlesLibraryItem.isPaid,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'downloadable':
                                                                                serializeParam(
                                                                              articlesLibraryItem.isDownloadable,
                                                                              ParamType.bool,
                                                                            ),
                                                                            'readOnlinePrice':
                                                                                serializeParam(
                                                                              articlesLibraryItem.readOnlinePrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'downloadingPricing':
                                                                                serializeParam(
                                                                              articlesLibraryItem.downloadingPrice,
                                                                              ParamType.double,
                                                                            ),
                                                                            'paymentDetails':
                                                                                serializeParam(
                                                                              articlesLibraryItem.paymentDetails,
                                                                              ParamType.String,
                                                                            ),
                                                                            'itemId':
                                                                                serializeParam(
                                                                              articlesLibraryItem.id,
                                                                              ParamType.int,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offSurface,
                                                                          shape:
                                                                              BoxShape.circle,
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(6),
                                                                          child:
                                                                              Icon(
                                                                            Icons.edit,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).offblack,
                                                                            size:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              20)),
                                                                ),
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
                                        ],
                                      );
                                    } else if (!(FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (e.category == 5))
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel9,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_none,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '9f0uhsnz' /* No Article or Pdf shared */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '77rwcrmb' /* Once pdf or article shared wil... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model:
                                              _model.rectangleShimmerringModel4,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: RectangleShimmerringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              } else {
                                return Builder(
                                  builder: (context) {
                                    if (FFAppState()
                                        .library
                                        .where((e) =>
                                            (e.visibility != 1) &&
                                            (e.category == 1))
                                        .toList()
                                        .isNotEmpty) {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            8, 0, 8, 0),
                                        child: Builder(
                                          builder: (context) {
                                            final youtubeLibrary = FFAppState()
                                                .library
                                                .where((e) =>
                                                    (e.visibility != 1) &&
                                                    (e.category == 1))
                                                .toList()
                                                .sortedList(
                                                    keyOf: (e) => functions
                                                        .txtToTimestampp(
                                                            e.createdAt)!,
                                                    desc: true)
                                                .toList();

                                            return GridView.builder(
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                                childAspectRatio: 1,
                                              ),
                                              scrollDirection: Axis.vertical,
                                              itemCount: youtubeLibrary.length,
                                              itemBuilder: (context,
                                                  youtubeLibraryIndex) {
                                                final youtubeLibraryItem =
                                                    youtubeLibrary[
                                                        youtubeLibraryIndex];
                                                return Visibility(
                                                  visible: functions.searchItems(
                                                          youtubeLibraryItem
                                                              .title,
                                                          _model.textController
                                                              .text) &&
                                                      ((youtubeLibraryItem
                                                                  .stateId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId) ||
                                                          (youtubeLibraryItem
                                                                  .visibility ==
                                                              3)),
                                                  child: Stack(
                                                    children: [
                                                      custom_widgets
                                                          .YouTubePlayer(
                                                        mute: true,
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        youtubeUrl:
                                                            'https://www.youtube.com/watch?v=qCEIO5megeU&pp=ygUTZnJlZSBjaHVyY2ggbWFzYW5qYQ%3D%3D',
                                                        barColor:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .secondary,
                                                        autoPlay: false,
                                                      ),
                                                      Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                                0, 0),
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          0),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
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
                                                                      var confirmDialogResponse = await showDialog<
                                                                              bool>(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (alertDialogContext) {
                                                                              return AlertDialog(
                                                                                title: Text('Delete youtube link'),
                                                                                content: Text('Do you want to delete this youtube link?'),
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
                                                                        await LibraryTable()
                                                                            .delete(
                                                                          matchingRows: (rows) =>
                                                                              rows.eqOrNull(
                                                                            'id',
                                                                            youtubeLibraryItem.id,
                                                                          ),
                                                                        );
                                                                        await Future
                                                                            .wait([
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryItems5L =
                                                                                await LibraryCall.call();

                                                                            FFAppState().library =
                                                                                ((_model.getLibraryItems?.jsonBody ?? '').toList().map<LibraryStruct?>(LibraryStruct.maybeFromMap).toList() as Iterable<LibraryStruct?>).withoutNulls.toList().cast<LibraryStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                          Future(
                                                                              () async {
                                                                            _model.getLibraryUserAccess5L =
                                                                                await LibraryUserAccessCall.call();

                                                                            FFAppState().libraryUserAccess =
                                                                                ((_model.getLibraryUserAccess?.jsonBody ?? '').toList().map<LibraryUserAccessStruct?>(LibraryUserAccessStruct.maybeFromMap).toList() as Iterable<LibraryUserAccessStruct?>).withoutNulls.toList().cast<LibraryUserAccessStruct>();
                                                                            safeSetState(() {});
                                                                          }),
                                                                        ]);
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          SnackBar(
                                                                            content:
                                                                                Text(
                                                                              'Youtube link deleted',
                                                                              style: TextStyle(
                                                                                color: FlutterFlowTheme.of(context).success,
                                                                              ),
                                                                            ),
                                                                            duration:
                                                                                Duration(milliseconds: 2000),
                                                                            backgroundColor:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                          ),
                                                                        );
                                                                      }

                                                                      safeSetState(
                                                                          () {});
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.delete_forever_sharp,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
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
                                                                        EditLibraryItemWidget
                                                                            .routeName,
                                                                        queryParameters:
                                                                            {
                                                                          'targetedAudience':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.visibility,
                                                                            ParamType.int,
                                                                          ),
                                                                          'category':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.category,
                                                                            ParamType.int,
                                                                          ),
                                                                          'title':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.title,
                                                                            ParamType.String,
                                                                          ),
                                                                          'descriptions':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.descriptions,
                                                                            ParamType.String,
                                                                          ),
                                                                          'bookImageUrl':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.bookImage,
                                                                            ParamType.DataStruct,
                                                                          ),
                                                                          'itemUrl':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.url,
                                                                            ParamType.String,
                                                                          ),
                                                                          'isPaid':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.isPaid,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'downloadable':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.isDownloadable,
                                                                            ParamType.bool,
                                                                          ),
                                                                          'readOnlinePrice':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.readOnlinePrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'downloadingPricing':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.downloadingPrice,
                                                                            ParamType.double,
                                                                          ),
                                                                          'paymentDetails':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.paymentDetails,
                                                                            ParamType.String,
                                                                          ),
                                                                          'itemId':
                                                                              serializeParam(
                                                                            youtubeLibraryItem.id,
                                                                            ParamType.int,
                                                                          ),
                                                                        }.withoutNulls,
                                                                      );
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(0),
                                                                        child:
                                                                            BackdropFilter(
                                                                          filter:
                                                                              ImageFilter.blur(
                                                                            sigmaX:
                                                                                2,
                                                                            sigmaY:
                                                                                2,
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(4),
                                                                            child:
                                                                                Icon(
                                                                              Icons.edit,
                                                                              color: FlutterFlowTheme.of(context).whiteAll,
                                                                              size: 18,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Container(
                                                              decoration:
                                                                  BoxDecoration(),
                                                              child: ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            0),
                                                                child:
                                                                    BackdropFilter(
                                                                  filter:
                                                                      ImageFilter
                                                                          .blur(
                                                                    sigmaX: 2,
                                                                    sigmaY: 2,
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .all(8),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            valueOrDefault<String>(
                                                                              youtubeLibraryItem.title,
                                                                              'Title',
                                                                            ),
                                                                            maxLines:
                                                                                2,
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
                                                                      ],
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
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    } else if (!(FFAppState()
                                            .library
                                            .where((e) =>
                                                (e.visibility != 1) &&
                                                (e.category == 1))
                                            .toList()
                                            .isNotEmpty) &&
                                        (_model.isLoaded == true)) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: wrapWithModel(
                                              model: _model
                                                  .emptyStateDynamicModel10,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: EmptyStateDynamicWidget(
                                                icon: Icon(
                                                  Icons.notifications_none,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .offblack,
                                                  size: 40,
                                                ),
                                                title:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '5iishbxg' /* No shared youtube  video  */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  'wo7zeot1' /* Once youtube video shared will... */,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16, 0, 16, 0),
                                        child: wrapWithModel(
                                          model: _model.libraryShimmeringModel6,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: LibraryShimmeringWidget(),
                                        ),
                                      );
                                    }
                                  },
                                );
                              }
                            },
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
