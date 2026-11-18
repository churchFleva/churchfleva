import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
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

import 'leaders_in_horizontal_corousel_model.dart';
export 'leaders_in_horizontal_corousel_model.dart';

class LeadersInHorizontalCorouselWidget extends StatefulWidget {
  const LeadersInHorizontalCorouselWidget({
    super.key,
    this.familyId,
    this.dptID,
    this.grpID,
    this.localChurchDptLeaders,
    this.localChurchGrpLeaders,
    this.localChurchCellLeaders,
    this.localChurchFamilyLeaders,
    this.stateDptLeaders,
    this.nationalDptLeaders,
    this.churchId,
    this.stateId,
    this.cellId,
  });

  final int? familyId;
  final int? dptID;
  final int? grpID;
  final bool? localChurchDptLeaders;
  final bool? localChurchGrpLeaders;
  final bool? localChurchCellLeaders;
  final bool? localChurchFamilyLeaders;
  final bool? stateDptLeaders;
  final bool? nationalDptLeaders;
  final int? churchId;
  final int? stateId;
  final int? cellId;

  @override
  State<LeadersInHorizontalCorouselWidget> createState() =>
      _LeadersInHorizontalCorouselWidgetState();
}

class _LeadersInHorizontalCorouselWidgetState
    extends State<LeadersInHorizontalCorouselWidget> {
  late LeadersInHorizontalCorouselModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LeadersInHorizontalCorouselModel());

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

    return Builder(
      builder: (context) {
        final leaders = () {
          if (widget!.localChurchDptLeaders == true) {
            return FFAppState()
                .allLeaders
                .where((e) =>
                    (e.churchId == widget!.churchId) &&
                    (e.isLocalChurch == true) &&
                    (e.leadershipLevelId == 1) &&
                    (e.isDpt == true) &&
                    (e.dptId ==
                        valueOrDefault<int>(
                          widget!.dptID,
                          0,
                        )))
                .toList();
          } else if (widget!.localChurchGrpLeaders == true) {
            return FFAppState()
                .allLeaders
                .where((e) =>
                    (e.churchId == widget!.churchId) &&
                    (e.isLocalChurch == true) &&
                    (e.leadershipLevelId == 1) &&
                    (e.isGrp == true) &&
                    (e.grpId == widget!.grpID))
                .toList();
          } else if (widget!.localChurchCellLeaders == true) {
            return FFAppState()
                .allLeaders
                .where((e) =>
                    (e.churchId == widget!.churchId) &&
                    (e.isLocalChurch == true) &&
                    (e.leadershipLevelId == 1) &&
                    (e.isCell == true) &&
                    (e.cellId == widget!.cellId))
                .toList();
          } else if (widget!.localChurchFamilyLeaders == true) {
            return FFAppState()
                .allLeaders
                .where((e) =>
                    (e.churchId == widget!.churchId) &&
                    (e.isLocalChurch == true) &&
                    (e.leadershipLevelId == 1) &&
                    (e.isFamily == true) &&
                    (e.familyId == widget!.familyId))
                .toList();
          } else if (widget!.stateDptLeaders == true) {
            return FFAppState()
                .allLeaders
                .where((e) =>
                    (e.stateId == widget!.stateId) &&
                    (e.isState == true) &&
                    (e.leadershipLevelId == 2) &&
                    (e.isDpt == true) &&
                    (e.dptId == widget!.dptID))
                .toList();
          } else if (widget!.nationalDptLeaders == true) {
            return FFAppState()
                .allLeaders
                .where((e) =>
                    (e.isNational == true) &&
                    (e.leadershipLevelId == 3) &&
                    (e.isDpt == true) &&
                    (e.dptId == widget!.dptID))
                .toList();
          } else {
            return FFAppState()
                .allLeaders
                .where((e) => e.leadershipLevelId == 100)
                .toList();
          }
        }()
            .toList();
        if (leaders.isEmpty) {
          return EmptyStateDynamicWidget(
            icon: Icon(
              Icons.notifications_none,
              color: FlutterFlowTheme.of(context).lebelText,
              size: 44,
            ),
            title: 'No data',
            body: 'The list is currently empty',
          );
        }

        return Container(
          width: double.infinity,
          height: 189.5,
          child: CarouselSlider.builder(
            itemCount: leaders.length,
            itemBuilder: (context, leadersIndex, _) {
              final leadersItem = leaders[leadersIndex];
              return Container(
                width: 254.8,
                height: 129.7,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                        final blurHash =
                                            leadersItem.profileImageHashed;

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
                                          leadersItem.profileImage,
                                          'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png',
                                        ),
                                      ),
                                      fit: BoxFit.contain,
                                    ),
                                    allowRotation: false,
                                    tag: valueOrDefault<String>(
                                      leadersItem.profileImage,
                                      'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' +
                                          '$leadersIndex',
                                    ),
                                    useHeroAnimation: true,
                                  ),
                                ),
                              );
                            },
                            child: Hero(
                              tag: valueOrDefault<String>(
                                leadersItem.profileImage,
                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png' +
                                    '$leadersIndex',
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
                                    final blurHash =
                                        leadersItem.profileImageHashed;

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
                                      leadersItem.profileImage,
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
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Text(
                                              leadersItem.username
                                                  .maybeHandleOverflow(
                                                maxChars: 30,
                                              ),
                                              maxLines: 2,
                                              style:
                                                  FlutterFlowTheme.of(context)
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
                                                                .whiteAll,
                                                        fontSize: 12,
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
                                            Expanded(
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (leadersItem
                                                          .isSeniorPastor ==
                                                      true)
                                                    Icon(
                                                      Icons
                                                          .verified_user_outlined,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .whiteAll,
                                                      size: 12,
                                                    ),
                                                  if (leadersItem
                                                          .isSeniorPastor ==
                                                      true)
                                                    Icon(
                                                      Icons.verified_outlined,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .whiteAll,
                                                      size: 12,
                                                    ),
                                                ].divide(SizedBox(width: 2)),
                                              ),
                                            ),
                                          ].divide(SizedBox(width: 5)),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Text(
                                              leadersItem.phoneNumber,
                                              maxLines: 1,
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .bodyMedium
                                                  .override(
                                                    font: GoogleFonts.inter(
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMedium
                                                              .fontStyle,
                                                    ),
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .whiteAll,
                                                    fontSize: 12,
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.w300,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontStyle,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(0, 0, 28, 0),
                                                child: Text(
                                                  leadersItem.positionName,
                                                  maxLines: 2,
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        font: GoogleFonts.inter(
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontStyle,
                                                        ),
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .whiteAll,
                                                        fontSize: 12,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontStyle,
                                                      ),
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
                            alignment: AlignmentDirectional(1, 0),
                            child: Padding(
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(0, 0, 14, 0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (leadersItem.instagram != null &&
                                      leadersItem.instagram != '')
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await launchURL(
                                            'https://instagram.com/${leadersItem.instagram}');
                                      },
                                      child: FaIcon(
                                        FaIconData(const IconData(
                                            /* instagram */ 0xf16d,
                                            fontFamily: 'FontAwesomeBrands',
                                            fontPackage:
                                                'font_awesome_flutter')),
                                        color: FlutterFlowTheme.of(context)
                                            .whiteAll,
                                        size: 16,
                                      ),
                                    ),
                                  if (leadersItem.tiktok != null &&
                                      leadersItem.tiktok != '')
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await launchURL(
                                            'https://www.tiktok.com/@${leadersItem.tiktok}');
                                      },
                                      child: Icon(
                                        Icons.tiktok,
                                        color: FlutterFlowTheme.of(context)
                                            .whiteAll,
                                        size: 16,
                                      ),
                                    ),
                                  if (leadersItem.facebook != null &&
                                      leadersItem.facebook != '')
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await launchURL(
                                            'https://facebook.com/${leadersItem.facebook}');
                                      },
                                      child: Icon(
                                        Icons.facebook_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .whiteAll,
                                        size: 16,
                                      ),
                                    ),
                                  if (leadersItem.xTwitter != null &&
                                      leadersItem.xTwitter != '')
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await launchURL(
                                            'https://x.com/${leadersItem.xTwitter}');
                                      },
                                      child: FaIcon(
                                        FaIconData(const IconData(
                                            /* times */ 0xf00d,
                                            fontFamily: 'FontAwesomeSolid',
                                            fontPackage:
                                                'font_awesome_flutter')),
                                        color: FlutterFlowTheme.of(context)
                                            .whiteAll,
                                        size: 16,
                                      ),
                                    ),
                                  if (leadersItem.youtube != null &&
                                      leadersItem.youtube != '')
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await launchURL(
                                            'https://youtube.com/@${leadersItem.youtube}');
                                      },
                                      child: FaIcon(
                                        FaIconData(const IconData(
                                            /* youtube */ 0xf167,
                                            fontFamily: 'FontAwesomeBrands',
                                            fontPackage:
                                                'font_awesome_flutter')),
                                        color: FlutterFlowTheme.of(context)
                                            .whiteAll,
                                        size: 16,
                                      ),
                                    ),
                                  if (leadersItem.whatsapp != null &&
                                      leadersItem.whatsapp != '')
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await launchURL(
                                            'https://wa.me/${leadersItem.whatsapp}');
                                      },
                                      child: FaIcon(
                                        FaIconData(const IconData(
                                            /* whatsapp */ 0xf232,
                                            fontFamily: 'FontAwesomeBrands',
                                            fontPackage:
                                                'font_awesome_flutter')),
                                        color: FlutterFlowTheme.of(context)
                                            .whiteAll,
                                        size: 16,
                                      ),
                                    ),
                                ].divide(SizedBox(height: 12)),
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
            carouselController: _model.carouselController ??=
                CarouselSliderController(),
            options: CarouselOptions(
              initialPage: max(0, min(1, leaders.length - 1)),
              viewportFraction: 0.5,
              disableCenter: true,
              enlargeCenterPage: true,
              enlargeFactor: 0.25,
              enableInfiniteScroll: false,
              scrollDirection: Axis.horizontal,
              autoPlay: true,
              autoPlayAnimationDuration: Duration(milliseconds: 800),
              autoPlayInterval: Duration(milliseconds: (800 + 4000)),
              autoPlayCurve: Curves.linear,
              pauseAutoPlayInFiniteScroll: true,
              onPageChanged: (index, _) => _model.carouselCurrentIndex = index,
            ),
          ),
        );
      },
    );
  }
}
