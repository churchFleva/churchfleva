import '/backend/schema/structs/index.dart';
import '/components/edit_depart_ment_name_widget.dart';
import '/components/empty_listsimple_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/leadership/leadership_position/leadership_position_widget.dart';
import '/leadership/select_leader/select_leader_widget.dart';
import 'dart:ui';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'create_state_model.dart';
export 'create_state_model.dart';

class CreateStateWidget extends StatefulWidget {
  const CreateStateWidget({super.key});

  static String routeName = 'createState';
  static String routePath = 'createState';

  @override
  State<CreateStateWidget> createState() => _CreateStateWidgetState();
}

class _CreateStateWidgetState extends State<CreateStateWidget> {
  late CreateStateModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreateStateModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      safeSetState(() {});
    });

    _model.stateNameTextController ??= TextEditingController();
    _model.stateNameFocusNode ??= FocusNode();

    _model.descriptionTextController ??= TextEditingController();
    _model.descriptionFocusNode ??= FocusNode();
    _model.descriptionFocusNode!.addListener(() => safeSetState(() {}));
    _model.dptNameTextController ??= TextEditingController();
    _model.dptNameFocusNode ??= FocusNode();

    _model.expandableExpandableController1 =
        ExpandableController(initialExpanded: true)
          ..addListener(() => safeSetState(() {}));
    _model.expandableExpandableController3 =
        ExpandableController(initialExpanded: true)
          ..addListener(() => safeSetState(() {}));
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
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          title: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                FFLocalizations.of(context).getText(
                  '8ngxlcn1' /* Province Management Form */,
                ),
                style: FlutterFlowTheme.of(context).headlineMedium.override(
                      font: GoogleFonts.outfit(
                        fontWeight: FontWeight.w500,
                        fontStyle: FlutterFlowTheme.of(context)
                            .headlineMedium
                            .fontStyle,
                      ),
                      color: FlutterFlowTheme.of(context).primaryText,
                      fontSize: 18,
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.w500,
                      fontStyle:
                          FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                    ),
              ),
              Text(
                FFLocalizations.of(context).getText(
                  '0ui3ez8a' /* Please fill out the form below... */,
                ),
                style: FlutterFlowTheme.of(context).labelMedium.override(
                      font: GoogleFonts.outfit(
                        fontWeight: FontWeight.w500,
                        fontStyle:
                            FlutterFlowTheme.of(context).labelMedium.fontStyle,
                      ),
                      color: FlutterFlowTheme.of(context).offblack,
                      fontSize: 14,
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.w500,
                      fontStyle:
                          FlutterFlowTheme.of(context).labelMedium.fontStyle,
                    ),
              ),
            ].divide(SizedBox(height: 4)),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(0, 8, 12, 8),
              child: FlutterFlowIconButton(
                borderColor: FlutterFlowTheme.of(context).secondaryBackground,
                borderRadius: 12,
                borderWidth: 1,
                buttonSize: 40,
                fillColor: FlutterFlowTheme.of(context).primaryBackground,
                icon: Icon(
                  Icons.close_rounded,
                  color: FlutterFlowTheme.of(context).primaryText,
                  size: 24,
                ),
                onPressed: () async {
                  context.safePop();
                },
              ),
            ),
          ],
          centerTitle: false,
          elevation: 0,
        ),
        body: SafeArea(
          top: true,
          child: Form(
            key: _model.formKey,
            autovalidateMode: AutovalidateMode.disabled,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Align(
                          alignment: AlignmentDirectional(0, -1),
                          child: Container(
                            decoration: BoxDecoration(),
                            child: Padding(
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(12, 16, 12, 0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    controller: _model.stateNameTextController,
                                    focusNode: _model.stateNameFocusNode,
                                    onChanged: (_) => EasyDebounce.debounce(
                                      '_model.stateNameTextController',
                                      Duration(milliseconds: 2000),
                                      () => safeSetState(() {}),
                                    ),
                                    autofocus: false,
                                    obscureText: false,
                                    decoration: InputDecoration(
                                      labelText:
                                          FFLocalizations.of(context).getText(
                                        'j3g7zsof' /* Province name */,
                                      ),
                                      labelStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .lebelText,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontStyle,
                                          ),
                                      hintText:
                                          FFLocalizations.of(context).getText(
                                        'pg6436yf' /* Enter province  name */,
                                      ),
                                      hintStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .lebelText,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontStyle,
                                          ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: FlutterFlowTheme.of(context)
                                              .lineColor,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: FlutterFlowTheme.of(context)
                                              .error,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: FlutterFlowTheme.of(context)
                                              .error,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      suffixIcon: _model
                                              .stateNameTextController!
                                              .text
                                              .isNotEmpty
                                          ? InkWell(
                                              onTap: () async {
                                                _model.stateNameTextController
                                                    ?.clear();
                                                safeSetState(() {});
                                              },
                                              child: Icon(
                                                Icons.clear,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .lebelText,
                                                size: 18,
                                              ),
                                            )
                                          : null,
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
                                          color: FlutterFlowTheme.of(context)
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
                                    validator: _model
                                        .stateNameTextControllerValidator
                                        .asValidator(context),
                                  ),
                                  TextFormField(
                                    controller:
                                        _model.descriptionTextController,
                                    focusNode: _model.descriptionFocusNode,
                                    onChanged: (_) => EasyDebounce.debounce(
                                      '_model.descriptionTextController',
                                      Duration(milliseconds: 2000),
                                      () => safeSetState(() {}),
                                    ),
                                    autofocus: false,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    obscureText: false,
                                    decoration: InputDecoration(
                                      labelText:
                                          FFLocalizations.of(context).getText(
                                        'mqsq3kn8' /* Province description */,
                                      ),
                                      labelStyle: FlutterFlowTheme.of(context)
                                          .labelLarge
                                          .override(
                                            font: GoogleFonts.outfit(
                                              fontWeight: FontWeight.w500,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelLarge
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .lebelText,
                                            fontSize: 13,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w500,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelLarge
                                                    .fontStyle,
                                          ),
                                      alignLabelWithHint: true,
                                      hintStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .override(
                                            font: GoogleFonts.outfit(
                                              fontWeight: FontWeight.w500,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .lebelText,
                                            fontSize: 14,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w500,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontStyle,
                                          ),
                                      errorStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.figtree(
                                              fontWeight: FontWeight.w600,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            color: Color(0xFFFF5963),
                                            fontSize: 12,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: FlutterFlowTheme.of(context)
                                              .lineColor,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFFFF5963),
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFFFF5963),
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                              16, 16, 16, 16),
                                      suffixIcon: _model
                                              .descriptionTextController!
                                              .text
                                              .isNotEmpty
                                          ? InkWell(
                                              onTap: () async {
                                                _model.descriptionTextController
                                                    ?.clear();
                                                safeSetState(() {});
                                              },
                                              child: Icon(
                                                Icons.clear,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .lebelText,
                                                size: 18,
                                              ),
                                            )
                                          : null,
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodyLarge
                                        .override(
                                          font: GoogleFonts.figtree(
                                            fontWeight: FontWeight.normal,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyLarge
                                                    .fontStyle,
                                          ),
                                          color: FlutterFlowTheme.of(context)
                                              .offblack,
                                          fontSize: 13,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.normal,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyLarge
                                                  .fontStyle,
                                        ),
                                    maxLines: 9,
                                    minLines: 5,
                                    cursorColor: Color(0xFF6F61EF),
                                    validator: _model
                                        .descriptionTextControllerValidator
                                        .asValidator(context),
                                    inputFormatters: [
                                      if (!isAndroid && !isiOS)
                                        TextInputFormatter.withFunction(
                                            (oldValue, newValue) {
                                          return TextEditingValue(
                                            selection: newValue.selection,
                                            text: newValue.text
                                                .toCapitalization(
                                                    TextCapitalization.words),
                                          );
                                        }),
                                    ],
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: FlutterFlowTheme.of(context)
                                            .lineColor,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              'bf7lnoni' /* Add province executive positio... */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  font: GoogleFonts.inter(
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontStyle,
                                                  ),
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.normal,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                          ),
                                          Builder(
                                            builder: (context) =>
                                                FlutterFlowIconButton(
                                              borderColor:
                                                  FlutterFlowTheme.of(context)
                                                      .secondary,
                                              borderRadius: 20,
                                              borderWidth: 1,
                                              buttonSize: 35,
                                              fillColor:
                                                  FlutterFlowTheme.of(context)
                                                      .secondary,
                                              icon: Icon(
                                                Icons.add,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                                size: 18,
                                              ),
                                              onPressed: () async {
                                                _model.validateName = true;
                                                if (_model.formKey
                                                            .currentState ==
                                                        null ||
                                                    !_model
                                                        .formKey.currentState!
                                                        .validate()) {
                                                  safeSetState(() => _model
                                                      .validateName = false);
                                                  return;
                                                }
                                                await showDialog(
                                                  barrierColor:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .transparent,
                                                  context: context,
                                                  builder: (dialogContext) {
                                                    return Dialog(
                                                      elevation: 0,
                                                      insetPadding:
                                                          EdgeInsets.zero,
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      alignment:
                                                          AlignmentDirectional(
                                                                  0, 0)
                                                              .resolve(
                                                                  Directionality.of(
                                                                      context)),
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          FocusScope.of(
                                                                  dialogContext)
                                                              .unfocus();
                                                          FocusManager.instance
                                                              .primaryFocus
                                                              ?.unfocus();
                                                        },
                                                        child:
                                                            LeadershipPositionWidget(
                                                          leadershipPositions:
                                                              LeadershipPositionsStruct(
                                                            leadershipLevelId:
                                                                2,
                                                            isLocalChurch:
                                                                false,
                                                            churchId: FFAppState()
                                                                .authUser
                                                                .currentChurchId,
                                                            stateId:
                                                                _model.stateId,
                                                            isStateExecutive:
                                                                true,
                                                            isState: true,
                                                            isNational: false,
                                                            isFamily: false,
                                                            isCell: false,
                                                            isDpt: false,
                                                            isGrp: false,
                                                            cellId:
                                                                _model.cellID,
                                                            dptId: _model.dptID,
                                                            grpId: _model.grpID,
                                                            familyId:
                                                                _model.familyID,
                                                          ),
                                                          isEditingPageState:
                                                              false,
                                                          isDbAction: false,
                                                          executeCellCreationPageActions:
                                                              true,
                                                          buttonTextAction:
                                                              'Add',
                                                          actionToCreateOnPageState:
                                                              (leadershipPosition) async {
                                                            _model.addToStateExecutivePosition(
                                                                leadershipPosition);
                                                            safeSetState(() {});
                                                          },
                                                          actionToUpdateOnPageState:
                                                              (index,
                                                                  positionName) async {},
                                                          actionCreateLeadershipPositionDB:
                                                              (leadershipPosition) async {},
                                                          updatePositionNameDb:
                                                              (positionName,
                                                                  leadershipPositionId) async {},
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );

                                                safeSetState(() {});
                                              },
                                            ),
                                          ),
                                        ].divide(SizedBox(width: 25)),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: FlutterFlowTheme.of(context)
                                            .lineColor,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Text(
                                            FFLocalizations.of(context).getText(
                                              '7hwka965' /* Add province department  */,
                                            ),
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  font: GoogleFonts.inter(
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontStyle,
                                                  ),
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.normal,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                          ),
                                          FlutterFlowIconButton(
                                            borderColor:
                                                FlutterFlowTheme.of(context)
                                                    .secondary,
                                            borderRadius: 20,
                                            borderWidth: 1,
                                            buttonSize: 35,
                                            fillColor:
                                                FlutterFlowTheme.of(context)
                                                    .secondary,
                                            icon: Icon(
                                              Icons.add,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryBackground,
                                              size: 18,
                                            ),
                                            onPressed: () async {
                                              _model.addDpt = true;
                                              safeSetState(() {});
                                            },
                                          ),
                                        ].divide(SizedBox(width: 25)),
                                      ),
                                    ),
                                  ),
                                  if (_model.addDpt == true)
                                    Material(
                                      color: Colors.transparent,
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .primaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: FlutterFlowTheme.of(context)
                                                .lineColor,
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  8, 16, 8, 16),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Expanded(
                                                          child: Container(
                                                            width: 200,
                                                            child:
                                                                TextFormField(
                                                              controller: _model
                                                                  .dptNameTextController,
                                                              focusNode: _model
                                                                  .dptNameFocusNode,
                                                              onChanged: (_) =>
                                                                  EasyDebounce
                                                                      .debounce(
                                                                '_model.dptNameTextController',
                                                                Duration(
                                                                    milliseconds:
                                                                        1000),
                                                                () =>
                                                                    safeSetState(
                                                                        () {}),
                                                              ),
                                                              autofocus: false,
                                                              obscureText:
                                                                  false,
                                                              decoration:
                                                                  InputDecoration(
                                                                isDense: true,
                                                                labelText:
                                                                    FFLocalizations.of(
                                                                            context)
                                                                        .getText(
                                                                  'mc3s0ovn' /* Department name */,
                                                                ),
                                                                labelStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontStyle,
                                                                      ),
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
                                                                hintText:
                                                                    FFLocalizations.of(
                                                                            context)
                                                                        .getText(
                                                                  '8fmrs43g' /* Write name of the department */,
                                                                ),
                                                                hintStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .labelMedium
                                                                            .fontWeight,
                                                                        fontStyle:
                                                                            FontStyle.italic,
                                                                      ),
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .lebelText,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontWeight,
                                                                      fontStyle:
                                                                          FontStyle
                                                                              .italic,
                                                                    ),
                                                                enabledBorder:
                                                                    OutlineInputBorder(
                                                                  borderSide:
                                                                      BorderSide(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .lineColor,
                                                                    width: 1,
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                                focusedBorder:
                                                                    OutlineInputBorder(
                                                                  borderSide:
                                                                      BorderSide(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    width: 1,
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                                errorBorder:
                                                                    OutlineInputBorder(
                                                                  borderSide:
                                                                      BorderSide(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .error,
                                                                    width: 1,
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                                focusedErrorBorder:
                                                                    OutlineInputBorder(
                                                                  borderSide:
                                                                      BorderSide(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .error,
                                                                    width: 1,
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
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
                                                              cursorColor:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryText,
                                                              validator: _model
                                                                  .dptNameTextControllerValidator
                                                                  .asValidator(
                                                                      context),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        FFButtonWidget(
                                                          onPressed: (_model
                                                                          .dptNameTextController
                                                                          .text ==
                                                                      null ||
                                                                  _model.dptNameTextController
                                                                          .text ==
                                                                      '')
                                                              ? null
                                                              : () async {
                                                                  safeSetState(
                                                                      () {});
                                                                  _model.addDpt =
                                                                      false;
                                                                  safeSetState(
                                                                      () {});
                                                                  safeSetState(
                                                                      () {
                                                                    _model
                                                                        .dptNameTextController
                                                                        ?.clear();
                                                                  });
                                                                  ScaffoldMessenger.of(
                                                                          context)
                                                                      .showSnackBar(
                                                                    SnackBar(
                                                                      content:
                                                                          Text(
                                                                        'Department added',
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).success,
                                                                        ),
                                                                      ),
                                                                      duration: Duration(
                                                                          milliseconds:
                                                                              2000),
                                                                      backgroundColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                    ),
                                                                  );
                                                                },
                                                          text: FFLocalizations
                                                                  .of(context)
                                                              .getText(
                                                            '6lhijlum' /* Add */,
                                                          ),
                                                          options:
                                                              FFButtonOptions(
                                                            height: 40,
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        16,
                                                                        0,
                                                                        16,
                                                                        0),
                                                            iconPadding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0,
                                                                        0,
                                                                        0,
                                                                        0),
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .primaryBackground,
                                                            textStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleSmall
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .titleSmall
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .titleSmall
                                                                            .fontStyle,
                                                                      ),
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .primary,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .titleSmall
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .titleSmall
                                                                          .fontStyle,
                                                                    ),
                                                            elevation: 0,
                                                            borderSide:
                                                                BorderSide(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .lineColor,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            disabledColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .inactiveFillColor,
                                                            disabledTextColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .inactiveTextColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ].divide(
                                                      SizedBox(height: 10)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          width: double.infinity,
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                          child: ExpandableNotifier(
                                            controller: _model
                                                .expandableExpandableController1,
                                            child: ExpandablePanel(
                                              header: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8, 0, 0, 0),
                                                      child: Text(
                                                        FFLocalizations.of(
                                                                context)
                                                            .getText(
                                                          'hueddndi' /* Province executive positions */,
                                                        ),
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleLarge
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleLarge
                                                                        .fontWeight,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleLarge
                                                                        .fontStyle,
                                                                  ),
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .lebelText,
                                                                  fontSize: 16,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontStyle,
                                                                ),
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                8, 0, 0, 0),
                                                    child: Text(
                                                      valueOrDefault<String>(
                                                        _model
                                                            .stateExecutivePosition
                                                            .length
                                                            .toString(),
                                                        '0',
                                                      ),
                                                      style:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleLarge
                                                              .override(
                                                                font:
                                                                    GoogleFonts
                                                                        .inter(
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontStyle,
                                                                ),
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                                fontSize: 16,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleLarge
                                                                    .fontWeight,
                                                                fontStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleLarge
                                                                    .fontStyle,
                                                              ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              collapsed: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Expanded(
                                                    child: Container(
                                                      width: double.infinity,
                                                      height: 1,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              expanded: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Expanded(
                                                    child: Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                      ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                              border:
                                                                  Border.all(
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .secondaryBackground,
                                                              ),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              children: [
                                                                Expanded(
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Padding(
                                                                        padding:
                                                                            EdgeInsets.all(8),
                                                                        child:
                                                                            Builder(
                                                                          builder:
                                                                              (context) {
                                                                            final stateExecutivePositions =
                                                                                _model.stateExecutivePosition.toList();

                                                                            return ListView.separated(
                                                                              padding: EdgeInsets.zero,
                                                                              shrinkWrap: true,
                                                                              scrollDirection: Axis.vertical,
                                                                              itemCount: stateExecutivePositions.length,
                                                                              separatorBuilder: (_, __) => SizedBox(height: 12),
                                                                              itemBuilder: (context, stateExecutivePositionsIndex) {
                                                                                final stateExecutivePositionsItem = stateExecutivePositions[stateExecutivePositionsIndex];
                                                                                return Container(
                                                                                  decoration: BoxDecoration(
                                                                                    color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                  child: Column(
                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                    children: [
                                                                                      Padding(
                                                                                        padding: EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                                                                                        child: Row(
                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Text(
                                                                                                stateExecutivePositionsItem.positionName.maybeHandleOverflow(
                                                                                                  maxChars: 20,
                                                                                                ),
                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                      font: GoogleFonts.inter(
                                                                                                        fontWeight: FontWeight.normal,
                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                      ),
                                                                                                      color: FlutterFlowTheme.of(context).primaryText,
                                                                                                      fontSize: 14,
                                                                                                      letterSpacing: 0.0,
                                                                                                      fontWeight: FontWeight.normal,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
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
                                                                                                    var confirmDialogResponse = await showDialog<bool>(
                                                                                                          context: context,
                                                                                                          builder: (alertDialogContext) {
                                                                                                            return AlertDialog(
                                                                                                              title: Text('Deleting leadership position'),
                                                                                                              content: Text('Users in this position won\'t be saved'),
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
                                                                                                      _model.removeFromStateExecutivePosition(stateExecutivePositionsItem);
                                                                                                      safeSetState(() {});
                                                                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                                                                        SnackBar(
                                                                                                          content: Text(
                                                                                                            'Position deleted',
                                                                                                            style: TextStyle(
                                                                                                              color: FlutterFlowTheme.of(context).success,
                                                                                                            ),
                                                                                                          ),
                                                                                                          duration: Duration(milliseconds: 2000),
                                                                                                          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                        ),
                                                                                                      );
                                                                                                    }
                                                                                                  },
                                                                                                  child: Icon(
                                                                                                    Icons.delete_forever,
                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    size: 20,
                                                                                                  ),
                                                                                                ),
                                                                                                Builder(
                                                                                                  builder: (context) => InkWell(
                                                                                                    splashColor: Colors.transparent,
                                                                                                    focusColor: Colors.transparent,
                                                                                                    hoverColor: Colors.transparent,
                                                                                                    highlightColor: Colors.transparent,
                                                                                                    onTap: () async {
                                                                                                      _model.validateNameCopy = true;
                                                                                                      if (_model.formKey.currentState == null || !_model.formKey.currentState!.validate()) {
                                                                                                        safeSetState(() => _model.validateNameCopy = false);
                                                                                                        return;
                                                                                                      }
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
                                                                                                              child: LeadershipPositionWidget(
                                                                                                                isEditingPageState: true,
                                                                                                                isDbAction: false,
                                                                                                                leadershipaiandex: stateExecutivePositionsIndex,
                                                                                                                leadershipPositionNme: stateExecutivePositionsItem.positionName,
                                                                                                                executeCellCreationPageActions: true,
                                                                                                                buttonTextAction: 'Edit',
                                                                                                                actionToCreateOnPageState: (leadershipPosition) async {},
                                                                                                                actionToUpdateOnPageState: (index, positionName) async {
                                                                                                                  _model.updateStateExecutivePositionAtIndex(
                                                                                                                    index,
                                                                                                                    (e) => e..positionName = positionName,
                                                                                                                  );
                                                                                                                  safeSetState(() {});
                                                                                                                },
                                                                                                                actionCreateLeadershipPositionDB: (leadershipPosition) async {},
                                                                                                                updatePositionNameDb: (positionName, leadershipPositionId) async {},
                                                                                                              ),
                                                                                                            ),
                                                                                                          );
                                                                                                        },
                                                                                                      );

                                                                                                      safeSetState(() {});
                                                                                                    },
                                                                                                    child: Icon(
                                                                                                      Icons.edit,
                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                      size: 20,
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ].divide(SizedBox(width: 10)),
                                                                                            ),
                                                                                            Row(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                Builder(
                                                                                                  builder: (context) => InkWell(
                                                                                                    splashColor: Colors.transparent,
                                                                                                    focusColor: Colors.transparent,
                                                                                                    hoverColor: Colors.transparent,
                                                                                                    highlightColor: Colors.transparent,
                                                                                                    onTap: () async {
                                                                                                      await showDialog(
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
                                                                                                              child: SelectLeaderWidget(
                                                                                                                positionName: stateExecutivePositionsItem.positionName,
                                                                                                                leardershipIndex: stateExecutivePositionsIndex,
                                                                                                                isLocalChurch: false,
                                                                                                                isState: true,
                                                                                                                stateId: _model.stateId,
                                                                                                                isUpdate: false,
                                                                                                                action: (selectedLeader) async {
                                                                                                                  _model.addToStateExecutiveLeaders(selectedLeader);
                                                                                                                  safeSetState(() {});
                                                                                                                },
                                                                                                                addLeaderToTable: (leadershipId, userId) async {},
                                                                                                              ),
                                                                                                            ),
                                                                                                          );
                                                                                                        },
                                                                                                      );
                                                                                                    },
                                                                                                    child: AnimatedDefaultTextStyle(
                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                            font: GoogleFonts.inter(
                                                                                                              fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                            ),
                                                                                                            color: FlutterFlowTheme.of(context).primary,
                                                                                                            fontSize: 16,
                                                                                                            letterSpacing: 0.0,
                                                                                                            fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                          ),
                                                                                                      duration: Duration(milliseconds: 600),
                                                                                                      curve: Curves.easeIn,
                                                                                                      child: Text(
                                                                                                        FFLocalizations.of(context).getText(
                                                                                                          'o7lyswda' /* Add */,
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                          ].divide(SizedBox(width: 10)),
                                                                                        ),
                                                                                      ),
                                                                                      Padding(
                                                                                        padding: EdgeInsets.all(12),
                                                                                        child: Container(
                                                                                          decoration: BoxDecoration(
                                                                                            borderRadius: BorderRadius.circular(8),
                                                                                            border: Border.all(
                                                                                              color: FlutterFlowTheme.of(context).lineColor,
                                                                                            ),
                                                                                          ),
                                                                                          child: Row(
                                                                                            mainAxisSize: MainAxisSize.max,
                                                                                            children: [
                                                                                              Expanded(
                                                                                                child: Container(
                                                                                                  width: double.infinity,
                                                                                                  color: Color(0x00000000),
                                                                                                  child: ExpandableNotifier(
                                                                                                    initialExpanded: true,
                                                                                                    child: ExpandablePanel(
                                                                                                      header: Padding(
                                                                                                        padding: EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
                                                                                                        child: Text(
                                                                                                          valueOrDefault<String>(
                                                                                                            'Selected  ${stateExecutivePositionsItem.positionName}',
                                                                                                            'Selected Leader',
                                                                                                          ),
                                                                                                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                font: GoogleFonts.inter(
                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                ),
                                                                                                                color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                fontSize: 14,
                                                                                                                letterSpacing: 0.0,
                                                                                                                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                              ),
                                                                                                        ),
                                                                                                      ),
                                                                                                      collapsed: Container(
                                                                                                        width: MediaQuery.sizeOf(context).width,
                                                                                                        height: 1,
                                                                                                        decoration: BoxDecoration(
                                                                                                          color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                                        ),
                                                                                                      ),
                                                                                                      expanded: Padding(
                                                                                                        padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 8),
                                                                                                        child: Column(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          children: [
                                                                                                            Builder(
                                                                                                              builder: (context) {
                                                                                                                final selectedExecutivesLeaders = _model.stateExecutiveLeaders.where((e) => e.leadershipPositionIndex == stateExecutivePositionsIndex).toList();
                                                                                                                if (selectedExecutivesLeaders.isEmpty) {
                                                                                                                  return Center(
                                                                                                                    child: EmptyListsimpleWidget(),
                                                                                                                  );
                                                                                                                }

                                                                                                                return ListView.separated(
                                                                                                                  padding: EdgeInsets.fromLTRB(
                                                                                                                    0,
                                                                                                                    0,
                                                                                                                    0,
                                                                                                                    16,
                                                                                                                  ),
                                                                                                                  shrinkWrap: true,
                                                                                                                  scrollDirection: Axis.vertical,
                                                                                                                  itemCount: selectedExecutivesLeaders.length,
                                                                                                                  separatorBuilder: (_, __) => SizedBox(height: 10),
                                                                                                                  itemBuilder: (context, selectedExecutivesLeadersIndex) {
                                                                                                                    final selectedExecutivesLeadersItem = selectedExecutivesLeaders[selectedExecutivesLeadersIndex];
                                                                                                                    return Padding(
                                                                                                                      padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 0),
                                                                                                                      child: Row(
                                                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                                                                        children: [
                                                                                                                          Expanded(
                                                                                                                            child: Padding(
                                                                                                                              padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
                                                                                                                              child: Column(
                                                                                                                                mainAxisSize: MainAxisSize.min,
                                                                                                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                                                                                                children: [
                                                                                                                                  Row(
                                                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                                                    children: [
                                                                                                                                      Expanded(
                                                                                                                                        child: UserProfileWithoutRolesWidget(
                                                                                                                                          key: Key('Keyho7_${selectedExecutivesLeadersIndex}_of_${selectedExecutivesLeaders.length}'),
                                                                                                                                          userId: selectedExecutivesLeadersItem.userId,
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
                                                                                                                                              var confirmDialogResponse = await showDialog<bool>(
                                                                                                                                                    context: context,
                                                                                                                                                    builder: (alertDialogContext) {
                                                                                                                                                      return AlertDialog(
                                                                                                                                                        title: Text('Removing Leader'),
                                                                                                                                                        content: Text('Do you want to remove leader?'),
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
                                                                                                                                                _model.removeFromStateExecutiveLeaders(selectedExecutivesLeadersItem);
                                                                                                                                                safeSetState(() {});
                                                                                                                                                ScaffoldMessenger.of(context).showSnackBar(
                                                                                                                                                  SnackBar(
                                                                                                                                                    content: Text(
                                                                                                                                                      '${stateExecutivePositionsItem.positionName}, removed',
                                                                                                                                                      style: TextStyle(
                                                                                                                                                        color: FlutterFlowTheme.of(context).success,
                                                                                                                                                      ),
                                                                                                                                                    ),
                                                                                                                                                    duration: Duration(milliseconds: 2000),
                                                                                                                                                    backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                                                                  ),
                                                                                                                                                );
                                                                                                                                              }
                                                                                                                                            },
                                                                                                                                            child: Icon(
                                                                                                                                              Icons.close,
                                                                                                                                              color: FlutterFlowTheme.of(context).offblack,
                                                                                                                                              size: 24,
                                                                                                                                            ),
                                                                                                                                          ),
                                                                                                                                        ],
                                                                                                                                      ),
                                                                                                                                    ].divide(SizedBox(width: 8)),
                                                                                                                                  ),
                                                                                                                                ],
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
                                                                                                      theme: ExpandableThemeData(
                                                                                                        tapHeaderToExpand: true,
                                                                                                        tapBodyToExpand: false,
                                                                                                        tapBodyToCollapse: false,
                                                                                                        headerAlignment: ExpandablePanelHeaderAlignment.center,
                                                                                                        hasIcon: true,
                                                                                                        iconColor: FlutterFlowTheme.of(context).secondary,
                                                                                                      ),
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
                                                                                );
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
                                                  ),
                                                ],
                                              ),
                                              theme: ExpandableThemeData(
                                                tapHeaderToExpand: true,
                                                tapBodyToExpand: false,
                                                tapBodyToCollapse: false,
                                                headerAlignment:
                                                    ExpandablePanelHeaderAlignment
                                                        .center,
                                                hasIcon: true,
                                                iconColor:
                                                    FlutterFlowTheme.of(context)
                                                        .offblack,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          width: double.infinity,
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                          child: ExpandableNotifier(
                                            controller: _model
                                                .expandableExpandableController3,
                                            child: ExpandablePanel(
                                              header: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8, 0, 0, 0),
                                                      child: Text(
                                                        FFLocalizations.of(
                                                                context)
                                                            .getText(
                                                          '8wqtv5dw' /* Province Departments */,
                                                        ),
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleLarge
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleLarge
                                                                        .fontWeight,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleLarge
                                                                        .fontStyle,
                                                                  ),
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .lebelText,
                                                                  fontSize: 16,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontStyle,
                                                                ),
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                                8, 0, 0, 0),
                                                    child: Text(
                                                      valueOrDefault<String>(
                                                        _model.stateDpt.length
                                                            .toString(),
                                                        '0',
                                                      ),
                                                      style:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleLarge
                                                              .override(
                                                                font:
                                                                    GoogleFonts
                                                                        .inter(
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleLarge
                                                                      .fontStyle,
                                                                ),
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .lebelText,
                                                                fontSize: 16,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleLarge
                                                                    .fontWeight,
                                                                fontStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleLarge
                                                                    .fontStyle,
                                                              ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              collapsed: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Expanded(
                                                    child: Container(
                                                      width: double.infinity,
                                                      height: 1,
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              expanded: Container(
                                                decoration: BoxDecoration(
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryBackground,
                                                  border: Border.all(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .lineColor,
                                                  ),
                                                ),
                                                child: Builder(
                                                  builder: (context) {
                                                    final stateDepartments =
                                                        _model.stateDpt
                                                            .toList();

                                                    return Column(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: List.generate(
                                                              stateDepartments
                                                                  .length,
                                                              (stateDepartmentsIndex) {
                                                        final stateDepartmentsItem =
                                                            stateDepartments[
                                                                stateDepartmentsIndex];
                                                        return Expanded(
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        8,
                                                                        16,
                                                                        8,
                                                                        0),
                                                            child: Material(
                                                              color: Colors
                                                                  .transparent,
                                                              elevation: 3,
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8),
                                                              ),
                                                              child: Container(
                                                                width: double
                                                                    .infinity,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryBackground,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                  border: Border
                                                                      .all(
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .lineColor,
                                                                    width: 1,
                                                                  ),
                                                                ),
                                                                child: Padding(
                                                                  padding: EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          8,
                                                                          8,
                                                                          8,
                                                                          12),
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    children: [
                                                                      Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              stateDepartmentsItem.name,
                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                    font: GoogleFonts.inter(
                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                    ),
                                                                                    fontSize: 14,
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              InkWell(
                                                                                splashColor: Colors.transparent,
                                                                                focusColor: Colors.transparent,
                                                                                hoverColor: Colors.transparent,
                                                                                highlightColor: Colors.transparent,
                                                                                onTap: () async {
                                                                                  _model.editDpt = true;
                                                                                  safeSetState(() {});
                                                                                },
                                                                                child: Icon(
                                                                                  Icons.edit,
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  size: 24,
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
                                                                                            title: Text('Deleting Department'),
                                                                                            content: Text('Are you sure you want to delete this department?'),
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
                                                                                    _model.removeFromStateDpt(stateDepartmentsItem);
                                                                                    safeSetState(() {});
                                                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'Position deleted',
                                                                                          style: TextStyle(
                                                                                            color: FlutterFlowTheme.of(context).success,
                                                                                          ),
                                                                                        ),
                                                                                        duration: Duration(milliseconds: 2000),
                                                                                        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                      ),
                                                                                    );
                                                                                  }
                                                                                },
                                                                                child: Icon(
                                                                                  Icons.delete_forever,
                                                                                  color: FlutterFlowTheme.of(context).offblack,
                                                                                  size: 24,
                                                                                ),
                                                                              ),
                                                                            ].divide(SizedBox(width: 12)),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      if (_model
                                                                              .editDpt ==
                                                                          true)
                                                                        Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children: [
                                                                            Expanded(
                                                                              child: EditDepartMentNameWidget(
                                                                                key: Key('Key10k_${stateDepartmentsIndex}_of_${stateDepartments.length}'),
                                                                                departmentName: stateDepartmentsItem.name,
                                                                                action: (departmentName) async {
                                                                                  _model.updateStateDptAtIndex(
                                                                                    stateDepartmentsIndex,
                                                                                    (e) => e..name = departmentName,
                                                                                  );
                                                                                  safeSetState(() {});
                                                                                  _model.editDpt = false;
                                                                                  safeSetState(() {});
                                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                                    SnackBar(
                                                                                      content: Text(
                                                                                        'Department name edited',
                                                                                        style: TextStyle(
                                                                                          color: FlutterFlowTheme.of(context).success,
                                                                                        ),
                                                                                      ),
                                                                                      duration: Duration(milliseconds: 2000),
                                                                                      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                    ),
                                                                                  );
                                                                                },
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          borderRadius:
                                                                              BorderRadius.circular(8),
                                                                          border:
                                                                              Border.all(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).lineColor,
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              EdgeInsets.all(8),
                                                                          child:
                                                                              Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.max,
                                                                            children:
                                                                                [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  FFLocalizations.of(context).getText(
                                                                                    'l2lzjsb7' /* Add  department leadership pos... */,
                                                                                  ),
                                                                                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                        font: GoogleFonts.inter(
                                                                                          fontWeight: FontWeight.normal,
                                                                                          fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                        ),
                                                                                        color: FlutterFlowTheme.of(context).paleOffBlack,
                                                                                        letterSpacing: 0.0,
                                                                                        fontWeight: FontWeight.normal,
                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                      ),
                                                                                ),
                                                                              ),
                                                                              Builder(
                                                                                builder: (context) => FlutterFlowIconButton(
                                                                                  borderColor: FlutterFlowTheme.of(context).secondary,
                                                                                  borderRadius: 20,
                                                                                  borderWidth: 1,
                                                                                  buttonSize: 35,
                                                                                  fillColor: FlutterFlowTheme.of(context).secondary,
                                                                                  icon: Icon(
                                                                                    Icons.add,
                                                                                    color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                    size: 18,
                                                                                  ),
                                                                                  onPressed: () async {
                                                                                    _model.validateStateName = true;
                                                                                    if (_model.formKey.currentState == null || !_model.formKey.currentState!.validate()) {
                                                                                      safeSetState(() => _model.validateStateName = false);
                                                                                      return;
                                                                                    }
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
                                                                                            child: LeadershipPositionWidget(
                                                                                              leadershipPositions: LeadershipPositionsStruct(
                                                                                                leadershipLevelId: 2,
                                                                                                isLocalChurch: false,
                                                                                                stateId: _model.stateId,
                                                                                                isStateExecutive: false,
                                                                                                isState: true,
                                                                                                isNational: false,
                                                                                                isFamily: false,
                                                                                                isCell: false,
                                                                                                isDpt: true,
                                                                                                isGrp: false,
                                                                                                cellId: _model.cellID,
                                                                                                dptId: stateDepartmentsIndex,
                                                                                                grpId: _model.grpID,
                                                                                                familyId: _model.familyID,
                                                                                              ),
                                                                                              isEditingPageState: false,
                                                                                              isDbAction: false,
                                                                                              executeCellCreationPageActions: true,
                                                                                              buttonTextAction: 'Add',
                                                                                              actionToCreateOnPageState: (leadershipPosition) async {
                                                                                                _model.addToStateDptLeadershipPositions(leadershipPosition);
                                                                                                safeSetState(() {});
                                                                                              },
                                                                                              actionToUpdateOnPageState: (index, positionName) async {},
                                                                                              actionCreateLeadershipPositionDB: (leadershipPosition) async {},
                                                                                              updatePositionNameDb: (positionName, leadershipPositionId) async {},
                                                                                            ),
                                                                                          ),
                                                                                        );
                                                                                      },
                                                                                    );

                                                                                    safeSetState(() {});
                                                                                  },
                                                                                ),
                                                                              ),
                                                                            ].divide(SizedBox(width: 25)),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).primaryBackground,
                                                                          borderRadius:
                                                                              BorderRadius.circular(8),
                                                                          border:
                                                                              Border.all(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).lineColor,
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.max,
                                                                          children: [
                                                                            Expanded(
                                                                              child: Container(
                                                                                width: double.infinity,
                                                                                color: Color(0x00000000),
                                                                                child: ExpandableNotifier(
                                                                                  initialExpanded: true,
                                                                                  child: ExpandablePanel(
                                                                                    header: Row(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Expanded(
                                                                                          child: Padding(
                                                                                            padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
                                                                                            child: Text(
                                                                                              FFLocalizations.of(context).getText(
                                                                                                'h7wyebxf' /* Department leadership */,
                                                                                              ),
                                                                                              style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                                    font: GoogleFonts.inter(
                                                                                                      fontWeight: FlutterFlowTheme.of(context).titleLarge.fontWeight,
                                                                                                      fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                                    ),
                                                                                                    color: FlutterFlowTheme.of(context).lebelText,
                                                                                                    fontSize: 16,
                                                                                                    letterSpacing: 0.0,
                                                                                                    fontWeight: FlutterFlowTheme.of(context).titleLarge.fontWeight,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                                  ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        Padding(
                                                                                          padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
                                                                                          child: Text(
                                                                                            valueOrDefault<String>(
                                                                                              _model.stateDptLeadershipPositions.where((e) => e.dptId == stateDepartmentsIndex).toList().length.toString(),
                                                                                              '0',
                                                                                            ),
                                                                                            style: FlutterFlowTheme.of(context).titleLarge.override(
                                                                                                  font: GoogleFonts.inter(
                                                                                                    fontWeight: FlutterFlowTheme.of(context).titleLarge.fontWeight,
                                                                                                    fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                                  ),
                                                                                                  color: FlutterFlowTheme.of(context).lebelText,
                                                                                                  fontSize: 16,
                                                                                                  letterSpacing: 0.0,
                                                                                                  fontWeight: FlutterFlowTheme.of(context).titleLarge.fontWeight,
                                                                                                  fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                                                                                                ),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                    collapsed: Column(
                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                      children: [
                                                                                        Expanded(
                                                                                          child: Container(
                                                                                            width: double.infinity,
                                                                                            height: 1,
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                    expanded: Column(
                                                                                      mainAxisSize: MainAxisSize.max,
                                                                                      children: [
                                                                                        Expanded(
                                                                                          child: Container(
                                                                                            width: double.infinity,
                                                                                            decoration: BoxDecoration(
                                                                                              color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                            ),
                                                                                            child: Column(
                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                              children: [
                                                                                                Container(
                                                                                                  decoration: BoxDecoration(
                                                                                                    color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                                    border: Border.all(
                                                                                                      color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                                    ),
                                                                                                  ),
                                                                                                  child: Row(
                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                    children: [
                                                                                                      Expanded(
                                                                                                        child: Column(
                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                          children: [
                                                                                                            Padding(
                                                                                                              padding: EdgeInsets.all(8),
                                                                                                              child: Builder(
                                                                                                                builder: (context) {
                                                                                                                  final dptLeadershipPositions = _model.stateDptLeadershipPositions.where((e) => e.dptId == stateDepartmentsIndex).toList();

                                                                                                                  return ListView.separated(
                                                                                                                    padding: EdgeInsets.zero,
                                                                                                                    shrinkWrap: true,
                                                                                                                    scrollDirection: Axis.vertical,
                                                                                                                    itemCount: dptLeadershipPositions.length,
                                                                                                                    separatorBuilder: (_, __) => SizedBox(height: 12),
                                                                                                                    itemBuilder: (context, dptLeadershipPositionsIndex) {
                                                                                                                      final dptLeadershipPositionsItem = dptLeadershipPositions[dptLeadershipPositionsIndex];
                                                                                                                      return Container(
                                                                                                                        decoration: BoxDecoration(
                                                                                                                          color: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                                          borderRadius: BorderRadius.circular(8),
                                                                                                                        ),
                                                                                                                        child: Column(
                                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                                          children: [
                                                                                                                            Padding(
                                                                                                                              padding: EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                                                                                                                              child: Row(
                                                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                                                children: [
                                                                                                                                  Expanded(
                                                                                                                                    child: Text(
                                                                                                                                      dptLeadershipPositionsItem.positionName.maybeHandleOverflow(
                                                                                                                                        maxChars: 20,
                                                                                                                                      ),
                                                                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                                            font: GoogleFonts.inter(
                                                                                                                                              fontWeight: FontWeight.normal,
                                                                                                                                              fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                            ),
                                                                                                                                            color: FlutterFlowTheme.of(context).primaryText,
                                                                                                                                            fontSize: 14,
                                                                                                                                            letterSpacing: 0.0,
                                                                                                                                            fontWeight: FontWeight.normal,
                                                                                                                                            fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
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
                                                                                                                                          var confirmDialogResponse = await showDialog<bool>(
                                                                                                                                                context: context,
                                                                                                                                                builder: (alertDialogContext) {
                                                                                                                                                  return AlertDialog(
                                                                                                                                                    title: Text('Deleting leadership position'),
                                                                                                                                                    content: Text('Users in this position won\'t be saved'),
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
                                                                                                                                            _model.removeFromStateDptLeadershipPositions(dptLeadershipPositionsItem);
                                                                                                                                            safeSetState(() {});
                                                                                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                                                                              SnackBar(
                                                                                                                                                content: Text(
                                                                                                                                                  'Position deleted',
                                                                                                                                                  style: TextStyle(
                                                                                                                                                    color: FlutterFlowTheme.of(context).success,
                                                                                                                                                  ),
                                                                                                                                                ),
                                                                                                                                                duration: Duration(milliseconds: 2000),
                                                                                                                                                backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                                                              ),
                                                                                                                                            );
                                                                                                                                          }
                                                                                                                                        },
                                                                                                                                        child: Icon(
                                                                                                                                          Icons.delete_forever,
                                                                                                                                          color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                                          size: 20,
                                                                                                                                        ),
                                                                                                                                      ),
                                                                                                                                      Builder(
                                                                                                                                        builder: (context) => InkWell(
                                                                                                                                          splashColor: Colors.transparent,
                                                                                                                                          focusColor: Colors.transparent,
                                                                                                                                          hoverColor: Colors.transparent,
                                                                                                                                          highlightColor: Colors.transparent,
                                                                                                                                          onTap: () async {
                                                                                                                                            _model.validateNameState = true;
                                                                                                                                            if (_model.formKey.currentState == null || !_model.formKey.currentState!.validate()) {
                                                                                                                                              safeSetState(() => _model.validateNameState = false);
                                                                                                                                              return;
                                                                                                                                            }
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
                                                                                                                                                    child: LeadershipPositionWidget(
                                                                                                                                                      isEditingPageState: true,
                                                                                                                                                      isDbAction: false,
                                                                                                                                                      leadershipaiandex: dptLeadershipPositionsIndex,
                                                                                                                                                      leadershipPositionNme: dptLeadershipPositionsItem.positionName,
                                                                                                                                                      executeCellCreationPageActions: true,
                                                                                                                                                      buttonTextAction: 'Edit',
                                                                                                                                                      actionToCreateOnPageState: (leadershipPosition) async {},
                                                                                                                                                      actionToUpdateOnPageState: (index, positionName) async {
                                                                                                                                                        _model.updateStateDptLeadershipPositionsAtIndex(
                                                                                                                                                          index,
                                                                                                                                                          (e) => e..positionName = positionName,
                                                                                                                                                        );
                                                                                                                                                        safeSetState(() {});
                                                                                                                                                      },
                                                                                                                                                      actionCreateLeadershipPositionDB: (leadershipPosition) async {},
                                                                                                                                                      updatePositionNameDb: (positionName, leadershipPositionId) async {},
                                                                                                                                                    ),
                                                                                                                                                  ),
                                                                                                                                                );
                                                                                                                                              },
                                                                                                                                            );

                                                                                                                                            safeSetState(() {});
                                                                                                                                          },
                                                                                                                                          child: Icon(
                                                                                                                                            Icons.edit,
                                                                                                                                            color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                                            size: 20,
                                                                                                                                          ),
                                                                                                                                        ),
                                                                                                                                      ),
                                                                                                                                    ].divide(SizedBox(width: 10)),
                                                                                                                                  ),
                                                                                                                                  Row(
                                                                                                                                    mainAxisSize: MainAxisSize.max,
                                                                                                                                    children: [
                                                                                                                                      Builder(
                                                                                                                                        builder: (context) => InkWell(
                                                                                                                                          splashColor: Colors.transparent,
                                                                                                                                          focusColor: Colors.transparent,
                                                                                                                                          hoverColor: Colors.transparent,
                                                                                                                                          highlightColor: Colors.transparent,
                                                                                                                                          onTap: () async {
                                                                                                                                            await showDialog(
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
                                                                                                                                                    child: SelectLeaderWidget(
                                                                                                                                                      positionName: dptLeadershipPositionsItem.positionName,
                                                                                                                                                      leardershipIndex: dptLeadershipPositionsIndex,
                                                                                                                                                      isLocalChurch: false,
                                                                                                                                                      isState: true,
                                                                                                                                                      stateId: _model.stateId,
                                                                                                                                                      isUpdate: false,
                                                                                                                                                      action: (selectedLeader) async {
                                                                                                                                                        _model.addToStateDptLeaders(selectedLeader);
                                                                                                                                                        safeSetState(() {});
                                                                                                                                                      },
                                                                                                                                                      addLeaderToTable: (leadershipId, userId) async {},
                                                                                                                                                    ),
                                                                                                                                                  ),
                                                                                                                                                );
                                                                                                                                              },
                                                                                                                                            );
                                                                                                                                          },
                                                                                                                                          child: AnimatedDefaultTextStyle(
                                                                                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                                                  font: GoogleFonts.inter(
                                                                                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                                  ),
                                                                                                                                                  color: FlutterFlowTheme.of(context).primary,
                                                                                                                                                  fontSize: 16,
                                                                                                                                                  letterSpacing: 0.0,
                                                                                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                                ),
                                                                                                                                            duration: Duration(milliseconds: 600),
                                                                                                                                            curve: Curves.easeIn,
                                                                                                                                            child: Text(
                                                                                                                                              FFLocalizations.of(context).getText(
                                                                                                                                                'nsi1ijrt' /* Add */,
                                                                                                                                              ),
                                                                                                                                            ),
                                                                                                                                          ),
                                                                                                                                        ),
                                                                                                                                      ),
                                                                                                                                    ],
                                                                                                                                  ),
                                                                                                                                ].divide(SizedBox(width: 10)),
                                                                                                                              ),
                                                                                                                            ),
                                                                                                                            Padding(
                                                                                                                              padding: EdgeInsets.all(12),
                                                                                                                              child: Container(
                                                                                                                                decoration: BoxDecoration(
                                                                                                                                  borderRadius: BorderRadius.circular(8),
                                                                                                                                  border: Border.all(
                                                                                                                                    color: FlutterFlowTheme.of(context).lineColor,
                                                                                                                                  ),
                                                                                                                                ),
                                                                                                                                child: Row(
                                                                                                                                  mainAxisSize: MainAxisSize.max,
                                                                                                                                  children: [
                                                                                                                                    Expanded(
                                                                                                                                      child: Container(
                                                                                                                                        width: double.infinity,
                                                                                                                                        color: Color(0x00000000),
                                                                                                                                        child: ExpandableNotifier(
                                                                                                                                          initialExpanded: true,
                                                                                                                                          child: ExpandablePanel(
                                                                                                                                            header: Padding(
                                                                                                                                              padding: EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
                                                                                                                                              child: Text(
                                                                                                                                                valueOrDefault<String>(
                                                                                                                                                  'Selected  ${dptLeadershipPositionsItem.positionName}',
                                                                                                                                                  'Selected Leader',
                                                                                                                                                ),
                                                                                                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                                                                                      font: GoogleFonts.inter(
                                                                                                                                                        fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                                        fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                                      ),
                                                                                                                                                      color: FlutterFlowTheme.of(context).lebelText,
                                                                                                                                                      fontSize: 14,
                                                                                                                                                      letterSpacing: 0.0,
                                                                                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                                                                                    ),
                                                                                                                                              ),
                                                                                                                                            ),
                                                                                                                                            collapsed: Container(
                                                                                                                                              width: MediaQuery.sizeOf(context).width,
                                                                                                                                              height: 1,
                                                                                                                                              decoration: BoxDecoration(
                                                                                                                                                color: FlutterFlowTheme.of(context).secondaryBackground,
                                                                                                                                              ),
                                                                                                                                            ),
                                                                                                                                            expanded: Padding(
                                                                                                                                              padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 8),
                                                                                                                                              child: Column(
                                                                                                                                                mainAxisSize: MainAxisSize.max,
                                                                                                                                                children: [
                                                                                                                                                  Builder(
                                                                                                                                                    builder: (context) {
                                                                                                                                                      final selecteddptLeaders = _model.stateDptLeaders.where((e) => e.leadershipPositionIndex == dptLeadershipPositionsIndex).toList();
                                                                                                                                                      if (selecteddptLeaders.isEmpty) {
                                                                                                                                                        return Center(
                                                                                                                                                          child: EmptyListsimpleWidget(),
                                                                                                                                                        );
                                                                                                                                                      }

                                                                                                                                                      return ListView.separated(
                                                                                                                                                        padding: EdgeInsets.fromLTRB(
                                                                                                                                                          0,
                                                                                                                                                          0,
                                                                                                                                                          0,
                                                                                                                                                          16,
                                                                                                                                                        ),
                                                                                                                                                        shrinkWrap: true,
                                                                                                                                                        scrollDirection: Axis.vertical,
                                                                                                                                                        itemCount: selecteddptLeaders.length,
                                                                                                                                                        separatorBuilder: (_, __) => SizedBox(height: 10),
                                                                                                                                                        itemBuilder: (context, selecteddptLeadersIndex) {
                                                                                                                                                          final selecteddptLeadersItem = selecteddptLeaders[selecteddptLeadersIndex];
                                                                                                                                                          return Padding(
                                                                                                                                                            padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 0),
                                                                                                                                                            child: Row(
                                                                                                                                                              mainAxisSize: MainAxisSize.max,
                                                                                                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                                                                                                                              children: [
                                                                                                                                                                Expanded(
                                                                                                                                                                  child: Padding(
                                                                                                                                                                    padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
                                                                                                                                                                    child: Column(
                                                                                                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                                                                                                      crossAxisAlignment: CrossAxisAlignment.end,
                                                                                                                                                                      children: [
                                                                                                                                                                        Row(
                                                                                                                                                                          mainAxisSize: MainAxisSize.max,
                                                                                                                                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                                                                                          children: [
                                                                                                                                                                            Expanded(
                                                                                                                                                                              child: UserProfileWithoutRolesWidget(
                                                                                                                                                                                key: Key('Keysup_${selecteddptLeadersIndex}_of_${selecteddptLeaders.length}'),
                                                                                                                                                                                userId: selecteddptLeadersItem.userId,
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
                                                                                                                                                                                    var confirmDialogResponse = await showDialog<bool>(
                                                                                                                                                                                          context: context,
                                                                                                                                                                                          builder: (alertDialogContext) {
                                                                                                                                                                                            return AlertDialog(
                                                                                                                                                                                              title: Text('Removing Leader'),
                                                                                                                                                                                              content: Text('Do you want to remove leader?'),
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
                                                                                                                                                                                      _model.removeFromStateDptLeaders(selecteddptLeadersItem);
                                                                                                                                                                                      safeSetState(() {});
                                                                                                                                                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                                                                                                                                                        SnackBar(
                                                                                                                                                                                          content: Text(
                                                                                                                                                                                            '${dptLeadershipPositionsItem.positionName}, removed',
                                                                                                                                                                                            style: TextStyle(
                                                                                                                                                                                              color: FlutterFlowTheme.of(context).success,
                                                                                                                                                                                            ),
                                                                                                                                                                                          ),
                                                                                                                                                                                          duration: Duration(milliseconds: 2000),
                                                                                                                                                                                          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                                                                                                                                                                                        ),
                                                                                                                                                                                      );
                                                                                                                                                                                    }
                                                                                                                                                                                  },
                                                                                                                                                                                  child: Icon(
                                                                                                                                                                                    Icons.close,
                                                                                                                                                                                    color: FlutterFlowTheme.of(context).offblack,
                                                                                                                                                                                    size: 24,
                                                                                                                                                                                  ),
                                                                                                                                                                                ),
                                                                                                                                                                              ],
                                                                                                                                                                            ),
                                                                                                                                                                          ].divide(SizedBox(width: 8)),
                                                                                                                                                                        ),
                                                                                                                                                                      ],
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
                                                                                                                                            theme: ExpandableThemeData(
                                                                                                                                              tapHeaderToExpand: true,
                                                                                                                                              tapBodyToExpand: false,
                                                                                                                                              tapBodyToCollapse: false,
                                                                                                                                              headerAlignment: ExpandablePanelHeaderAlignment.center,
                                                                                                                                              hasIcon: true,
                                                                                                                                              iconColor: FlutterFlowTheme.of(context).secondary,
                                                                                                                                            ),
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
                                                                                                                      );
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
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                    theme: ExpandableThemeData(
                                                                                      tapHeaderToExpand: true,
                                                                                      tapBodyToExpand: false,
                                                                                      tapBodyToCollapse: false,
                                                                                      headerAlignment: ExpandablePanelHeaderAlignment.center,
                                                                                      hasIcon: true,
                                                                                      iconColor: FlutterFlowTheme.of(context).offblack,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ].divide(SizedBox(
                                                                        height:
                                                                            10)),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      })
                                                          .divide(SizedBox(
                                                              height: 12))
                                                          .addToEnd(SizedBox(
                                                              height: 100)),
                                                    );
                                                  },
                                                ),
                                              ),
                                              theme: ExpandableThemeData(
                                                tapHeaderToExpand: true,
                                                tapBodyToExpand: false,
                                                tapBodyToCollapse: false,
                                                headerAlignment:
                                                    ExpandablePanelHeaderAlignment
                                                        .center,
                                                hasIcon: true,
                                                iconColor:
                                                    FlutterFlowTheme.of(context)
                                                        .offblack,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ]
                                    .divide(SizedBox(height: 16))
                                    .addToEnd(SizedBox(height: 32)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: 770,
                  ),
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        FFButtonWidget(
                          onPressed: () {
                            print('Button pressed ...');
                          },
                          text: FFLocalizations.of(context).getText(
                            'y5l4blft' /* Submit form */,
                          ),
                          options: FFButtonOptions(
                            height: 40,
                            padding:
                                EdgeInsetsDirectional.fromSTEB(24, 0, 24, 0),
                            iconPadding:
                                EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                            color: FlutterFlowTheme.of(context).primary,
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
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .fontStyle,
                                ),
                            elevation: 3,
                            borderSide: BorderSide(
                              color: Colors.transparent,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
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
    );
  }
}
