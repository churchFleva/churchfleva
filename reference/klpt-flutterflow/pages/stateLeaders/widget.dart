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
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import 'state_leaders_model.dart';
export 'state_leaders_model.dart';

class StateLeadersWidget extends StatefulWidget {
  const StateLeadersWidget({
    super.key,
    required this.stateName,
    required this.stateId,
  });

  final String? stateName;
  final int? stateId;

  static String routeName = 'stateLeaders';
  static String routePath = 'stateLeaders';

  @override
  State<StateLeadersWidget> createState() => _StateLeadersWidgetState();
}

class _StateLeadersWidgetState extends State<StateLeadersWidget>
    with TickerProviderStateMixin {
  late StateLeadersModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => StateLeadersModel());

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
            'Province Leadership  at  ${widget!.stateName}',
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
                              'twu3s81a' /* State Executive */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              '80dz5juu' /* Departments  */,
                            ),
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
                                EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
                            child: Builder(
                              builder: (context) {
                                final stateExecutives = FFAppState()
                                    .allLeaders
                                    .where((e) =>
                                        (e.isState == true) &&
                                        (e.stateId == widget!.stateId))
                                    .toList();
                                if (stateExecutives.isEmpty) {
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
                                  height: 200,
                                  child: CarouselSlider.builder(
                                    itemCount: stateExecutives.length,
                                    itemBuilder:
                                        (context, stateExecutivesIndex, _) {
                                      final stateExecutivesItem =
                                          stateExecutives[stateExecutivesIndex];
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
                                                                    stateExecutivesItem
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
                                                                  stateExecutivesItem
                                                                      .profileImage,
                                                                  'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                                ),
                                                              ),
                                                              fit: BoxFit
                                                                  .contain,
                                                              alignment:
                                                                  Alignment(
                                                                      0, -1),
                                                            ),
                                                            allowRotation:
                                                                false,
                                                            tag: valueOrDefault<
                                                                String>(
                                                              stateExecutivesItem
                                                                  .profileImage,
                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' +
                                                                  '$stateExecutivesIndex',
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
                                                        stateExecutivesItem
                                                            .profileImage,
                                                        'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' +
                                                            '$stateExecutivesIndex',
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
                                                                stateExecutivesItem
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
                                                              stateExecutivesItem
                                                                  .profileImage,
                                                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                                            ),
                                                          ),
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                          fit: BoxFit.cover,
                                                          alignment:
                                                              Alignment(0, -1),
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
                                                                      stateExecutivesItem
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
                                                                        if (stateExecutivesItem.isSeniorPastor ==
                                                                            true)
                                                                          Icon(
                                                                            Icons.verified_user_outlined,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).whiteAll,
                                                                            size:
                                                                                13,
                                                                          ),
                                                                        if (stateExecutivesItem.verified ==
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
                                                                      stateExecutivesItem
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
                                                                      stateExecutivesItem
                                                                          .positionName,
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
                                                          if (stateExecutivesItem
                                                                      .instagram !=
                                                                  null &&
                                                              stateExecutivesItem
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
                                                                    'https://instagram.com/${stateExecutivesItem.instagram}');
                                                              },
                                                            ),
                                                          if (stateExecutivesItem
                                                                      .tiktok !=
                                                                  null &&
                                                              stateExecutivesItem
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
                                                                    'https://www.tiktok.com/@${stateExecutivesItem.tiktok}');
                                                              },
                                                            ),
                                                          if (stateExecutivesItem
                                                                      .facebook !=
                                                                  null &&
                                                              stateExecutivesItem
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
                                                                    'https://facebook.com/${stateExecutivesItem.facebook}');
                                                              },
                                                            ),
                                                          if (stateExecutivesItem
                                                                      .xTwitter !=
                                                                  null &&
                                                              stateExecutivesItem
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
                                                                    'https://x.com/${stateExecutivesItem.xTwitter}');
                                                              },
                                                            ),
                                                          if (stateExecutivesItem
                                                                      .youtube !=
                                                                  null &&
                                                              stateExecutivesItem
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
                                                                    'https://youtube.com/@${stateExecutivesItem.youtube}');
                                                              },
                                                            ),
                                                          if (stateExecutivesItem
                                                                      .whatsapp !=
                                                                  null &&
                                                              stateExecutivesItem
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
                                                                    'https://wa.me/${stateExecutivesItem.whatsapp}');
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
                                      initialPage: max(0,
                                          min(1, stateExecutives.length - 1)),
                                      viewportFraction: 0.7,
                                      disableCenter: true,
                                      enlargeCenterPage: true,
                                      enlargeFactor: 0.25,
                                      enableInfiniteScroll: false,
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
                                    final stateDepartments =
                                        FFAppState().departments.toList();
                                    if (stateDepartments.isEmpty) {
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
                                      itemCount: stateDepartments.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 18),
                                      itemBuilder:
                                          (context, stateDepartmentsIndex) {
                                        final stateDepartmentsItem =
                                            stateDepartments[
                                                stateDepartmentsIndex];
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
                                                                    stateDepartmentsItem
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
                                                                    stateDepartmentsItem
                                                                        .id
                                                                        .toString(),
                                                                    stateDepartmentsIndex,
                                                                  ),
                                                                  updateCallback: () =>
                                                                      safeSetState(
                                                                          () {}),
                                                                  child:
                                                                      LeadersInHorizontalCorouselWidget(
                                                                    key: Key(
                                                                      'Key3we_${stateDepartmentsItem.id.toString()}',
                                                                    ),
                                                                    familyId: 0,
                                                                    dptID:
                                                                        stateDepartmentsItem
                                                                            .id,
                                                                    grpID: 0,
                                                                    localChurchDptLeaders:
                                                                        false,
                                                                    localChurchGrpLeaders:
                                                                        false,
                                                                    localChurchCellLeaders:
                                                                        false,
                                                                    localChurchFamilyLeaders:
                                                                        false,
                                                                    stateDptLeaders:
                                                                        true,
                                                                    nationalDptLeaders:
                                                                        false,
                                                                    churchId: 0,
                                                                    stateId: widget!
                                                                        .stateId,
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
