import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'manage_member_model.dart';
export 'manage_member_model.dart';

class ManageMemberWidget extends StatefulWidget {
  const ManageMemberWidget({
    super.key,
    required this.uid,
    this.userName,
    required this.hasApp,
    required this.fname,
    this.middleName,
    required this.lName,
    this.dob,
    this.doa,
    this.address,
    this.email,
    this.phone,
    this.dpts,
    this.otherHobbies,
    this.otherTalents,
    this.grps,
    this.family,
    this.profileBio,
    this.profileImage,
    this.otherDescription,
    this.cell,
    this.otherOccupations,
    required this.stateId,
    required this.churchId,
    this.viewEducation,
    this.viewMarotalStatus,
    this.viewEmploStatus,
    this.viewHobbies,
    this.viewTalents,
    this.viewOccupation,
    this.hobbiesId,
    this.talentsId,
    this.employmentStatusID,
    this.ageGroupId,
    this.maritalStatusID,
    this.genderId,
    this.educationLevelID,
    this.occupationId,
    required this.isPastor,
  });

  final String? uid;
  final String? userName;
  final bool? hasApp;
  final String? fname;
  final String? middleName;
  final String? lName;
  final DateTime? dob;
  final DateTime? doa;
  final String? address;
  final String? email;
  final String? phone;
  final List<String>? dpts;
  final List<String>? otherHobbies;
  final List<String>? otherTalents;
  final List<String>? grps;
  final String? family;
  final String? profileBio;
  final String? profileImage;
  final String? otherDescription;
  final String? cell;
  final List<String>? otherOccupations;
  final int? stateId;
  final int? churchId;
  final int? viewEducation;
  final int? viewMarotalStatus;
  final int? viewEmploStatus;
  final int? viewHobbies;
  final int? viewTalents;
  final int? viewOccupation;
  final List<int>? hobbiesId;
  final List<int>? talentsId;
  final int? employmentStatusID;
  final int? ageGroupId;
  final int? maritalStatusID;
  final int? genderId;
  final int? educationLevelID;
  final List<int>? occupationId;
  final bool? isPastor;

  @override
  State<ManageMemberWidget> createState() => _ManageMemberWidgetState();
}

