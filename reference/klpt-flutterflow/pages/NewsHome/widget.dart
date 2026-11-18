import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_button_tabbar.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/news/shimmer_broadcasted_news/shimmer_broadcasted_news_widget.dart';
import '/news/shimmer_local_church_news/shimmer_local_church_news_widget.dart';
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

import 'news_home_model.dart';
export 'news_home_model.dart';

class NewsHomeWidget extends StatefulWidget {
  const NewsHomeWidget({super.key});

  static String routeName = 'NewsHome';
  static String routePath = 'newsHome';

  @override
  State<NewsHomeWidget> createState() => _NewsHomeWidgetState();
}

class _NewsHomeWidgetState extends State<NewsHomeWidget>
    with TickerProviderStateMixin {
  late NewsHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NewsHomeModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        Future(() async {
          _model.getNews = await NewsCall.call();

          FFAppState().news = ((_model.getNews?.jsonBody ?? '')
                  .toList()
                  .map<NewsStruct?>(NewsStruct.maybeFromMap)
                  .toList() as Iterable<NewsStruct?>)
              .withoutNulls
              .toList()
              .cast<NewsStruct>();
          safeSetState(() {});
        }),
        Future(() async {
          _model.newsComments = await NewsCommentsCall.call();

          FFAppState().newsComments = ((_model.newsComments?.jsonBody ?? '')
                  .toList()
                  .map<NewsCommentsStruct?>(NewsCommentsStruct.maybeFromMap)
                  .toList() as Iterable<NewsCommentsStruct?>)
              .withoutNulls
              .toList()
              .cast<NewsCommentsStruct>();
          safeSetState(() {});
        }),
        Future(() async {
          _model.commentReplies = await NewsCommentsRepliesCall.call();

          FFAppState().newsCommentReply =
              ((_model.commentReplies?.jsonBody ?? '')
                      .toList()
                      .map<NewsCommentsRepliesStruct?>(
                          NewsCommentsRepliesStruct.maybeFromMap)
                      .toList() as Iterable<NewsCommentsRepliesStruct?>)
                  .withoutNulls
                  .toList()
                  .cast<NewsCommentsRepliesStruct>();
          safeSetState(() {});
        }),
        Future(() async {
          _model.getviewers = await NewsViewersTable().queryRows(
            queryFn: (q) => q,
          );
        }),
      ]);
      _model.isLoading = true;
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
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            context.pushNamed(CreateNewsWidget.routeName);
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
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: Image.network(
                          'https://images.unsplash.com/photo-1512314889357-e157c22f938d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHNlYXJjaHwxfHxpbmZvcm1hdGlvbnxlbnwwfHx8fDE3MjQyMjc0MjN8MA&ixlib=rb-4.0.3&q=80&w=1080',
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
                                EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  FFLocalizations.of(context).getText(
                                    'bepuu84u' /* NEWS */,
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
                                              'zw4letbl' /* Search all ... */,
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
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
                                                width: 2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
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
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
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
                            FlutterFlowTheme.of(context).paleOffBlack,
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
                              'ukdrvh1k' /*    Local Church News      */,
                            ),
                          ),
                          Tab(
                            text: FFLocalizations.of(context).getText(
                              '2ljrk6e7' /*   BroadCasted News   */,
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
                          KeepAliveWidgetWrapper(
                            builder: (context) => Padding(
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        if (FFAppState()
                                            .news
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
                                              final newsList = FFAppState()
                                                  .news
                                                  .where((e) =>
                                                      (e.visibility == 1) &&
                                                      (e.churchId ==
                                                          FFAppState()
                                                              .authUser
                                                              .currentChurchId))
                                                  .toList();
                                              if (newsList.isEmpty) {
                                                return EmptyStateDynamicWidget(
                                                  icon: Icon(
                                                    Icons.notifications_none,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .offblack,
                                                    size: 45,
                                                  ),
                                                  title: FFLocalizations.of(
                                                          context)
                                                      .getText(
                                                    '4p2retsb' /* No local church news shared */,
                                                  ),
                                                  body:
                                                      'It seems there are no local church news shared, once shared will appear here',
                                                );
                                              }

                                              return ListView.separated(
                                                padding: EdgeInsets.fromLTRB(
                                                  0,
                                                  0,
                                                  0,
                                                  44,
                                                ),
                                                shrinkWrap: true,
                                                scrollDirection: Axis.vertical,
                                                itemCount: newsList.length,
                                                separatorBuilder: (_, __) =>
                                                    SizedBox(height: 14),
                                                itemBuilder:
                                                    (context, newsListIndex) {
                                                  final newsListItem =
                                                      newsList[newsListIndex];
                                                  return Visibility(
                                                    visible:
                                                        functions.searchItems(
                                                            newsListItem.title,
                                                            _model
                                                                .textController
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
                                                          NewsOpenedWidget
                                                              .routeName,
                                                          queryParameters: {
                                                            'newsId':
                                                                serializeParam(
                                                              newsListItem.id,
                                                              ParamType.int,
                                                            ),
                                                            'authorName':
                                                                serializeParam(
                                                              newsListItem
                                                                  .username,
                                                              ParamType.String,
                                                            ),
                                                            'authorProfilePicture':
                                                                serializeParam(
                                                              newsListItem
                                                                  .profileImage,
                                                              ParamType.String,
                                                            ),
                                                            'verified':
                                                                serializeParam(
                                                              newsListItem
                                                                  .verified,
                                                              ParamType.bool,
                                                            ),
                                                            'isSeniorPastor':
                                                                serializeParam(
                                                              newsListItem
                                                                  .isSeniorPastor,
                                                              ParamType.bool,
                                                            ),
                                                            'createdAt':
                                                                serializeParam(
                                                              newsListItem
                                                                  .createdAt,
                                                              ParamType.String,
                                                            ),
                                                            'title':
                                                                serializeParam(
                                                              newsListItem
                                                                  .title,
                                                              ParamType.String,
                                                            ),
                                                            'description':
                                                                serializeParam(
                                                              newsListItem
                                                                  .description,
                                                              ParamType.String,
                                                            ),
                                                            'coverPhoto':
                                                                serializeParam(
                                                              newsListItem
                                                                  .coverPhoto,
                                                              ParamType
                                                                  .DataStruct,
                                                            ),
                                                            'otherPhotos':
                                                                serializeParam(
                                                              newsListItem
                                                                  .otherPhotos,
                                                              ParamType
                                                                  .DataStruct,
                                                              isList: true,
                                                            ),
                                                            'roles':
                                                                serializeParam(
                                                              newsListItem
                                                                  .roles,
                                                              ParamType.String,
                                                              isList: true,
                                                            ),
                                                            'viewers':
                                                                serializeParam(
                                                              newsListItem
                                                                  .viewers
                                                                  .length,
                                                              ParamType.int,
                                                            ),
                                                          }.withoutNulls,
                                                        );
                                                      },
                                                      child: Material(
                                                        color:
                                                            Colors.transparent,
                                                        elevation: 2,
                                                        shape:
                                                            RoundedRectangleBorder(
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
                                                        ),
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .only(
                                                              topLeft: Radius
                                                                  .circular(8),
                                                              topRight: Radius
                                                                  .circular(8),
                                                              bottomLeft: Radius
                                                                  .circular(8),
                                                              bottomRight:
                                                                  Radius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              if (newsListItem
                                                                          .coverPhoto
                                                                          .imageUrl !=
                                                                      null &&
                                                                  newsListItem
                                                                          .coverPhoto
                                                                          .imageUrl !=
                                                                      '')
                                                                Hero(
                                                                  tag: newsListItem
                                                                      .coverPhoto
                                                                      .imageUrl,
                                                                  transitionOnUserGestures:
                                                                      true,
                                                                  child:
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
                                                                        final blurHash = newsListItem
                                                                            .coverPhoto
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
                                                                        newsListItem
                                                                            .coverPhoto
                                                                            .imageUrl,
                                                                      ),
                                                                      width:
                                                                          150,
                                                                      height:
                                                                          161,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child:
                                                                    Container(
                                                                  width: 100,
                                                                  height: 160,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryBackground,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(8),
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding: EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            8,
                                                                            8,
                                                                            8,
                                                                            8),
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children:
                                                                          [
                                                                        Expanded(
                                                                          child:
                                                                              Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: Text(
                                                                                      newsListItem.title,
                                                                                      maxLines: 4,
                                                                                      style: FlutterFlowTheme.of(context).bodyLarge.override(
                                                                                            font: GoogleFonts.plusJakartaSans(
                                                                                              fontWeight: FontWeight.w600,
                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyLarge.fontStyle,
                                                                                            ),
                                                                                            color: FlutterFlowTheme.of(context).primaryText,
                                                                                            fontSize: 15,
                                                                                            letterSpacing: 0.0,
                                                                                            fontWeight: FontWeight.w600,
                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyLarge.fontStyle,
                                                                                          ),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              Padding(
                                                                                padding: EdgeInsetsDirectional.fromSTEB(0, 4, 8, 4),
                                                                                child: Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  children: [
                                                                                    Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 4, 0),
                                                                                          child: Icon(
                                                                                            Icons.chat_bubble_outline_rounded,
                                                                                            color: Color(0xFF606A85),
                                                                                            size: 16,
                                                                                          ),
                                                                                        ),
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 16, 0),
                                                                                          child: Text(
                                                                                            valueOrDefault<String>(
                                                                                              formatNumber(
                                                                                                FFAppState().newsComments.where((e) => e.newsId == newsListItem.id).toList().length,
                                                                                                formatType: FormatType.compact,
                                                                                              ),
                                                                                              '0',
                                                                                            ),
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
                                                                                    Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 4, 0),
                                                                                          child: Icon(
                                                                                            Icons.remove_red_eye,
                                                                                            color: Color(0xFF606A85),
                                                                                            size: 16,
                                                                                          ),
                                                                                        ),
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 16, 0),
                                                                                          child: Text(
                                                                                            valueOrDefault<String>(
                                                                                              formatNumber(
                                                                                                newsListItem.viewers.length,
                                                                                                formatType: FormatType.compact,
                                                                                              ),
                                                                                              '0',
                                                                                            ),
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
                                                                                    Text(
                                                                                      dateTimeFormat(
                                                                                        "relative",
                                                                                        functions.txtToTimestampp(newsListItem.createdAt),
                                                                                        locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                      ),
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
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children:
                                                                              [
                                                                            Container(
                                                                              width: 25,
                                                                              height: 25,
                                                                              clipBehavior: Clip.antiAlias,
                                                                              decoration: BoxDecoration(
                                                                                shape: BoxShape.circle,
                                                                              ),
                                                                              child: Image.network(
                                                                                valueOrDefault<String>(
                                                                                  newsListItem.profileImage,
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
                                                                                              newsListItem.username,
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
                                                                                  if (newsListItem.isSeniorPastor == true)
                                                                                    Icon(
                                                                                      Icons.verified_user,
                                                                                      color: FlutterFlowTheme.of(context).primary,
                                                                                      size: 11,
                                                                                    ),
                                                                                  if (newsListItem.verified == true)
                                                                                    Icon(
                                                                                      Icons.verified_sharp,
                                                                                      color: FlutterFlowTheme.of(context).primary,
                                                                                      size: 11,
                                                                                    ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                            if (newsListItem.userId ==
                                                                                FFAppState().authUser.id)
                                                                              Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Row(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      if ((FFAppState().authUser.isSeniorPastor == true) || (functions.checkIfNumberExist(54, FFAppState().userActionsId.toList()) == true) || (newsListItem.userId == FFAppState().authUser.id))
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
                                                                                                      title: Text('Deleting news...'),
                                                                                                      content: Text('Are you sure you want to delete this post?'),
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
                                                                                              await NewsTable().delete(
                                                                                                matchingRows: (rows) => rows.eqOrNull(
                                                                                                  'id',
                                                                                                  newsListItem.id,
                                                                                                ),
                                                                                              );
                                                                                              _model.updatedNews = await NewsCall.call();

                                                                                              FFAppState().news = ((_model.updatedNews?.jsonBody ?? '').toList().map<NewsStruct?>(NewsStruct.maybeFromMap).toList() as Iterable<NewsStruct?>).withoutNulls.toList().cast<NewsStruct>();
                                                                                              safeSetState(() {});
                                                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                                                SnackBar(
                                                                                                  content: Text(
                                                                                                    'News deleted',
                                                                                                    style: TextStyle(
                                                                                                      color: FlutterFlowTheme.of(context).accent1,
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
                                                                                                size: 20,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      if ((FFAppState().authUser.isSeniorPastor == true) || (functions.checkIfNumberExist(53, FFAppState().userActionsId.toList()) == true) || (newsListItem.userId == FFAppState().authUser.id))
                                                                                        InkWell(
                                                                                          splashColor: Colors.transparent,
                                                                                          focusColor: Colors.transparent,
                                                                                          hoverColor: Colors.transparent,
                                                                                          highlightColor: Colors.transparent,
                                                                                          onTap: () async {
                                                                                            context.pushNamed(
                                                                                              EditNewsWidget.routeName,
                                                                                              queryParameters: {
                                                                                                'visibility': serializeParam(
                                                                                                  newsListItem.visibility,
                                                                                                  ParamType.int,
                                                                                                ),
                                                                                                'title': serializeParam(
                                                                                                  newsListItem.title,
                                                                                                  ParamType.String,
                                                                                                ),
                                                                                                'description': serializeParam(
                                                                                                  newsListItem.description,
                                                                                                  ParamType.String,
                                                                                                ),
                                                                                                'coverPhoto': serializeParam(
                                                                                                  newsListItem.coverPhoto,
                                                                                                  ParamType.DataStruct,
                                                                                                ),
                                                                                                'otherPhotos': serializeParam(
                                                                                                  newsListItem.otherPhotos,
                                                                                                  ParamType.DataStruct,
                                                                                                  isList: true,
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
                                                                                                size: 20,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                    ].divide(SizedBox(width: 8)),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                          ].divide(SizedBox(width: 5)),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              height: 8)),
                                                                    ),
                                                                  ),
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
                                          );
                                        } else if (!(FFAppState()
                                                .news
                                                .where((e) =>
                                                    (e.visibility == 1) &&
                                                    (e.churchId ==
                                                        FFAppState()
                                                            .authUser
                                                            .currentChurchId))
                                                .toList()
                                                .isNotEmpty) &&
                                            (_model.isLoading == true)) {
                                          return Container(
                                            height: 200,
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
                                                  'tdc0jpai' /* No local church news shared */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '6tjrl36m' /* it seems that, no local church... */,
                                                ),
                                              ),
                                            ),
                                          );
                                        } else {
                                          return wrapWithModel(
                                            model: _model
                                                .shimmerLocalChurchNewsModel,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child:
                                                ShimmerLocalChurchNewsWidget(),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          KeepAliveWidgetWrapper(
                            builder: (context) => Padding(
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        if (FFAppState()
                                            .news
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
                                              final broadcastedNews = FFAppState()
                                                  .news
                                                  .where((e) =>
                                                      (e.visibility != 1) &&
                                                      (e.visibility == 2
                                                          ? (e.stateId ==
                                                              FFAppState()
                                                                  .authUser
                                                                  .currentChurchId)
                                                          : (e.visibility ==
                                                              3)))
                                                  .toList();
                                              if (broadcastedNews.isEmpty) {
                                                return EmptyStateDynamicWidget(
                                                  icon: Icon(
                                                    Icons.notifications_none,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .offblack,
                                                    size: 45,
                                                  ),
                                                  title: FFLocalizations.of(
                                                          context)
                                                      .getText(
                                                    'o7xxo0bv' /* No broadcasted news shared */,
                                                  ),
                                                  body: FFLocalizations.of(
                                                          context)
                                                      .getText(
                                                    'k3cor9tm' /* It seems that there are no bro... */,
                                                  ),
                                                );
                                              }

                                              return ListView.separated(
                                                padding: EdgeInsets.fromLTRB(
                                                  0,
                                                  0,
                                                  0,
                                                  100,
                                                ),
                                                shrinkWrap: true,
                                                scrollDirection: Axis.vertical,
                                                itemCount:
                                                    broadcastedNews.length,
                                                separatorBuilder: (_, __) =>
                                                    SizedBox(height: 14),
                                                itemBuilder: (context,
                                                    broadcastedNewsIndex) {
                                                  final broadcastedNewsItem =
                                                      broadcastedNews[
                                                          broadcastedNewsIndex];
                                                  return Visibility(
                                                    visible:
                                                        functions.searchItems(
                                                            broadcastedNewsItem
                                                                .title,
                                                            _model
                                                                .textController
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
                                                          NewsOpenedWidget
                                                              .routeName,
                                                          queryParameters: {
                                                            'newsId':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .id,
                                                              ParamType.int,
                                                            ),
                                                            'authorName':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .username,
                                                              ParamType.String,
                                                            ),
                                                            'authorProfilePicture':
                                                                serializeParam(
                                                              valueOrDefault<
                                                                  String>(
                                                                broadcastedNewsItem
                                                                    .profileImage,
                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                              ),
                                                              ParamType.String,
                                                            ),
                                                            'verified':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .verified,
                                                              ParamType.bool,
                                                            ),
                                                            'isSeniorPastor':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .isSeniorPastor,
                                                              ParamType.bool,
                                                            ),
                                                            'createdAt':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .createdAt,
                                                              ParamType.String,
                                                            ),
                                                            'title':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .title,
                                                              ParamType.String,
                                                            ),
                                                            'description':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .description,
                                                              ParamType.String,
                                                            ),
                                                            'coverPhoto':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .coverPhoto,
                                                              ParamType
                                                                  .DataStruct,
                                                            ),
                                                            'otherPhotos':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .otherPhotos,
                                                              ParamType
                                                                  .DataStruct,
                                                              isList: true,
                                                            ),
                                                            'roles':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .roles,
                                                              ParamType.String,
                                                              isList: true,
                                                            ),
                                                            'viewers':
                                                                serializeParam(
                                                              broadcastedNewsItem
                                                                  .viewers
                                                                  .length,
                                                              ParamType.int,
                                                            ),
                                                          }.withoutNulls,
                                                        );
                                                      },
                                                      child: Container(
                                                        width: double.infinity,
                                                        height: 160,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          border: Border.all(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            width: 2,
                                                          ),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Expanded(
                                                              child: Padding(
                                                                padding:
                                                                    EdgeInsetsDirectional
                                                                        .fromSTEB(
                                                                            8,
                                                                            4,
                                                                            4,
                                                                            4),
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .max,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  broadcastedNewsItem.title,
                                                                                  maxLines: 4,
                                                                                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                                                                                        font: GoogleFonts.plusJakartaSans(
                                                                                          fontWeight: FontWeight.w600,
                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyLarge.fontStyle,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).primaryText,
                                                                                        fontSize: 15,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.w600,
                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyLarge.fontStyle,
                                                                                      ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                0,
                                                                                4,
                                                                                8,
                                                                                4),
                                                                            child:
                                                                                Row(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              children: [
                                                                                Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(0, 0, 4, 0),
                                                                                      child: Icon(
                                                                                        Icons.chat_bubble_outline_rounded,
                                                                                        color: Color(0xFF606A85),
                                                                                        size: 16,
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(0, 0, 16, 0),
                                                                                      child: Text(
                                                                                        formatNumber(
                                                                                          FFAppState().newsComments.where((e) => e.newsId == broadcastedNewsItem.id).toList().length,
                                                                                          formatType: FormatType.compact,
                                                                                        ),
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
                                                                                Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(0, 0, 4, 0),
                                                                                      child: Icon(
                                                                                        Icons.remove_red_eye,
                                                                                        color: Color(0xFF606A85),
                                                                                        size: 16,
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsetsDirectional.fromSTEB(0, 0, 16, 0),
                                                                                      child: Text(
                                                                                        valueOrDefault<String>(
                                                                                          formatNumber(
                                                                                            broadcastedNewsItem.viewers.length,
                                                                                            formatType: FormatType.compact,
                                                                                          ),
                                                                                          '0',
                                                                                        ),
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
                                                                                Row(
                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                  children: [
                                                                                    Text(
                                                                                      dateTimeFormat(
                                                                                        "relative",
                                                                                        functions.txtToTimestampp(broadcastedNewsItem.createdAt),
                                                                                        locale: FFLocalizations.of(context).languageShortCode ?? FFLocalizations.of(context).languageCode,
                                                                                      ),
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
                                                                                  ],
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    Padding(
                                                                      padding: EdgeInsetsDirectional
                                                                          .fromSTEB(
                                                                              0,
                                                                              4,
                                                                              0,
                                                                              0),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.start,
                                                                        children: [
                                                                          Container(
                                                                            width:
                                                                                25,
                                                                            height:
                                                                                25,
                                                                            clipBehavior:
                                                                                Clip.antiAlias,
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              shape: BoxShape.circle,
                                                                            ),
                                                                            child:
                                                                                Image.network(
                                                                              valueOrDefault<String>(
                                                                                broadcastedNewsItem.profileImage,
                                                                                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample2-9g57s9/assets/03glgofqau6f/defaultProfile.png',
                                                                              ),
                                                                              fit: BoxFit.cover,
                                                                            ),
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(4, 0, 8, 0),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: Text(
                                                                                      broadcastedNewsItem.username,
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
                                                                                  Flexible(
                                                                                    child: Row(
                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                                                      children: [
                                                                                        if (broadcastedNewsItem.isSeniorPastor == true)
                                                                                          Icon(
                                                                                            Icons.verified_user,
                                                                                            color: FlutterFlowTheme.of(context).primary,
                                                                                            size: 13,
                                                                                          ),
                                                                                        if (broadcastedNewsItem.verified == true)
                                                                                          Icon(
                                                                                            Icons.verified_sharp,
                                                                                            color: FlutterFlowTheme.of(context).primary,
                                                                                            size: 13,
                                                                                          ),
                                                                                      ].divide(SizedBox(width: 4)),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          if ((broadcastedNewsItem.userId == FFAppState().authUser.id) ||
                                                                              ((FFAppState().authUser.isSeniorPastor == true) && (broadcastedNewsItem.churchId == FFAppState().authUser.currentChurchId)))
                                                                            Padding(
                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 0, 8, 0),
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.max,
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Row(
                                                                                    mainAxisSize: MainAxisSize.max,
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
                                                                                                    title: Text('Deleting news...'),
                                                                                                    content: Text('Are you sure you want to delete this post?'),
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
                                                                                            await NewsTable().delete(
                                                                                              matchingRows: (rows) => rows.eqOrNull(
                                                                                                'id',
                                                                                                broadcastedNewsItem.id,
                                                                                              ),
                                                                                            );
                                                                                            _model.updatedNewsBroad = await NewsCall.call();

                                                                                            FFAppState().news = ((_model.updatedNewsBroad?.jsonBody ?? '').toList().map<NewsStruct?>(NewsStruct.maybeFromMap).toList() as Iterable<NewsStruct?>).withoutNulls.toList().cast<NewsStruct>();
                                                                                            safeSetState(() {});
                                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                              SnackBar(
                                                                                                content: Text(
                                                                                                  'News deleted',
                                                                                                  style: TextStyle(
                                                                                                    color: FlutterFlowTheme.of(context).accent1,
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
                                                                                              size: 20,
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
                                                                                            EditNewsWidget.routeName,
                                                                                            queryParameters: {
                                                                                              'visibility': serializeParam(
                                                                                                broadcastedNewsItem.visibility,
                                                                                                ParamType.int,
                                                                                              ),
                                                                                              'title': serializeParam(
                                                                                                broadcastedNewsItem.title,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'description': serializeParam(
                                                                                                broadcastedNewsItem.description,
                                                                                                ParamType.String,
                                                                                              ),
                                                                                              'coverPhoto': serializeParam(
                                                                                                broadcastedNewsItem.coverPhoto,
                                                                                                ParamType.DataStruct,
                                                                                              ),
                                                                                              'otherPhotos': serializeParam(
                                                                                                broadcastedNewsItem.otherPhotos,
                                                                                                ParamType.DataStruct,
                                                                                                isList: true,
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
                                                                                              size: 20,
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ].divide(SizedBox(width: 4)),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ].divide(
                                                                      SizedBox(
                                                                          height:
                                                                              8)),
                                                                ),
                                                              ),
                                                            ),
                                                            if (broadcastedNewsItem
                                                                        .coverPhoto
                                                                        .imageUrl !=
                                                                    null &&
                                                                broadcastedNewsItem
                                                                        .coverPhoto
                                                                        .imageUrl !=
                                                                    '')
                                                              Hero(
                                                                tag: broadcastedNewsItem
                                                                    .coverPhoto
                                                                    .imageUrl,
                                                                transitionOnUserGestures:
                                                                    true,
                                                                child:
                                                                    ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .only(
                                                                    topRight: Radius
                                                                        .circular(
                                                                            8),
                                                                    bottomRight:
                                                                        Radius.circular(
                                                                            8),
                                                                  ),
                                                                  child:
                                                                      OctoImage(
                                                                    placeholderBuilder:
                                                                        (_) {
                                                                      final blurHash = broadcastedNewsItem
                                                                          .coverPhoto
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
                                                                      broadcastedNewsItem
                                                                          .coverPhoto
                                                                          .imageUrl,
                                                                    ),
                                                                    width: 150,
                                                                    height: 160,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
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
                                                .news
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
                                            (_model.isLoading == true)) {
                                          return Container(
                                            height: 200,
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
                                                  '4ffq0f8o' /* No broadcasted news shared */,
                                                ),
                                                body:
                                                    FFLocalizations.of(context)
                                                        .getText(
                                                  '9sq8zh1n' /* It seems that there are no bro... */,
                                                ),
                                              ),
                                            ),
                                          );
                                        } else {
                                          return wrapWithModel(
                                            model: _model
                                                .shimmerBroadcastedNewsModel,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child:
                                                ShimmerBroadcastedNewsWidget(),
                                          );
                                        }
                                      },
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
            ),
          ],
        ),
      ),
    );
  }
}
