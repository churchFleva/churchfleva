import '/backend/schema/structs/index.dart';
import '/components/leaders_in_horizontal_corousel_widget.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import 'local_church_leaders_model.dart';
export 'local_church_leaders_model.dart';

class LocalChurchLeadersWidget extends StatefulWidget {
  const LocalChurchLeadersWidget({
    super.key,
    required this.churchName,
    required this.churchId,
  });

  final String? churchName;
  final int? churchId;

  static String routeName = 'localChurchLeaders';
  static String routePath = 'localChurchLeaders';

  @override
  State<LocalChurchLeadersWidget> createState() =>
      _LocalChurchLeadersWidgetState();
}

class _LocalChurchLeadersWidgetState extends State<LocalChurchLeadersWidget>
    with TickerProviderStateMixin {
  late LocalChurchLeadersModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LocalChurchLeadersModel());

    _model.tabBarController = TabController(
      vsync: this,
      length: 6,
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
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30,
            borderWidth: 1,
            buttonSize: 60,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primaryText,
              size: 30,
            ),
            onPressed: () async {
              context.pop();
            },
          ),
          title: Text(
            'Church Leadership  at  ${widget!.churchName}',
            maxLines: 2,
            style: FlutterFlowTheme.of(context).headlineMedium.override(
                  font: GoogleFonts.inter(
                    fontWeight:
                        FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).primaryText,
                  fontSize: 18,
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                  fontStyle:
                      FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 4,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment(0, 0),
                      child: TabBar(
                        isScrollable: true,
                        labelColor: FlutterFlowTheme.of(context).primaryText,
                        unselectedLabelColor:
                            FlutterFlowTheme.of(context).lebelText,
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
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleMedium
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleMedium
                                      .fontStyle,
                                ),
                        unselectedLabelStyle:
                            FlutterFlowTheme.of(context).titleMedium.override(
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
                        indicatorColor: FlutterFlowTheme.of(context).primary,
                        tabs: [
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              'revttax5' /* Senior Pastor */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              'jdk8sifs' /* Pastors */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              't8epfoyf' /* Departments  */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              'xjhj6h7w' /* Groups  */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              'cm7qugex' /* Cells  */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              '02yd30d3' /* Head of families */,
                            ),
                          ),
                        ],
                        controller: _model.tabBarController,
                        onTap: (i) async {
                          [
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
                        controller: _model.tabBarController,
                        children: [
                          Align(
                            alignment: AlignmentDirectional(0, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Container(
                                      width: double.infinity,
                                      height: 129.7,
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                          width: 2,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Stack(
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
                                                    await Navigator.push(
                                                      context,
                                                      PageTransition(
                                                        type: PageTransitionType
                                                            .fade,
                                                        child:
                                                            FlutterFlowExpandedImageView(
                                                          image: OctoImage(
                                                            placeholderBuilder:
                                                                (_) {
                                                              final blurHash = FFAppState()
                                                                  .allLeaders
                                                                  .where((e) =>
                                                                      (e.churchId ==
                                                                          FFAppState()
                                                                              .localChurch
                                                                              .id) &&
                                                                      (e.isSeniorPastor ==
                                                                          true))
                                                                  .toList()
                                                                  .firstOrNull!
                                                                  .profileImageHashed;

                                                              if (!validateBlurhash(
                                                                  blurHash)) {
                                                                return const SizedBox
                                                                    .shrink();
                                                              }
                                                              return SizedBox
                                                                  .expand(
                                                                child: Image(
                                                                  image: BlurHashImage(
                                                                      blurHash),
                                                                  fit: BoxFit
                                                                      .cover,
                                                                ),
                                                              );
                                                            },
                                                            image: NetworkImage(
                                                              valueOrDefault<
                                                                  String>(
                                                                FFAppState()
                                                                    .allLeaders
                                                                    .where((e) =>
                                                                        (e.churchId ==
                                                                            FFAppState()
                                                                                .localChurch
                                                                                .id) &&
                                                                        (e.isSeniorPastor ==
                                                                            true))
                                                                    .toList()
                                                                    .firstOrNull
                                                                    ?.profileImage,
                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                              ),
                                                            ),
                                                            fit: BoxFit.contain,
                                                          ),
                                                          allowRotation: false,
                                                          tag: valueOrDefault<
                                                              String>(
                                                            FFAppState()
                                                                .allLeaders
                                                                .where((e) =>
                                                                    (e.churchId ==
                                                                        FFAppState()
                                                                            .localChurch
                                                                            .id) &&
                                                                    (e.isSeniorPastor ==
                                                                        true))
                                                                .toList()
                                                                .firstOrNull
                                                                ?.profileImage,
                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                          ),
                                                          useHeroAnimation:
                                                              true,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Hero(
                                                    tag: valueOrDefault<String>(
                                                      FFAppState()
                                                          .allLeaders
                                                          .where((e) =>
                                                              (e.churchId ==
                                                                  FFAppState()
                                                                      .localChurch
                                                                      .id) &&
                                                              (e.isSeniorPastor ==
                                                                  true))
                                                          .toList()
                                                          .firstOrNull
                                                          ?.profileImage,
                                                      'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                    ),
                                                    transitionOnUserGestures:
                                                        true,
                                                    child: ClipRRect(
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
                                                      child: OctoImage(
                                                        placeholderBuilder:
                                                            (_) {
                                                          final blurHash = FFAppState()
                                                              .allLeaders
                                                              .where((e) =>
                                                                  (e.churchId ==
                                                                      FFAppState()
                                                                          .localChurch
                                                                          .id) &&
                                                                  (e.isSeniorPastor ==
                                                                      true))
                                                              .toList()
                                                              .firstOrNull!
                                                              .profileImageHashed;

                                                          if (!validateBlurhash(
                                                              blurHash)) {
                                                            return const SizedBox
                                                                .shrink();
                                                          }
                                                          return SizedBox
                                                              .expand(
                                                            child: Image(
                                                              image:
                                                                  BlurHashImage(
                                                                      blurHash),
                                                              fit: BoxFit.cover,
                                                            ),
                                                          );
                                                        },
                                                        image: NetworkImage(
                                                          valueOrDefault<
                                                              String>(
                                                            FFAppState()
                                                                .allLeaders
                                                                .where((e) =>
                                                                    (e.churchId ==
                                                                        FFAppState()
                                                                            .localChurch
                                                                            .id) &&
                                                                    (e.isSeniorPastor ==
                                                                        true))
                                                                .toList()
                                                                .firstOrNull
                                                                ?.profileImage,
                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                          ),
                                                        ),
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  decoration: BoxDecoration(
                                                    color: Color(0x850A0A0A),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                ),
                                                Align(
                                                  alignment:
                                                      AlignmentDirectional(
                                                          0, 1),
                                                  child: Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                8, 0, 8, 8),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Text(
                                                                    FFAppState()
                                                                        .allLeaders
                                                                        .where((e) =>
                                                                            (e.churchId == FFAppState().localChurch.id) &&
                                                                            (e.isSeniorPastor ==
                                                                                true))
                                                                        .toList()
                                                                        .firstOrNull!
                                                                        .username,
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
                                                                              FlutterFlowTheme.of(context).whiteAll,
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
                                                                  Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    children: [
                                                                      if (FFAppState()
                                                                              .allLeaders
                                                                              .where((e) => (e.churchId == widget!.churchId) && (e.isSeniorPastor == true))
                                                                              .toList()
                                                                              .firstOrNull
                                                                              ?.isSeniorPastor ==
                                                                          true)
                                                                        Icon(
                                                                          Icons
                                                                              .verified_user_outlined,
                                                                          color:
                                                                              FlutterFlowTheme.of(context).whiteAll,
                                                                          size:
                                                                              13,
                                                                        ),
                                                                      if (FFAppState()
                                                                              .allLeaders
                                                                              .where((e) => (e.churchId == widget!.churchId) && (e.isSeniorPastor == true))
                                                                              .toList()
                                                                              .firstOrNull
                                                                              ?.verified ==
                                                                          true)
                                                                        Icon(
                                                                          Icons
                                                                              .verified_outlined,
                                                                          color:
                                                                              FlutterFlowTheme.of(context).whiteAll,
                                                                          size:
                                                                              13,
                                                                        ),
                                                                    ].divide(SizedBox(
                                                                        width:
                                                                            3)),
                                                                  ),
                                                                ].divide(
                                                                    SizedBox(
                                                                        width:
                                                                            8)),
                                                              ),
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      FFAppState()
                                                                          .users
                                                                          .where((e) =>
                                                                              (e.currentChurchId == FFAppState().localChurch.id) &&
                                                                              (e.isSeniorPastor == true))
                                                                          .toList()
                                                                          .firstOrNull!
                                                                          .email,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FontWeight.w300,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.w300,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      FFLocalizations.of(
                                                                              context)
                                                                          .getText(
                                                                        '2vv6bymo' /* Senior Pastor */,
                                                                      ),
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FontWeight.w300,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.w300,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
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
                                                  ),
                                                ),
                                                Align(
                                                  alignment:
                                                      AlignmentDirectional(
                                                          1, 0),
                                                  child: Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                0, 0, 16, 0),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        FlutterFlowIconButton(
                                                          borderRadius: 8,
                                                          buttonSize: 40,
                                                          icon: FaIcon(
                                                            FaIconData(const IconData(
                                                                /* instagram */ 0xf16d,
                                                                fontFamily:
                                                                    'FontAwesomeBrands',
                                                                fontPackage:
                                                                    'font_awesome_flutter')),
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .whiteAll,
                                                            size: 24,
                                                          ),
                                                          onPressed: () async {
                                                            await launchURL(
                                                                'https://instagram.com/.');
                                                          },
                                                        ),
                                                        FlutterFlowIconButton(
                                                          borderRadius: 8,
                                                          buttonSize: 40,
                                                          icon: Icon(
                                                            Icons.tiktok_sharp,
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .whiteAll,
                                                            size: 24,
                                                          ),
                                                          onPressed: () async {
                                                            await launchURL(
                                                                'https://www.tiktok.com/@');
                                                          },
                                                        ),
                                                        FlutterFlowIconButton(
                                                          borderRadius: 8,
                                                          buttonSize: 40,
                                                          icon: Icon(
                                                            Icons
                                                                .facebook_sharp,
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .whiteAll,
                                                            size: 24,
                                                          ),
                                                          onPressed: () async {
                                                            await launchURL(
                                                                'https://facebook.com/');
                                                          },
                                                        ),
                                                        FlutterFlowIconButton(
                                                          borderRadius: 8,
                                                          buttonSize: 40,
                                                          icon: FaIcon(
                                                            FaIconData(const IconData(
                                                                /* times */ 0xf00d,
                                                                fontFamily:
                                                                    'FontAwesomeSolid',
                                                                fontPackage:
                                                                    'font_awesome_flutter')),
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .whiteAll,
                                                            size: 24,
                                                          ),
                                                          onPressed: () async {
                                                            await launchURL(
                                                                'https://x.com/.');
                                                          },
                                                        ),
                                                        FlutterFlowIconButton(
                                                          borderRadius: 8,
                                                          buttonSize: 40,
                                                          icon: FaIcon(
                                                            FaIconData(const IconData(
                                                                /* youtube */ 0xf167,
                                                                fontFamily:
                                                                    'FontAwesomeBrands',
                                                                fontPackage:
                                                                    'font_awesome_flutter')),
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .whiteAll,
                                                            size: 24,
                                                          ),
                                                          onPressed: () async {
                                                            await launchURL(
                                                                'https://youtube.com/@.');
                                                          },
                                                        ),
                                                        FlutterFlowIconButton(
                                                          borderRadius: 8,
                                                          buttonSize: 40,
                                                          icon: FaIcon(
                                                            FaIconData(const IconData(
                                                                /* whatsapp */ 0xf232,
                                                                fontFamily:
                                                                    'FontAwesomeBrands',
                                                                fontPackage:
                                                                    'font_awesome_flutter')),
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .whiteAll,
                                                            size: 24,
                                                          ),
                                                          onPressed: () async {
                                                            await launchURL(
                                                                '\thttps://wa.me/');
                                                          },
                                                        ),
                                                      ].divide(
                                                          SizedBox(height: 16)),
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
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                            child: Builder(
                              builder: (context) {
                                final localChurchPastors = FFAppState()
                                    .allLeaders
                                    .where((e) =>
                                        (e.churchId ==
                                            FFAppState().localChurch.id) &&
                                        (e.isPastor == true) &&
                                        (e.isSeniorPastor == false))
                                    .toList();
                                if (localChurchPastors.isEmpty) {
                                  return EmptyStateDynamicWidget(
                                    icon: Icon(
                                      Icons.notifications_none,
                                      color: FlutterFlowTheme.of(context)
                                          .lebelText,
                                      size: 44,
                                    ),
                                    title: 'No data',
                                    body: 'The list is currently empty',
                                  );
                                }

                                return Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  child: CarouselSlider.builder(
                                    itemCount: localChurchPastors.length,
                                    itemBuilder:
                                        (context, localChurchPastorsIndex, _) {
                                      final localChurchPastorsItem =
                                          localChurchPastors[
                                              localChurchPastorsIndex];
                                      return Container(
                                        width: 220,
                                        height: 129.7,
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .primaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                            width: 2,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Stack(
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
                                                      await Navigator.push(
                                                        context,
                                                        PageTransition(
                                                          type:
                                                              PageTransitionType
                                                                  .fade,
                                                          child:
                                                              FlutterFlowExpandedImageView(
                                                            image: OctoImage(
                                                              placeholderBuilder:
                                                                  (_) {
                                                                final blurHash =
                                                                    localChurchPastorsItem
                                                                        .profileImageHashed;

                                                                if (!validateBlurhash(
                                                                    blurHash)) {
                                                                  return const SizedBox
                                                                      .shrink();
                                                                }
                                                                return SizedBox
                                                                    .expand(
                                                                  child: Image(
                                                                    image: BlurHashImage(
                                                                        blurHash),
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                );
                                                              },
                                                              image:
                                                                  NetworkImage(
                                                                valueOrDefault<
                                                                    String>(
                                                                  localChurchPastorsItem
                                                                      .profileImage,
                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                                ),
                                                              ),
                                                              fit: BoxFit
                                                                  .contain,
                                                            ),
                                                            allowRotation:
                                                                false,
                                                            tag: valueOrDefault<
                                                                String>(
                                                              localChurchPastorsItem
                                                                  .profileImage,
                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' +
                                                                  '$localChurchPastorsIndex',
                                                            ),
                                                            useHeroAnimation:
                                                                true,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Hero(
                                                      tag: valueOrDefault<
                                                          String>(
                                                        localChurchPastorsItem
                                                            .profileImage,
                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' +
                                                            '$localChurchPastorsIndex',
                                                      ),
                                                      transitionOnUserGestures:
                                                          true,
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  8),
                                                          topRight:
                                                              Radius.circular(
                                                                  8),
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  8),
                                                          bottomRight:
                                                              Radius.circular(
                                                                  8),
                                                        ),
                                                        child: OctoImage(
                                                          placeholderBuilder:
                                                              (_) {
                                                            final blurHash =
                                                                localChurchPastorsItem
                                                                    .profileImageHashed;

                                                            if (!validateBlurhash(
                                                                blurHash)) {
                                                              return const SizedBox
                                                                  .shrink();
                                                            }
                                                            return SizedBox
                                                                .expand(
                                                              child: Image(
                                                                image:
                                                                    BlurHashImage(
                                                                        blurHash),
                                                                fit: BoxFit
                                                                    .cover,
                                                              ),
                                                            );
                                                          },
                                                          image: NetworkImage(
                                                            valueOrDefault<
                                                                String>(
                                                              localChurchPastorsItem
                                                                  .profileImage,
                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                            ),
                                                          ),
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                    decoration: BoxDecoration(
                                                      color: Color(0x850A0A0A),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                  ),
                                                  Align(
                                                    alignment:
                                                        AlignmentDirectional(
                                                            0, 1),
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8, 0, 8, 8),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Text(
                                                                      localChurchPastorsItem
                                                                          .username,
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
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                    Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children:
                                                                          [
                                                                        if (localChurchPastorsItem.isSeniorPastor ==
                                                                            true)
                                                                          Icon(
                                                                            Icons.verified_user_outlined,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            size:
                                                                                13,
                                                                          ),
                                                                        if (localChurchPastorsItem.verified ==
                                                                            true)
                                                                          Icon(
                                                                            Icons.verified_outlined,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            size:
                                                                                13,
                                                                          ),
                                                                      ].divide(SizedBox(
                                                                              width: 3)),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          width:
                                                                              5)),
                                                                ),
                                                                Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Text(
                                                                      localChurchPastorsItem
                                                                          .phoneNumber,
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FontWeight.w300,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.w300,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Text(
                                                                      FFLocalizations.of(
                                                                              context)
                                                                          .getText(
                                                                        'jcwwdp3k' /* Pastor */,
                                                                      ),
                                                                      style: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FontWeight.w300,
                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                            ),
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FontWeight.w300,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  Align(
                                                    alignment:
                                                        AlignmentDirectional(
                                                            1, 0),
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  0, 0, 16, 0),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          if (localChurchPastorsItem
                                                                      .instagram !=
                                                                  null &&
                                                              localChurchPastorsItem
                                                                      .instagram !=
                                                                  '')
                                                            FlutterFlowIconButton(
                                                              borderRadius: 8,
                                                              buttonSize: 40,
                                                              icon: FaIcon(
                                                                FaIconData(const IconData(
                                                                    /* instagram */ 0xf16d,
                                                                    fontFamily:
                                                                        'FontAwesomeBrands',
                                                                    fontPackage:
                                                                        'font_awesome_flutter')),
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .whiteAll,
                                                                size: 24,
                                                              ),
                                                              onPressed:
                                                                  () async {
                                                                await launchURL(
                                                                    'https://instagram.com/${localChurchPastorsItem.instagram}');
                                                              },
                                                            ),
                                                          if (localChurchPastorsItem
                                                                      .tiktok !=
                                                                  null &&
                                                              localChurchPastorsItem
                                                                      .tiktok !=
                                                                  '')
                                                            FlutterFlowIconButton(
                                                              borderRadius: 8,
                                                              buttonSize: 40,
                                                              icon: Icon(
                                                                Icons
                                                                    .tiktok_sharp,
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .whiteAll,
                                                                size: 24,
                                                              ),
                                                              onPressed:
                                                                  () async {
                                                                await launchURL(
                                                                    'https://www.tiktok.com/@${localChurchPastorsItem.tiktok}');
                                                              },
                                                            ),
                                                          if (localChurchPastorsItem
                                                                      .facebook !=
                                                                  null &&
                                                              localChurchPastorsItem
                                                                      .facebook !=
                                                                  '')
                                                            FlutterFlowIconButton(
                                                              borderRadius: 8,
                                                              buttonSize: 40,
                                                              icon: Icon(
                                                                Icons
                                                                    .facebook_sharp,
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .whiteAll,
                                                                size: 24,
                                                              ),
                                                              onPressed:
                                                                  () async {
                                                                await launchURL(
                                                                    'https://facebook.com/${localChurchPastorsItem.facebook}');
                                                              },
                                                            ),
                                                          if (localChurchPastorsItem
                                                                      .xTwitter !=
                                                                  null &&
                                                              localChurchPastorsItem
                                                                      .xTwitter !=
                                                                  '')
                                                            FlutterFlowIconButton(
                                                              borderRadius: 8,
                                                              buttonSize: 40,
                                                              icon: FaIcon(
                                                                FaIconData(const IconData(
                                                                    /* times */ 0xf00d,
                                                                    fontFamily:
                                                                        'FontAwesomeSolid',
                                                                    fontPackage:
                                                                        'font_awesome_flutter')),
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .whiteAll,
                                                                size: 24,
                                                              ),
                                                              onPressed:
                                                                  () async {
                                                                await launchURL(
                                                                    'https://x.com/${localChurchPastorsItem.xTwitter}');
                                                              },
                                                            ),
                                                          if (localChurchPastorsItem
                                                                      .youtube !=
                                                                  null &&
                                                              localChurchPastorsItem
                                                                      .youtube !=
                                                                  '')
                                                            FlutterFlowIconButton(
                                                              borderRadius: 8,
                                                              buttonSize: 40,
                                                              icon: FaIcon(
                                                                FaIconData(const IconData(
                                                                    /* youtube */ 0xf167,
                                                                    fontFamily:
                                                                        'FontAwesomeBrands',
                                                                    fontPackage:
                                                                        'font_awesome_flutter')),
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .whiteAll,
                                                                size: 24,
                                                              ),
                                                              onPressed:
                                                                  () async {
                                                                await launchURL(
                                                                    'https://youtube.com/@${localChurchPastorsItem.youtube}');
                                                              },
                                                            ),
                                                          if (localChurchPastorsItem
                                                                      .whatsapp !=
                                                                  null &&
                                                              localChurchPastorsItem
                                                                      .whatsapp !=
                                                                  '')
                                                            FlutterFlowIconButton(
                                                              borderRadius: 8,
                                                              buttonSize: 40,
                                                              icon: FaIcon(
                                                                FaIconData(const IconData(
                                                                    /* whatsapp */ 0xf232,
                                                                    fontFamily:
                                                                        'FontAwesomeBrands',
                                                                    fontPackage:
                                                                        'font_awesome_flutter')),
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .whiteAll,
                                                                size: 24,
                                                              ),
                                                              onPressed:
                                                                  () async {
                                                                await launchURL(
                                                                    'https://wa.me/${localChurchPastorsItem.whatsapp}');
                                                              },
                                                            ),
                                                        ].divide(SizedBox(
                                                            height: 8)),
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
                                    carouselController:
                                        _model.carouselController ??=
                                            CarouselSliderController(),
                                    options: CarouselOptions(
                                      initialPage: max(
                                          0,
                                          min(1,
                                              localChurchPastors.length - 1)),
                                      viewportFraction: 0.7,
                                      disableCenter: true,
                                      enlargeCenterPage: true,
                                      enlargeFactor: 0.25,
                                      enableInfiniteScroll: true,
                                      scrollDirection: Axis.vertical,
                                      autoPlay: true,
                                      autoPlayAnimationDuration:
                                          Duration(milliseconds: 800),
                                      autoPlayInterval:
                                          Duration(milliseconds: (800 + 4000)),
                                      autoPlayCurve: Curves.linear,
                                      pauseAutoPlayInFiniteScroll: true,
                                      onPageChanged: (index, _) =>
                                          _model.carouselCurrentIndex = index,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final localChurchDepartments = FFAppState()
                                        .departments
                                        .where((e) =>
                                            e.churchId == widget!.churchId)
                                        .toList();
                                    if (localChurchDepartments.isEmpty) {
                                      return EmptyStateDynamicWidget(
                                        icon: Icon(
                                          Icons.notifications_none,
                                          color: FlutterFlowTheme.of(context)
                                              .lebelText,
                                          size: 44,
                                        ),
                                        title: 'No data',
                                        body: 'The list is current empty',
                                      );
                                    }

                                    return ListView.separated(
                                      padding: EdgeInsets.fromLTRB(
                                        0,
                                        12,
                                        0,
                                        44,
                                      ),
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemCount: localChurchDepartments.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 18),
                                      itemBuilder: (context,
                                          localChurchDepartmentsIndex) {
                                        final localChurchDepartmentsItem =
                                            localChurchDepartments[
                                                localChurchDepartmentsIndex];
                                        return Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  8, 0, 8, 0),
                                          child: Material(
                                            color: Colors.transparent,
                                            elevation: 8,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0,
                                                                        0,
                                                                        0,
                                                                        8),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    localChurchDepartmentsItem
                                                                        .name,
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
                                                                              16,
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
                                                              ],
                                                            ),
                                                          ),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    wrapWithModel(
                                                                  model: _model
                                                                      .departmentLeadersModels
                                                                      .getModel(
                                                                    localChurchDepartmentsItem
                                                                        .id
                                                                        .toString(),
                                                                    localChurchDepartmentsIndex,
                                                                  ),
                                                                  updateCallback: () =>
                                                                      safeSetState(
                                                                          () {}),
                                                                  child:
                                                                      LeadersInHorizontalCorouselWidget(
                                                                    key: Key(
                                                                      'Keyby8_${localChurchDepartmentsItem.id.toString()}',
                                                                    ),
                                                                    familyId: 0,
                                                                    dptID:
                                                                        localChurchDepartmentsItem
                                                                            .id,
                                                                    grpID: 0,
                                                                    localChurchDptLeaders:
                                                                        true,
                                                                    localChurchGrpLeaders:
                                                                        false,
                                                                    localChurchCellLeaders:
                                                                        false,
                                                                    localChurchFamilyLeaders:
                                                                        false,
                                                                    stateDptLeaders:
                                                                        false,
                                                                    nationalDptLeaders:
                                                                        false,
                                                                    churchId:
                                                                        widget!
                                                                            .churchId,
                                                                    stateId: 0,
                                                                    cellId: 0,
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
                          Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final localChurchGroups = FFAppState()
                                        .groups
                                        .where((e) =>
                                            e.churchId == widget!.churchId)
                                        .toList();
                                    if (localChurchGroups.isEmpty) {
                                      return EmptyStateDynamicWidget(
                                        icon: Icon(
                                          Icons.notifications_none,
                                          color: FlutterFlowTheme.of(context)
                                              .lebelText,
                                          size: 44,
                                        ),
                                        title: 'No data',
                                        body: 'The list is current empty',
                                      );
                                    }

                                    return ListView.separated(
                                      padding: EdgeInsets.fromLTRB(
                                        0,
                                        12,
                                        0,
                                        44,
                                      ),
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemCount: localChurchGroups.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 18),
                                      itemBuilder:
                                          (context, localChurchGroupsIndex) {
                                        final localChurchGroupsItem =
                                            localChurchGroups[
                                                localChurchGroupsIndex];
                                        return Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  8, 0, 8, 0),
                                          child: Material(
                                            color: Colors.transparent,
                                            elevation: 8,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0,
                                                                        0,
                                                                        0,
                                                                        8),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    localChurchGroupsItem
                                                                        .name,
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
                                                                              16,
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
                                                              ],
                                                            ),
                                                          ),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    LeadersInHorizontalCorouselWidget(
                                                                  key: Key(
                                                                      'Key9hg_${localChurchGroupsIndex}_of_${localChurchGroups.length}'),
                                                                  familyId: 0,
                                                                  dptID: 0,
                                                                  grpID:
                                                                      localChurchGroupsItem
                                                                          .id,
                                                                  localChurchDptLeaders:
                                                                      false,
                                                                  localChurchGrpLeaders:
                                                                      true,
                                                                  localChurchCellLeaders:
                                                                      false,
                                                                  localChurchFamilyLeaders:
                                                                      false,
                                                                  stateDptLeaders:
                                                                      false,
                                                                  nationalDptLeaders:
                                                                      false,
                                                                  churchId: widget!
                                                                      .churchId,
                                                                  stateId: 0,
                                                                  cellId: 0,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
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
                          Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final localChurchCell = FFAppState()
                                        .cells
                                        .where((e) =>
                                            e.churchId == widget!.churchId)
                                        .toList();
                                    if (localChurchCell.isEmpty) {
                                      return EmptyStateDynamicWidget(
                                        icon: Icon(
                                          Icons.notifications_none,
                                          color: FlutterFlowTheme.of(context)
                                              .lebelText,
                                          size: 44,
                                        ),
                                        title: 'No data',
                                        body: 'The list is current empty',
                                      );
                                    }

                                    return ListView.separated(
                                      padding: EdgeInsets.fromLTRB(
                                        0,
                                        12,
                                        0,
                                        44,
                                      ),
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemCount: localChurchCell.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 18),
                                      itemBuilder:
                                          (context, localChurchCellIndex) {
                                        final localChurchCellItem =
                                            localChurchCell[
                                                localChurchCellIndex];
                                        return Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  8, 0, 8, 0),
                                          child: Material(
                                            color: Colors.transparent,
                                            elevation: 8,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0,
                                                                        0,
                                                                        0,
                                                                        8),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    localChurchCellItem
                                                                        .name,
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
                                                                              16,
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
                                                              ],
                                                            ),
                                                          ),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    LeadersInHorizontalCorouselWidget(
                                                                  key: Key(
                                                                      'Key8ow_${localChurchCellIndex}_of_${localChurchCell.length}'),
                                                                  familyId: 0,
                                                                  dptID: 0,
                                                                  grpID: 0,
                                                                  localChurchDptLeaders:
                                                                      false,
                                                                  localChurchGrpLeaders:
                                                                      false,
                                                                  localChurchCellLeaders:
                                                                      true,
                                                                  localChurchFamilyLeaders:
                                                                      false,
                                                                  stateDptLeaders:
                                                                      false,
                                                                  nationalDptLeaders:
                                                                      false,
                                                                  churchId: widget!
                                                                      .churchId,
                                                                  stateId: 0,
                                                                  cellId:
                                                                      localChurchCellItem
                                                                          .id,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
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
                          Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      12, 0, 12, 0),
                                  child: Builder(
                                    builder: (context) {
                                      final families = FFAppState()
                                          .families
                                          .where((e) =>
                                              e.churchId == widget!.churchId)
                                          .toList();

                                      return MasonryGridView.builder(
                                        gridDelegate:
                                            SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                        ),
                                        crossAxisSpacing: 10,
                                        mainAxisSpacing: 10,
                                        itemCount: families.length,
                                        padding: EdgeInsets.fromLTRB(
                                          0,
                                          12,
                                          0,
                                          44,
                                        ),
                                        itemBuilder: (context, familiesIndex) {
                                          final familiesItem =
                                              families[familiesIndex];
                                          return Material(
                                            color: Colors.transparent,
                                            elevation: 8,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0,
                                                                        0,
                                                                        0,
                                                                        8),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    familiesItem
                                                                        .name,
                                                                    maxLines: 2,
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
                                                              ],
                                                            ),
                                                          ),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    Container(
                                                                  width: 220,
                                                                  height: 129.7,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primaryBackground,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            12),
                                                                    border:
                                                                        Border
                                                                            .all(
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .secondaryBackground,
                                                                      width: 2,
                                                                    ),
                                                                  ),
                                                                  child:
                                                                      Builder(
                                                                    builder:
                                                                        (context) {
                                                                      if (FFAppState()
                                                                          .allLeaders
                                                                          .where((e) =>
                                                                              e.familyId ==
                                                                              familiesItem.id)
                                                                          .toList()
                                                                          .isNotEmpty) {
                                                                        return Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Stack(
                                                                                children: [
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
                                                                                            image: OctoImage(
                                                                                              placeholderBuilder: (_) {
                                                                                                final blurHash = valueOrDefault<String>(
                                                                                                  FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.profileImageHashed,
                                                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                                                                );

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
                                                                                                  FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.profileImage,
                                                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                                                                ),
                                                                                              ),
                                                                                              fit: BoxFit.contain,
                                                                                            ),
                                                                                            allowRotation: false,
                                                                                            tag: valueOrDefault<String>(
                                                                                              FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.profileImage,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' + '$familiesIndex',
                                                                                            ),
                                                                                            useHeroAnimation: true,
                                                                                          ),
                                                                                        ),
                                                                                      );
                                                                                    },
                                                                                    child: Hero(
                                                                                      tag: valueOrDefault<String>(
                                                                                        FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.profileImage,
                                                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' + '$familiesIndex',
                                                                                      ),
                                                                                      transitionOnUserGestures: true,
                                                                                      child: ClipRRect(
                                                                                        borderRadius: BorderRadius.only(
                                                                                          topLeft: Radius.circular(8),
                                                                                          topRight: Radius.circular(8),
                                                                                          bottomLeft: Radius.circular(8),
                                                                                          bottomRight: Radius.circular(8),
                                                                                        ),
                                                                                        child: OctoImage(
                                                                                          placeholderBuilder: (_) {
                                                                                            final blurHash = valueOrDefault<String>(
                                                                                              FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.profileImageHashed,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                                                            );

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
                                                                                              FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.profileImage,
                                                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                                                            ),
                                                                                          ),
                                                                                          width: double.infinity,
                                                                                          height: double.infinity,
                                                                                          fit: BoxFit.cover,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  Container(
                                                                                    width: double.infinity,
                                                                                    height: double.infinity,
                                                                                    decoration: BoxDecoration(
                                                                                      color: Color(0x850A0A0A),
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  Align(
                                                                                    alignment: AlignmentDirectional(0, 1),
                                                                                    child: Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
                                                                                      child: Row(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        children: [
                                                                                          Expanded(
                                                                                            child: Column(
                                                                                              mainAxisSize: MainAxisSize.min,
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: [
                                                                                                Row(
                                                                                                  mainAxisSize: MainAxisSize.min,
                                                                                                  children: [
                                                                                                    Text(
                                                                                                      FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull!.username,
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
                                                                                                  ],
                                                                                                ),
                                                                                                Row(
                                                                                                  mainAxisSize: MainAxisSize.min,
                                                                                                  children: [
                                                                                                    Text(
                                                                                                      FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull!.phoneNumber,
                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                            font: GoogleFonts.inter(
                                                                                                              fontWeight: FontWeight.w300,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                            color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                            letterSpacing: 0.0,
                                                                                                            fontWeight: FontWeight.w300,
                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                          ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  Align(
                                                                                    alignment: AlignmentDirectional(1, 0),
                                                                                    child: Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(0, 0, 14, 0),
                                                                                      child: Column(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                                                        children: [
                                                                                          if (FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.instagram != null && FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.instagram != '')
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                await launchURL('https://instagram.com/${FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.instagram}');
                                                                                              },
                                                                                              child: FaIcon(
                                                                                                FaIconData(const IconData(/* instagram */ 0xf16d, fontFamily: 'FontAwesomeBrands', fontPackage: 'font_awesome_flutter')),
                                                                                                color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                size: 12,
                                                                                              ),
                                                                                            ),
                                                                                          if ((FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.tiktok != null && FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.tiktok != '') != null)
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                await launchURL('https://www.tiktok.com/@${FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.tiktok}');
                                                                                              },
                                                                                              child: Icon(
                                                                                                Icons.tiktok,
                                                                                                color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                size: 12,
                                                                                              ),
                                                                                            ),
                                                                                          if (FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.facebook != null && FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.facebook != '')
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                await launchURL('https://facebook.com/${FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.facebook}');
                                                                                              },
                                                                                              child: Icon(
                                                                                                Icons.facebook_rounded,
                                                                                                color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                size: 12,
                                                                                              ),
                                                                                            ),
                                                                                          if (FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.xTwitter != null && FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.xTwitter != '')
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                await launchURL('https://x.com/${FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.phoneNumber}');
                                                                                              },
                                                                                              child: FaIcon(
                                                                                                FaIconData(const IconData(/* times */ 0xf00d, fontFamily: 'FontAwesomeSolid', fontPackage: 'font_awesome_flutter')),
                                                                                                color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                size: 12,
                                                                                              ),
                                                                                            ),
                                                                                          if (FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.youtube != null && FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.youtube != '')
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                await launchURL('https://youtube.com/@${FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.youtube}');
                                                                                              },
                                                                                              child: FaIcon(
                                                                                                FaIconData(const IconData(/* youtube */ 0xf167, fontFamily: 'FontAwesomeBrands', fontPackage: 'font_awesome_flutter')),
                                                                                                color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                size: 12,
                                                                                              ),
                                                                                            ),
                                                                                          if ((FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.whatsapp != null && FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.whatsapp != '') != null)
                                                                                            InkWell(
                                                                                              splashColor: Colors.transparent,
                                                                                              focusColor: Colors.transparent,
                                                                                              hoverColor: Colors.transparent,
                                                                                              highlightColor: Colors.transparent,
                                                                                              onTap: () async {
                                                                                                await launchURL('https://wa.me/${FFAppState().allLeaders.where((e) => e.familyId == familiesItem.id).toList().firstOrNull?.whatsapp}');
                                                                                              },
                                                                                              child: FaIcon(
                                                                                                FaIconData(const IconData(/* whatsapp */ 0xf232, fontFamily: 'FontAwesomeBrands', fontPackage: 'font_awesome_flutter')),
                                                                                                color: FlutterFlowTheme.of(context).whiteAll,
                                                                                                size: 12,
                                                                                              ),
                                                                                            ),
                                                                                        ].divide(SizedBox(height: 8)),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        );
                                                                      } else {
                                                                        return EmptyStateDynamicWidget(
                                                                          key: Key(
                                                                              'Keyrfr_${familiesIndex}_of_${families.length}'),
                                                                          icon:
                                                                              Icon(
                                                                            Icons.notifications_none,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).lebelText,
                                                                            size:
                                                                                44,
                                                                          ),
                                                                          title:
                                                                              FFLocalizations.of(context).getText(
                                                                            'thlgmrnt' /* No data */,
                                                                          ),
                                                                          body:
                                                                              FFLocalizations.of(context).getText(
                                                                            'kzi18oqm' /* It seems the HOF is not assign... */,
                                                                          ),
                                                                        );
                                                                      }
                                                                    },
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
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
