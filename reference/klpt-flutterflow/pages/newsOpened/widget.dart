import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empt_roles_widget.dart';
import '/components/news_page_view_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/news/text_input_field/text_input_field_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'news_opened_model.dart';
export 'news_opened_model.dart';

class NewsOpenedWidget extends StatefulWidget {
  const NewsOpenedWidget({
    super.key,
    this.newsId,
    this.authorName,
    this.authorProfilePicture,
    this.verified,
    this.isSeniorPastor,
    this.createdAt,
    this.title,
    this.description,
    this.coverPhoto,
    this.otherPhotos,
    this.roles,
    this.viewers,
  });

  final int? newsId;
  final String? authorName;
  final String? authorProfilePicture;
  final bool? verified;
  final bool? isSeniorPastor;
  final String? createdAt;
  final String? title;
  final String? description;
  final PhotoTypeStruct? coverPhoto;
  final List<PhotoTypeStruct>? otherPhotos;
  final List<String>? roles;
  final int? viewers;

  static String routeName = 'newsOpened';
  static String routePath = 'newsOpened';

  @override
  State<NewsOpenedWidget> createState() => _NewsOpenedWidgetState();
}

class _NewsOpenedWidgetState extends State<NewsOpenedWidget>
    with TickerProviderStateMixin {
  late NewsOpenedModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NewsOpenedModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if ((widget!.coverPhoto != null) &&
          ((widget!.otherPhotos != null && (widget!.otherPhotos)!.isNotEmpty) ==
              false)) {
        _model.addToNewsPhotos(widget!.coverPhoto!);
        safeSetState(() {});
      }
      if (widget!.otherPhotos != null && (widget!.otherPhotos)!.isNotEmpty) {
        _model.newsPhotos =
            widget!.otherPhotos!.toList().cast<PhotoTypeStruct>();
        safeSetState(() {});
        _model.addToNewsPhotos(widget!.coverPhoto!);
        safeSetState(() {});
      }
      _model.newsPhotoUpdated = true;
      safeSetState(() {});
      _model.likes = FFAppState()
          .news
          .where((e) => e.id == widget!.newsId)
          .toList()
          .firstOrNull!
          .likes
          .toList()
          .cast<String>();
      safeSetState(() {});
      _model.views = FFAppState()
          .news
          .where((e) => e.id == widget!.newsId)
          .toList()
          .firstOrNull!
          .viewers
          .toList()
          .cast<String>();
      safeSetState(() {});
      if (!(_model.views
          .where((e) => e == FFAppState().authUser.id)
          .toList()
          .isNotEmpty)) {
        _model.addToViews(FFAppState().authUser.id);
        safeSetState(() {});
        await NewsTable().update(
          data: {
            'viewers': _model.views,
          },
          matchingRows: (rows) => rows.eqOrNull(
            'id',
            widget!.newsId,
          ),
        );
        _model.updateNewsViewers = await NewsCall.call();

        FFAppState().news = ((_model.updateNewsViewers?.jsonBody ?? '')
                .toList()
                .map<NewsStruct?>(NewsStruct.maybeFromMap)
                .toList() as Iterable<NewsStruct?>)
            .withoutNulls
            .toList()
            .cast<NewsStruct>();
        safeSetState(() {});
      }
      _model.newsComment = await NewsCommentsCall.call();

      FFAppState().newsComments = ((_model.newsComment?.jsonBody ?? '')
              .toList()
              .map<NewsCommentsStruct?>(NewsCommentsStruct.maybeFromMap)
              .toList() as Iterable<NewsCommentsStruct?>)
          .withoutNulls
          .toList()
          .cast<NewsCommentsStruct>();
      safeSetState(() {});
      _model.newsCommentRepplies = await NewsCommentsRepliesCall.call();

      FFAppState().newsCommentReply =
          ((_model.newsCommentRepplies?.jsonBody ?? '')
                  .toList()
                  .map<NewsCommentsRepliesStruct?>(
                      NewsCommentsRepliesStruct.maybeFromMap)
                  .toList() as Iterable<NewsCommentsRepliesStruct?>)
              .withoutNulls
              .toList()
              .cast<NewsCommentsRepliesStruct>();
      safeSetState(() {});
    });

    animationsMap.addAll({
      'textOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          FadeEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
          MoveEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: Offset(-10.0, 0.0),
            end: Offset(0.0, 0.0),
          ),
        ],
      ),
      'columnOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          FadeEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
          MoveEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: Offset(0.0, 80.0),
            end: Offset(0.0, 0.0),
          ),
        ],
      ),
      'containerOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          FadeEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
          MoveEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: Offset(0.0, 90.0),
            end: Offset(0.0, 0.0),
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
        body: SafeArea(
          top: true,
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _model.scrollableContentScrollController,
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(12, 0, 12, 16),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                FlutterFlowIconButton(
                                  borderColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  borderRadius: 20,
                                  borderWidth: 1,
                                  buttonSize: 40,
                                  fillColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  icon: Icon(
                                    Icons.chevron_left,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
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
                                EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                            child: Container(
                              decoration: BoxDecoration(),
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
                                        color: FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .secondary,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(3),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.network(
                                            valueOrDefault<String>(
                                              widget!.authorProfilePicture,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Text(
                                                  widget!.authorName!,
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
                                                                .primaryText,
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
                                            Row(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                if (widget!.isSeniorPastor ==
                                                    true)
                                                  Icon(
                                                    Icons.verified_user,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                                    size: 13,
                                                  ),
                                                if (widget!.verified == true)
                                                  Icon(
                                                    Icons.verified_sharp,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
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
                                                width: double.infinity,
                                                height: 17,
                                                decoration: BoxDecoration(),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Builder(
                                                        builder: (context) {
                                                          final senderRoles =
                                                              widget!.roles
                                                                      ?.toList() ??
                                                                  [];
                                                          if (senderRoles
                                                              .isEmpty) {
                                                            return EmptRolesWidget();
                                                          }

                                                          return ListView
                                                              .separated(
                                                            padding:
                                                                EdgeInsets.zero,
                                                            scrollDirection:
                                                                Axis.horizontal,
                                                            itemCount:
                                                                senderRoles
                                                                    .length,
                                                            separatorBuilder:
                                                                (_, __) =>
                                                                    SizedBox(
                                                                        width:
                                                                            5),
                                                            itemBuilder: (context,
                                                                senderRolesIndex) {
                                                              final senderRolesItem =
                                                                  senderRoles[
                                                                      senderRolesIndex];
                                                              return Container(
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4),
                                                                  border: Border
                                                                      .all(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .lebelText,
                                                                  ),
                                                                ),
                                                                child: Padding(
                                                                  padding: EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          4,
                                                                          0,
                                                                          4,
                                                                          0),
                                                                  child: Text(
                                                                    senderRolesItem,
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
                                                                              13,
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
                                                              );
                                                            },
                                                            controller: _model
                                                                .listViewController1,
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
                                      ].divide(SizedBox(height: 7)),
                                    ),
                                  ),
                                  Text(
                                    dateTimeFormat(
                                      "relative",
                                      functions.textTodate(widget!.createdAt),
                                      locale: FFLocalizations.of(context)
                                              .languageShortCode ??
                                          FFLocalizations.of(context)
                                              .languageCode,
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
                          ),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                if (_model.newsPhotoUpdated == true) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      if ((_model.newsPhotos.isNotEmpty) ==
                                          true)
                                        Expanded(
                                          child: Builder(
                                            builder: (context) {
                                              final newsPhoto =
                                                  _model.newsPhotos.toList();

                                              return Container(
                                                height: 365,
                                                child: Stack(
                                                  children: [
                                                    PageView.builder(
                                                      controller: _model
                                                              .pageViewController ??=
                                                          PageController(
                                                              initialPage: max(
                                                                  0,
                                                                  min(
                                                                      valueOrDefault<
                                                                          int>(
                                                                        functions.differenceOfTwoInts(
                                                                            _model.newsPhotos.length,
                                                                            1),
                                                                        0,
                                                                      ),
                                                                      newsPhoto
                                                                              .length -
                                                                          1))),
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      itemCount:
                                                          newsPhoto.length,
                                                      itemBuilder: (context,
                                                          newsPhotoIndex) {
                                                        final newsPhotoItem =
                                                            newsPhoto[
                                                                newsPhotoIndex];
                                                        return Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Expanded(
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
                                                                  await Navigator
                                                                      .push(
                                                                    context,
                                                                    PageTransition(
                                                                      type: PageTransitionType
                                                                          .fade,
                                                                      child:
                                                                          FlutterFlowExpandedImageView(
                                                                        image:
                                                                            OctoImage(
                                                                          placeholderBuilder:
                                                                              (_) {
                                                                            final blurHash =
                                                                                newsPhotoItem.bashString;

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
                                                                          image:
                                                                              NetworkImage(
                                                                            newsPhotoItem.imageUrl,
                                                                          ),
                                                                          fit: BoxFit
                                                                              .contain,
                                                                        ),
                                                                        allowRotation:
                                                                            false,
                                                                        tag: newsPhotoItem
                                                                            .imageUrl,
                                                                        useHeroAnimation:
                                                                            true,
                                                                      ),
                                                                    ),
                                                                  );
                                                                },
                                                                child: Hero(
                                                                  tag: newsPhotoItem
                                                                      .imageUrl,
                                                                  transitionOnUserGestures:
                                                                      true,
                                                                  child:
                                                                      ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .only(),
                                                                    child:
                                                                        OctoImage(
                                                                      placeholderBuilder:
                                                                          (_) {
                                                                        final blurHash =
                                                                            newsPhotoItem.bashString;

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
                                                                        newsPhotoItem
                                                                            .imageUrl,
                                                                      ),
                                                                      width: double
                                                                          .infinity,
                                                                      height:
                                                                          300,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    ),
                                                    Align(
                                                      alignment:
                                                          AlignmentDirectional(
                                                              0, 1),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(0, 0,
                                                                    0, 16),
                                                        child: smooth_page_indicator
                                                            .SmoothPageIndicator(
                                                          controller: _model
                                                                  .pageViewController ??=
                                                              PageController(
                                                                  initialPage: max(
                                                                      0,
                                                                      min(
                                                                          valueOrDefault<int>(
                                                                            functions.differenceOfTwoInts(_model.newsPhotos.length,
                                                                                1),
                                                                            0,
                                                                          ),
                                                                          newsPhoto.length - 1))),
                                                          count:
                                                              newsPhoto.length,
                                                          axisDirection:
                                                              Axis.horizontal,
                                                          onDotClicked:
                                                              (i) async {
                                                            await _model
                                                                .pageViewController!
                                                                .animateToPage(
                                                              i,
                                                              duration: Duration(
                                                                  milliseconds:
                                                                      500),
                                                              curve:
                                                                  Curves.ease,
                                                            );
                                                            safeSetState(() {});
                                                          },
                                                          effect:
                                                              smooth_page_indicator
                                                                  .SlideEffect(
                                                            spacing: 8,
                                                            radius: 8,
                                                            dotWidth: 8,
                                                            dotHeight: 8,
                                                            dotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .accent1,
                                                            activeDotColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .accent1,
                                                            paintStyle:
                                                                PaintingStyle
                                                                    .stroke,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  );
                                } else {
                                  return Visibility(
                                    visible: _model.newsPhotoUpdated == false,
                                    child: wrapWithModel(
                                      model: _model.newsPageViewModel,
                                      updateCallback: () => safeSetState(() {}),
                                      child: NewsPageViewWidget(),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0, 4, 0, 4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(0, 0, 4, 0),
                                              child: Icon(
                                                Icons.remove_red_eye,
                                                color: Color(0xFF606A85),
                                                size: 22,
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(0, 0, 16, 0),
                                              child: Text(
                                                valueOrDefault<String>(
                                                  formatNumber(
                                                    _model.views.length,
                                                    formatType:
                                                        FormatType.compact,
                                                  ),
                                                  '0',
                                                ),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .override(
                                                          font: GoogleFonts
                                                              .plusJakartaSans(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontStyle,
                                                          ),
                                                          color:
                                                              Color(0xFF606A85),
                                                          fontSize: 14,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                        ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(16, 16, 0, 8),
                            child: Text(
                              widget!.title!,
                              style: FlutterFlowTheme.of(context)
                                  .headlineMedium
                                  .override(
                                    font: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .headlineMedium
                                          .fontStyle,
                                    ),
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    fontSize: 18,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .headlineMedium
                                        .fontStyle,
                                  ),
                            ).animateOnPageLoad(
                                animationsMap['textOnPageLoadAnimation']!),
                          ),
                          Padding(
                            padding:
                                EdgeInsetsDirectional.fromSTEB(14, 0, 14, 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: custom_widgets.CustomReadMoreText(
                                    width: double.infinity,
                                    height: 100,
                                    text: widget!.description,
                                    trimLines: 5,
                                    clickableTextColor:
                                        FlutterFlowTheme.of(context).primary,
                                    trimCollapsedText: 'Read more',
                                    trimExpandedText: 'show less',
                                    fontSize: 14.0,
                                    textColor:
                                        FlutterFlowTheme.of(context).offblack,
                                    fontWeightValue: 400.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                            ),
                            child: Padding(
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(0, 0, 12, 0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        16, 8, 16, 0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Text(
                                          FFLocalizations.of(context).getText(
                                            '7h3xbrpl' /* Comments */,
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
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .lebelText,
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
                                        Text(
                                          valueOrDefault<String>(
                                            formatNumber(
                                              FFAppState()
                                                  .newsComments
                                                  .where((e) =>
                                                      e.newsId ==
                                                      widget!.newsId)
                                                  .toList()
                                                  .length,
                                              formatType: FormatType.compact,
                                            ),
                                            '0',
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
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .lebelText,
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
                                      ].divide(SizedBox(width: 5)),
                                    ),
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final newsComments = FFAppState()
                                          .newsComments
                                          .where(
                                              (e) => e.newsId == widget!.newsId)
                                          .toList();

                                      return ListView.separated(
                                        padding: EdgeInsets.fromLTRB(
                                          0,
                                          12,
                                          0,
                                          100,
                                        ),
                                        shrinkWrap: true,
                                        scrollDirection: Axis.vertical,
                                        itemCount: newsComments.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(height: 12),
                                        itemBuilder:
                                            (context, newsCommentsIndex) {
                                          final newsCommentsItem =
                                              newsComments[newsCommentsIndex];
                                          return Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    16, 0, 0, 0),
                                            child: Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(40),
                                                        child: Image.network(
                                                          valueOrDefault<
                                                              String>(
                                                            FFAppState()
                                                                .users
                                                                .where((e) =>
                                                                    e.id ==
                                                                    newsCommentsItem
                                                                        .userId)
                                                                .toList()
                                                                .firstOrNull
                                                                ?.visitorId,
                                                            'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                          ),
                                                          width: 40,
                                                          height: 40,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsetsDirectional
                                                                  .fromSTEB(12,
                                                                      0, 0, 0),
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Text(
                                                                    FFAppState()
                                                                        .users
                                                                        .where((e) =>
                                                                            e.id ==
                                                                            newsCommentsItem.userId)
                                                                        .toList()
                                                                        .firstOrNull!
                                                                        .previousChurchId
                                                                        .toString(),
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyLarge
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.plusJakartaSans(
                                                                            fontWeight:
                                                                                FontWeight.w500,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyLarge.fontStyle,
                                                                          ),
                                                                          color:
                                                                              FlutterFlowTheme.of(context).offblack,
                                                                          fontSize:
                                                                              16,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight.w500,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyLarge
                                                                              .fontStyle,
                                                                        ),
                                                                  ),
                                                                  if (FFAppState()
                                                                          .users
                                                                          .where((e) =>
                                                                              e.id ==
                                                                              newsCommentsItem.userId)
                                                                          .toList()
                                                                          .firstOrNull
                                                                          ?.isSeniorPastor ==
                                                                      true)
                                                                    Icon(
                                                                      Icons
                                                                          .verified_user,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .primary,
                                                                      size: 13,
                                                                    ),
                                                                  if (FFAppState()
                                                                          .users
                                                                          .where((e) =>
                                                                              e.id ==
                                                                              newsCommentsItem.userId)
                                                                          .toList()
                                                                          .firstOrNull
                                                                          ?.isVerified ==
                                                                      true)
                                                                    Icon(
                                                                      Icons
                                                                          .verified,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .primary,
                                                                      size: 13,
                                                                    ),
                                                                ],
                                                              ),
                                                              Text(
                                                                dateTimeFormat(
                                                                  "relative",
                                                                  functions.txtToTimestampp(
                                                                      newsCommentsItem
                                                                          .createdAt),
                                                                  locale: FFLocalizations.of(
                                                                          context)
                                                                      .languageCode,
                                                                ),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .plusJakartaSans(
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelSmall
                                                                            .fontStyle,
                                                                      ),
                                                                      color: Color(
                                                                          0xFF57636C),
                                                                      fontSize:
                                                                          12,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelSmall
                                                                          .fontStyle,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      if ((newsCommentsItem
                                                                  .userId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .id) ||
                                                          (FFAppState()
                                                                  .authUser
                                                                  .isSeniorPastor ==
                                                              true))
                                                        Padding(
                                                          padding:
                                                              EdgeInsetsDirectional
                                                                  .fromSTEB(0,
                                                                      0, 8, 0),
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
                                                            onTap: () async {
                                                              var confirmDialogResponse =
                                                                  await showDialog<
                                                                          bool>(
                                                                        context:
                                                                            context,
                                                                        builder:
                                                                            (alertDialogContext) {
                                                                          return AlertDialog(
                                                                            title:
                                                                                Text('Deleting comment'),
                                                                            content:
                                                                                Text('This will also delete associated replies'),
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
                                                                await NewsCommentsTable()
                                                                    .delete(
                                                                  matchingRows:
                                                                      (rows) =>
                                                                          rows.eqOrNull(
                                                                    'id',
                                                                    newsCommentsItem
                                                                        .id,
                                                                  ),
                                                                );
                                                                _model.updatedNewscomments =
                                                                    await NewsCommentsCall
                                                                        .call();

                                                                FFAppState()
                                                                    .newsComments = ((_model.updatedNewscomments?.jsonBody ??
                                                                            '')
                                                                        .toList()
                                                                        .map<NewsCommentsStruct?>(
                                                                            NewsCommentsStruct.maybeFromMap)
                                                                        .toList() as Iterable<NewsCommentsStruct?>)
                                                                    .withoutNulls
                                                                    .toList()
                                                                    .cast<NewsCommentsStruct>();
                                                                safeSetState(
                                                                    () {});
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content:
                                                                        Text(
                                                                      'Comment deleted',
                                                                      style:
                                                                          TextStyle(
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .success,
                                                                      ),
                                                                    ),
                                                                    duration: Duration(
                                                                        milliseconds:
                                                                            4000),
                                                                    backgroundColor:
                                                                        FlutterFlowTheme.of(context)
                                                                            .primaryBackground,
                                                                  ),
                                                                );
                                                              }

                                                              safeSetState(
                                                                  () {});
                                                            },
                                                            child: Icon(
                                                              Icons
                                                                  .delete_forever,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .offblack,
                                                              size: 20,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                0, 8, 0, 0),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: custom_widgets
                                                              .CustomReadMoreText(
                                                            width:
                                                                double.infinity,
                                                            height: 50,
                                                            text:
                                                                newsCommentsItem
                                                                    .comment,
                                                            trimLines: 2,
                                                            clickableTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .secondary,
                                                            trimCollapsedText:
                                                                FFLocalizations.of(
                                                                        context)
                                                                    .getText(
                                                              'fdzreqjn' /* Read more */,
                                                            ),
                                                            trimExpandedText:
                                                                FFLocalizations.of(
                                                                        context)
                                                                    .getText(
                                                              'j3be7qeb' /* Show less */,
                                                            ),
                                                            fontSize: 14.0,
                                                            textColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .offblack,
                                                            fontWeightValue:
                                                                300.0,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                1, 8, 0, 0),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        InkWell(
                                                          splashColor: Colors
                                                              .transparent,
                                                          focusColor: Colors
                                                              .transparent,
                                                          hoverColor: Colors
                                                              .transparent,
                                                          highlightColor: Colors
                                                              .transparent,
                                                          onTap: () async {
                                                            await showModalBottomSheet(
                                                              isScrollControlled:
                                                                  true,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              useSafeArea: true,
                                                              context: context,
                                                              builder:
                                                                  (context) {
                                                                return GestureDetector(
                                                                  onTap: () {
                                                                    FocusScope.of(
                                                                            context)
                                                                        .unfocus();
                                                                    FocusManager
                                                                        .instance
                                                                        .primaryFocus
                                                                        ?.unfocus();
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: MediaQuery
                                                                        .viewInsetsOf(
                                                                            context),
                                                                    child:
                                                                        TextInputFieldWidget(
                                                                      newsID: 0,
                                                                      isAddingNewsComment:
                                                                          false,
                                                                      isAddingNewsCommentReply:
                                                                          true,
                                                                      commentId:
                                                                          newsCommentsItem
                                                                              .id,
                                                                      isAddingLivestreamComment:
                                                                          false,
                                                                      sendNewsComment:
                                                                          (newsId,
                                                                              comment) async {},
                                                                      sendNewsCommentReplies: (newsID,
                                                                          commentID,
                                                                          reply) async {
                                                                        _model.addCommentReply =
                                                                            await NewsCommentsRepliesTable().insert({
                                                                          'news_id':
                                                                              newsID,
                                                                          'user_id': FFAppState()
                                                                              .authUser
                                                                              .id,
                                                                          'reply':
                                                                              reply,
                                                                          'comment_id':
                                                                              commentID,
                                                                        });
                                                                        _model.retrieveAddedCommentReply =
                                                                            await NewsCommentsRepliesCall.call();

                                                                        FFAppState()
                                                                            .newsCommentReply = ((_model.retrieveAddedCommentReply?.jsonBody ?? '').toList().map<NewsCommentsRepliesStruct?>(NewsCommentsRepliesStruct.maybeFromMap).toList()
                                                                                as Iterable<NewsCommentsRepliesStruct?>)
                                                                            .withoutNulls
                                                                            .toList()
                                                                            .cast<NewsCommentsRepliesStruct>();
                                                                        safeSetState(
                                                                            () {});
                                                                        Navigator.pop(
                                                                            context);
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          SnackBar(
                                                                            content:
                                                                                Text(
                                                                              'Comment added',
                                                                              style: TextStyle(
                                                                                color: FlutterFlowTheme.of(context).success,
                                                                              ),
                                                                            ),
                                                                            duration:
                                                                                Duration(milliseconds: 4000),
                                                                            backgroundColor:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                          ),
                                                                        );
                                                                      },
                                                                      sendLiveStreamComments:
                                                                          (streamId,
                                                                              comment) async {},
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ).then((value) =>
                                                                safeSetState(
                                                                    () {}));

                                                            safeSetState(() {});
                                                          },
                                                          child: Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              'cbh2goi3' /* Reply */,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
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
                                                                      .primary,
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
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if ((FFAppState()
                                                          .newsCommentReply
                                                          .where((e) =>
                                                              (e.newsId ==
                                                                  widget!
                                                                      .newsId) &&
                                                              (e.commentId ==
                                                                  newsCommentsItem
                                                                      .id))
                                                          .toList()
                                                          .isNotEmpty) &&
                                                      (FFAppState()
                                                              .newsCommentReply
                                                              .where((e) =>
                                                                  (e.newsId ==
                                                                      widget!
                                                                          .newsId) &&
                                                                  (e.commentId ==
                                                                      newsCommentsItem
                                                                          .id))
                                                              .toList()
                                                              .length !=
                                                          1) &&
                                                      (newsCommentsItem.id !=
                                                          _model
                                                              .viewAllReplies))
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
                                                        _model.viewAllReplies =
                                                            newsCommentsItem.id;
                                                        safeSetState(() {});
                                                      },
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              '9mb3eey8' /* View */,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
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
                                                                      .paleOffBlack,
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
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        4,
                                                                        0,
                                                                        0,
                                                                        0),
                                                            child: Text(
                                                              valueOrDefault<
                                                                  String>(
                                                                functions
                                                                    .differenceOfTwoInts(
                                                                        valueOrDefault<
                                                                            int>(
                                                                          FFAppState()
                                                                              .newsCommentReply
                                                                              .where((e) => (e.newsId == widget!.newsId) && (e.commentId == newsCommentsItem.id))
                                                                              .toList()
                                                                              .length,
                                                                          0,
                                                                        ),
                                                                        1)
                                                                    .toString(),
                                                                '0',
                                                              ),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    font: GoogleFonts
                                                                        .plusJakartaSans(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .offblack,
                                                                    fontSize:
                                                                        14,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontStyle,
                                                                  ),
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        0,
                                                                        0,
                                                                        0),
                                                            child: Text(
                                                              FFLocalizations.of(
                                                                      context)
                                                                  .getText(
                                                                'semwsfln' /* more replies */,
                                                              ),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    font: GoogleFonts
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
                                                                        .paleOffBlack,
                                                                    fontSize:
                                                                        16,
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
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  40, 0, 0, 0),
                                                      child: Builder(
                                                        builder: (context) {
                                                          final commentReplies = FFAppState()
                                                              .newsCommentReply
                                                              .where((e) =>
                                                                  (e.newsId ==
                                                                      widget!
                                                                          .newsId) &&
                                                                  (e.commentId ==
                                                                      newsCommentsItem
                                                                          .id))
                                                              .toList();

                                                          return ListView
                                                              .separated(
                                                            padding: EdgeInsets
                                                                .fromLTRB(
                                                              0,
                                                              12,
                                                              0,
                                                              0,
                                                            ),
                                                            shrinkWrap: true,
                                                            scrollDirection:
                                                                Axis.vertical,
                                                            itemCount:
                                                                commentReplies
                                                                    .length,
                                                            separatorBuilder:
                                                                (_, __) =>
                                                                    SizedBox(
                                                                        height:
                                                                            12),
                                                            itemBuilder: (context,
                                                                commentRepliesIndex) {
                                                              final commentRepliesItem =
                                                                  commentReplies[
                                                                      commentRepliesIndex];
                                                              return Visibility(
                                                                visible: (commentRepliesIndex ==
                                                                        _model
                                                                            .showFirsReply) ||
                                                                    (commentRepliesItem
                                                                            .commentId ==
                                                                        _model
                                                                            .viewAllReplies),
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          ClipRRect(
                                                                            borderRadius:
                                                                                BorderRadius.circular(40),
                                                                            child:
                                                                                Image.network(
                                                                              valueOrDefault<String>(
                                                                                FFAppState().users.where((e) => e.id == commentRepliesItem.userId).toList().firstOrNull?.visitorId,
                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                              ),
                                                                              width: 40,
                                                                              height: 40,
                                                                              fit: BoxFit.cover,
                                                                            ),
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Column(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
                                                                                  child: Container(
                                                                                    constraints: BoxConstraints(
                                                                                      maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                                                                                    ),
                                                                                    decoration: BoxDecoration(
                                                                                      color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                      borderRadius: BorderRadius.circular(12),
                                                                                    ),
                                                                                    child: Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
                                                                                      child: Column(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                            children: [
                                                                                              Row(
                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                children: [
                                                                                                  Text(
                                                                                                    FFAppState().users.where((e) => e.id == commentRepliesItem.userId).toList().firstOrNull!.previousChurchId.toString(),
                                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                          font: GoogleFonts.plusJakartaSans(
                                                                                                            fontWeight: FontWeight.w500,
                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                          ),
                                                                                                          color: FlutterFlowTheme.of(context).offblack,
                                                                                                          fontSize: 14,
                                                                                                          letterSpacing: 0.0,
                                                                                                          fontWeight: FontWeight.w500,
                                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                        ),
                                                                                                  ),
                                                                                                  if (FFAppState().users.where((e) => e.id == commentRepliesItem.userId).toList().firstOrNull?.isSeniorPastor == true)
                                                                                                    Icon(
                                                                                                      Icons.verified_user,
                                                                                                      color: FlutterFlowTheme.of(context).primary,
                                                                                                      size: 13,
                                                                                                    ),
                                                                                                  if (FFAppState().users.where((e) => e.id == commentRepliesItem.userId).toList().firstOrNull?.visitorBeliefStatus == 'true')
                                                                                                    Icon(
                                                                                                      Icons.verified,
                                                                                                      color: FlutterFlowTheme.of(context).primary,
                                                                                                      size: 13,
                                                                                                    ),
                                                                                                ],
                                                                                              ),
                                                                                              if ((commentRepliesItem.userId == FFAppState().authUser.id) || (FFAppState().authUser.isSeniorPastor == true))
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
                                                                                                              title: Text('Deleting reply'),
                                                                                                              content: Text('This will delete you reply permanently'),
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
                                                                                                      await NewsCommentsRepliesTable().delete(
                                                                                                        matchingRows: (rows) => rows.eqOrNull(
                                                                                                          'id',
                                                                                                          commentRepliesItem.id,
                                                                                                        ),
                                                                                                      );
                                                                                                      _model.updatedCommentReplies = await NewsCommentsRepliesCall.call();

                                                                                                      FFAppState().newsCommentReply = ((_model.updatedCommentReplies?.jsonBody ?? '').toList().map<NewsCommentsRepliesStruct?>(NewsCommentsRepliesStruct.maybeFromMap).toList() as Iterable<NewsCommentsRepliesStruct?>).withoutNulls.toList().cast<NewsCommentsRepliesStruct>();
                                                                                                      safeSetState(() {});
                                                                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                                                                        SnackBar(
                                                                                                          content: Text(
                                                                                                            'Reply, deleted',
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
                                                                                                  child: Icon(
                                                                                                    Icons.delete_forever,
                                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                                    size: 20,
                                                                                                  ),
                                                                                                ),
                                                                                            ],
                                                                                          ),
                                                                                          Padding(
                                                                                            padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
                                                                                            child: Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                Expanded(
                                                                                                  child: custom_widgets.CustomReadMoreText(
                                                                                                    width: double.infinity,
                                                                                                    height: 50,
                                                                                                    text: commentRepliesItem.reply,
                                                                                                    trimLines: 1,
                                                                                                    clickableTextColor: FlutterFlowTheme.of(context).secondary,
                                                                                                    trimCollapsedText: FFLocalizations.of(context).getText(
                                                                                                      'udcde81c' /* Read more */,
                                                                                                    ),
                                                                                                    trimExpandedText: FFLocalizations.of(context).getText(
                                                                                                      '6advdgzu' /* Show less */,
                                                                                                    ),
                                                                                                    fontSize: 14.0,
                                                                                                    textColor: FlutterFlowTheme.of(context).offblack,
                                                                                                    fontWeightValue: 300.0,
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
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(12, 4, 0, 0),
                                                                                  child: Text(
                                                                                    dateTimeFormat(
                                                                                      "relative",
                                                                                      functions.txtToTimestampp(commentRepliesItem.createdAt),
                                                                                      locale: FFLocalizations.of(context).languageCode,
                                                                                    ),
                                                                                    style: FlutterFlowTheme.of(context).labelSmall.override(
                                                                                          font: GoogleFonts.plusJakartaSans(
                                                                                            fontWeight: FontWeight.w500,
                                                                                            fontStyle: FlutterFlowTheme.of(context).labelSmall.fontStyle,
                                                                                          ),
                                                                                          color: Color(0xFF57636C),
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
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              );
                                                            },
                                                            controller: _model
                                                                .listViewController2,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                  if (newsCommentsItem.id ==
                                                      _model.viewAllReplies)
                                                    Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  16, 0, 0, 16),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          InkWell(
                                                            splashColor: Colors
                                                                .transparent,
                                                            focusColor: Colors
                                                                .transparent,
                                                            hoverColor: Colors
                                                                .transparent,
                                                            highlightColor:
                                                                Colors
                                                                    .transparent,
                                                            onTap: () async {
                                                              _model.viewAllReplies =
                                                                  -1;
                                                              safeSetState(
                                                                  () {});
                                                            },
                                                            child: Text(
                                                              FFLocalizations.of(
                                                                      context)
                                                                  .getText(
                                                                '5d8onbl1' /* Hide replies */,
                                                              ),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    font: GoogleFonts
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
                                                                        .paleOffBlack,
                                                                    fontSize:
                                                                        16,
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
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                        controller:
                                            _model.allCommentsScrollController,
                                      );
                                    },
                                  ),
                                ],
                              ).animateOnPageLoad(
                                  animationsMap['columnOnPageLoadAnimation']!),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 78,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    alignment: AlignmentDirectional(0, 0),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: InkWell(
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
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                      },
                                      child: Padding(
                                        padding:
                                            MediaQuery.viewInsetsOf(context),
                                        child: TextInputFieldWidget(
                                          newsID: widget!.newsId,
                                          isAddingNewsComment: true,
                                          isAddingNewsCommentReply: false,
                                          isAddingLivestreamComment: false,
                                          sendNewsComment:
                                              (newsId, comment) async {
                                            _model.addComment =
                                                await NewsCommentsTable()
                                                    .insert({
                                              'news_id': newsId,
                                              'user_id':
                                                  FFAppState().authUser.id,
                                              'comment': comment,
                                            });
                                            _model.getSentNewsComment =
                                                await NewsCommentsCall.call();

                                            FFAppState().newsComments = ((_model
                                                                .getSentNewsComment
                                                                ?.jsonBody ??
                                                            '')
                                                        .toList()
                                                        .map<NewsCommentsStruct?>(
                                                            NewsCommentsStruct
                                                                .maybeFromMap)
                                                        .toList()
                                                    as Iterable<
                                                        NewsCommentsStruct?>)
                                                .withoutNulls
                                                .toList()
                                                .cast<NewsCommentsStruct>();
                                            safeSetState(() {});
                                            Navigator.pop(context);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Comment added',
                                                  style: TextStyle(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .success,
                                                  ),
                                                ),
                                                duration: Duration(
                                                    milliseconds: 4000),
                                                backgroundColor:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                              ),
                                            );
                                          },
                                          sendNewsCommentReplies: (newsID,
                                              commentID, reply) async {},
                                          sendLiveStreamComments:
                                              (streamId, comment) async {},
                                        ),
                                      ),
                                    );
                                  },
                                ).then((value) => safeSetState(() {}));

                                safeSetState(() {});
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      FlutterFlowTheme.of(context).offSurface,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  8, 0, 8, 0),
                                          child: Text(
                                            FFLocalizations.of(context).getText(
                                              'aoccx7xc' /* Write comment */,
                                            ),
                                            textAlign: TextAlign.center,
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
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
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
                                  await _model.allCommentsScrollController
                                      ?.animateTo(
                                    0,
                                    duration: Duration(milliseconds: 100),
                                    curve: Curves.ease,
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Icon(
                                      Icons.comment_outlined,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      size: 24,
                                    ),
                                    Text(
                                      valueOrDefault<String>(
                                        formatNumber(
                                          FFAppState()
                                              .newsComments
                                              .where((e) =>
                                                  e.newsId == widget!.newsId)
                                              .toList()
                                              .length,
                                          formatType: FormatType.compact,
                                        ),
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
                                  ].divide(SizedBox(width: 3)),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  if (_model.likes
                                          .contains(FFAppState().authUser.id) ==
                                      false)
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        _model.addToLikes(
                                            FFAppState().authUser.id);
                                        safeSetState(() {});
                                        await NewsTable().update(
                                          data: {
                                            'likes': _model.likes,
                                          },
                                          matchingRows: (rows) => rows.eqOrNull(
                                            'id',
                                            widget!.newsId,
                                          ),
                                        );
                                        _model.getlikeNews =
                                            await NewsCall.call();

                                        FFAppState().news = ((_model.getlikeNews
                                                            ?.jsonBody ??
                                                        '')
                                                    .toList()
                                                    .map<NewsStruct?>(
                                                        NewsStruct.maybeFromMap)
                                                    .toList()
                                                as Iterable<NewsStruct?>)
                                            .withoutNulls
                                            .toList()
                                            .cast<NewsStruct>();
                                        safeSetState(() {});

                                        safeSetState(() {});
                                      },
                                      child: Icon(
                                        Icons.favorite_border_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        size: 24,
                                      ),
                                    ),
                                  if (_model.likes
                                          .contains(FFAppState().authUser.id) ==
                                      true)
                                    InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        _model.removeFromLikes(
                                            FFAppState().authUser.id);
                                        safeSetState(() {});
                                        await NewsTable().update(
                                          data: {
                                            'likes': _model.likes,
                                          },
                                          matchingRows: (rows) => rows.eqOrNull(
                                            'id',
                                            widget!.newsId,
                                          ),
                                        );
                                        _model.getunlikeNews =
                                            await NewsCall.call();

                                        FFAppState().news = ((_model
                                                            .getunlikeNews
                                                            ?.jsonBody ??
                                                        '')
                                                    .toList()
                                                    .map<NewsStruct?>(
                                                        NewsStruct.maybeFromMap)
                                                    .toList()
                                                as Iterable<NewsStruct?>)
                                            .withoutNulls
                                            .toList()
                                            .cast<NewsStruct>();
                                        safeSetState(() {});

                                        safeSetState(() {});
                                      },
                                      child: Icon(
                                        Icons.favorite_rounded,
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        size: 24,
                                      ),
                                    ),
                                  Text(
                                    valueOrDefault<String>(
                                      formatNumber(
                                        _model.likes.length,
                                        formatType: FormatType.compact,
                                      ),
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
                                ].divide(SizedBox(width: 3)),
                              ),
                              Builder(
                                builder: (context) => InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    await Share.share(
                                      'churchflevaklpt://churchflevaklpt.com${GoRouterState.of(context).uri.toString()}',
                                      sharePositionOrigin:
                                          getWidgetBoundingBox(context),
                                    );
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Icon(
                                        Icons.share_outlined,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        size: 24,
                                      ),
                                      Text(
                                        FFLocalizations.of(context).getText(
                                          'esime23y' /* 123 */,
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
                                    ].divide(SizedBox(width: 3)),
                                  ),
                                ),
                              ),
                            ].divide(SizedBox(width: 12)),
                          ),
                        ].divide(SizedBox(width: 18)),
                      ),
                    ),
                  ).animateOnPageLoad(
                      animationsMap['containerOnPageLoadAnimation']!),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