class _ManageMemberWidgetState extends State<ManageMemberWidget> {
  late ManageMemberModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ManageMemberModel());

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

    return Padding(
      padding: EdgeInsets.all(16),
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
          boxShadow: [
            BoxShadow(
              blurRadius: 4,
              color: Color(0x33000000),
              offset: Offset(
                0,
                2,
              ),
            )
          ],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 12),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(8),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
                      child: Text(
                        FFLocalizations.of(context).getText(
                          'olsruuqi' /* Options */,
                        ),
                        textAlign: TextAlign.start,
                        style:
                            FlutterFlowTheme.of(context).labelMedium.override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .labelMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .labelMedium
                                        .fontStyle,
                                  ),
                                  fontSize: 16,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .labelMedium
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .labelMedium
                                      .fontStyle,
                                ),
                      ),
                    ),
                    FlutterFlowIconButton(
                      borderColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                      borderRadius: 20,
                      borderWidth: 1,
                      buttonSize: 35,
                      fillColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                      icon: Icon(
                        Icons.close,
                        color: FlutterFlowTheme.of(context).primaryText,
                        size: 20,
                      ),
                      onPressed: () async {
                        context.safePop();
                      },
                    ),
                  ],
                ),
              ),
              if (widget!.hasApp == false)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(0, 12, 0, 0),
                  child: Material(
                    color: Colors.transparent,
                    elevation: 2,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).primaryBackground,
                        border: Border.all(
                          color:
                              FlutterFlowTheme.of(context).secondaryBackground,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            FlutterFlowIconButton(
                              borderColor: FlutterFlowTheme.of(context).primary,
                              borderRadius: 20,
                              borderWidth: 1,
                              buttonSize: 35,
                              fillColor: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                              icon: Icon(
                                Icons.edit,
                                color: FlutterFlowTheme.of(context).primaryText,
                                size: 20,
                              ),
                              onPressed: () async {
                                context.pushNamed(
                                  EditProfileWidget.routeName,
                                  queryParameters: {
                                    'image': serializeParam(
                                      widget!.profileImage,
                                      ParamType.String,
                                    ),
                                    'uid': serializeParam(
                                      widget!.uid,
                                      ParamType.String,
                                    ),
                                    'userName': serializeParam(
                                      widget!.userName,
                                      ParamType.String,
                                    ),
                                    'fname': serializeParam(
                                      widget!.fname,
                                      ParamType.String,
                                    ),
                                    'mname': serializeParam(
                                      widget!.middleName,
                                      ParamType.String,
                                    ),
                                    'lname': serializeParam(
                                      widget!.lName,
                                      ParamType.String,
                                    ),
                                    'phone': serializeParam(
                                      widget!.phone,
                                      ParamType.String,
                                    ),
                                    'email': serializeParam(
                                      widget!.email,
                                      ParamType.String,
                                    ),
                                    'address': serializeParam(
                                      widget!.address,
                                      ParamType.String,
                                    ),
                                    'dob': serializeParam(
                                      widget!.dob,
                                      ParamType.DateTime,
                                    ),
                                    'doa': serializeParam(
                                      widget!.doa,
                                      ParamType.DateTime,
                                    ),
                                    'otherOccupation': serializeParam(
                                      valueOrDefault<String>(
                                        functions.listToString(
                                            widget!.otherOccupations?.toList()),
                                        '...',
                                      ),
                                      ParamType.String,
                                    ),
                                    'cellSringedInt': serializeParam(
                                      widget!.cell,
                                      ParamType.String,
                                    ),
                                    'dptSringedInts': serializeParam(
                                      widget!.dpts,
                                      ParamType.String,
                                      isList: true,
                                    ),
                                    'grpSringedInts': serializeParam(
                                      widget!.grps,
                                      ParamType.String,
                                      isList: true,
                                    ),
                                    'otherTalentsGifts': serializeParam(
                                      functions.listToString(
                                          widget!.otherTalents?.toList()),
                                      ParamType.String,
                                    ),
                                    'otherHobbies': serializeParam(
                                      valueOrDefault<String>(
                                        functions.listToString(
                                            widget!.otherHobbies?.toList()),
                                        '...',
                                      ),
                                      ParamType.String,
                                    ),
                                    'profileBio': serializeParam(
                                      widget!.profileBio,
                                      ParamType.String,
                                    ),
                                    'otherDescription': serializeParam(
                                      widget!.otherDescription,
                                      ParamType.String,
                                    ),
                                    'viewMaritalStatus': serializeParam(
                                      widget!.viewMarotalStatus,
                                      ParamType.int,
                                    ),
                                    'viewEducationLevel': serializeParam(
                                      widget!.viewEducation,
                                      ParamType.int,
                                    ),
                                    'viewOccupation': serializeParam(
                                      widget!.viewOccupation,
                                      ParamType.int,
                                    ),
                                    'viewHobbies': serializeParam(
                                      widget!.viewHobbies,
                                      ParamType.int,
                                    ),
                                    'viewTalents': serializeParam(
                                      widget!.viewTalents,
                                      ParamType.int,
                                    ),
                                    'churchId': serializeParam(
                                      widget!.churchId,
                                      ParamType.int,
                                    ),
                                    'stateId': serializeParam(
                                      widget!.stateId,
                                      ParamType.int,
                                    ),
                                    'familyStringedInt': serializeParam(
                                      widget!.family,
                                      ParamType.String,
                                    ),
                                    'hobbiesId': serializeParam(
                                      widget!.hobbiesId,
                                      ParamType.int,
                                      isList: true,
                                    ),
                                    'talentsId': serializeParam(
                                      widget!.talentsId,
                                      ParamType.int,
                                      isList: true,
                                    ),
                                    'employmentStatusId': serializeParam(
                                      widget!.employmentStatusID,
                                      ParamType.int,
                                    ),
                                    'ageGrouoID': serializeParam(
                                      widget!.ageGroupId,
                                      ParamType.int,
                                    ),
                                    'maritalStatusId': serializeParam(
                                      widget!.maritalStatusID,
                                      ParamType.int,
                                    ),
                                    'genderId': serializeParam(
                                      widget!.genderId,
                                      ParamType.int,
                                    ),
                                    'educationLevelId': serializeParam(
                                      widget!.educationLevelID,
                                      ParamType.int,
                                    ),
                                    'occupationsId': serializeParam(
                                      widget!.occupationId,
                                      ParamType.int,
                                      isList: true,
                                    ),
                                    'isPastor': serializeParam(
                                      widget!.isPastor,
                                      ParamType.bool,
                                    ),
                                  }.withoutNulls,
                                );
                              },
                            ),
                            Expanded(
                              child: Padding(
                                padding:
                                    EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
                                child: Text(
                                  FFLocalizations.of(context).getText(
                                    'wnyeu3wr' /* Edit member's info */,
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
                                            .offblack,
                                        fontSize: 14,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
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
              FutureBuilder<List<RolesRow>>(
                future: RolesTable().queryRows(
                  queryFn: (q) => q.eqOrNull(
                    'church_id',
                    FFAppState().authUser.currentChurchId,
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
                  List<RolesRow> wrapWidgetRolesRowList = snapshot.data!;

                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).primaryBackground,
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: Padding(
                              padding:
                                  EdgeInsetsDirectional.fromSTEB(12, 0, 16, 0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Expanded(
                                    child: FlutterFlowDropDown<String>(
                                      controller:
                                          _model.dropDownValueController ??=
                                              FormFieldController<String>(
                                        _model.dropDownValue ??= '',
                                      ),
                                      options: List<String>.from(
                                          wrapWidgetRolesRowList
                                              .map((e) => e.id.toString())
                                              .toList()),
                                      optionLabels: wrapWidgetRolesRowList
                                          .map((e) => e.name)
                                          .toList(),
                                      onChanged: (val) => safeSetState(
                                          () => _model.dropDownValue = val),
                                      width: 300,
                                      height: 50,
                                      textStyle: FlutterFlowTheme.of(context)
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
                                                .offblack,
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
                                      hintText:
                                          FFLocalizations.of(context).getText(
                                        'ewiro21t' /* Asssign Role */,
                                      ),
                                      icon: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .secondary,
                                        size: 24,
                                      ),
                                      fillColor: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      elevation: 2,
                                      borderColor: FlutterFlowTheme.of(context)
                                          .lineColor,
                                      borderWidth: 2,
                                      borderRadius: 8,
                                      margin: EdgeInsetsDirectional.fromSTEB(
                                          16, 4, 16, 4),
                                      hidesUnderline: true,
                                      isOverButton: true,
                                      isSearchable: false,
                                      isMultiSelect: false,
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
                },
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  border: Border.all(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(12, 0, 16, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: FlutterFlowDropDown<String>(
                                  controller: _model.statuValueController ??=
                                      FormFieldController<String>(null),
                                  options: [
                                    FFLocalizations.of(context).getText(
                                      'mhy75p20' /* Option 1 */,
                                    )
                                  ],
                                  onChanged: (val) => safeSetState(
                                      () => _model.statuValue = val),
                                  width: 300,
                                  height: 50,
                                  textStyle: FlutterFlowTheme.of(context)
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
                                            .offblack,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontStyle,
                                      ),
                                  hintText: FFLocalizations.of(context).getText(
                                    '2qlxthex' /* Status */,
                                  ),
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color:
                                        FlutterFlowTheme.of(context).secondary,
                                    size: 24,
                                  ),
                                  fillColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  elevation: 2,
                                  borderColor:
                                      FlutterFlowTheme.of(context).lineColor,
                                  borderWidth: 2,
                                  borderRadius: 8,
                                  margin: EdgeInsetsDirectional.fromSTEB(
                                      16, 4, 16, 4),
                                  hidesUnderline: true,
                                  isOverButton: true,
                                  isSearchable: false,
                                  isMultiSelect: false,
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
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                ),
              ),
              Divider(
                thickness: 1,
                color: FlutterFlowTheme.of(context).offblack,
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(12, 4, 12, 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      FlutterFlowIconButton(
                        borderColor: FlutterFlowTheme.of(context).primary,
                        borderRadius: 20,
                        borderWidth: 1,
                        buttonSize: 35,
                        fillColor:
                            FlutterFlowTheme.of(context).primaryBackground,
                        icon: Icon(
                          Icons.delete_forever_sharp,
                          color: FlutterFlowTheme.of(context).primaryText,
                          size: 20,
                        ),
                        onPressed: () async {
                          var confirmDialogResponse = await showDialog<bool>(
                                context: context,
                                builder: (alertDialogContext) {
                                  return AlertDialog(
                                    title: Text(
                                        'You are about to delete   ${valueOrDefault<String>(
                                      widget!.userName,
                                      'Member',
                                    )}'),
                                    content: Text(
                                        'This will delete  all data associated with ${valueOrDefault<String>(
                                      widget!.userName,
                                      'Member',
                                    )}'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(
                                            alertDialogContext, false),
                                        child: Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(
                                            alertDialogContext, true),
                                        child: Text('Confirm'),
                                      ),
                                    ],
                                  );
                                },
                              ) ??
                              false;
                          if (confirmDialogResponse) {
                            await UsersTable().delete(
                              matchingRows: (rows) => rows.eqOrNull(
                                'id',
                                widget!.uid,
                              ),
                            );
                          } else {
                            context.safePop();
                          }

                          safeSetState(() {});
                        },
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
                          child: Text(
                            FFLocalizations.of(context).getText(
                              '3jgcetx0' /* Delete */,
                            ),
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .fontStyle,
                                  ),
                                  color: FlutterFlowTheme.of(context).error,
                                  fontSize: 16,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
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
            ],
          ),
        ),
      ),
    );
  }
}
