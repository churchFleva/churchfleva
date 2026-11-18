import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'complete_user_registration_model.dart';
export 'complete_user_registration_model.dart';

class CompleteUserRegistrationWidget extends StatefulWidget {
  const CompleteUserRegistrationWidget({super.key});

  static String routeName = 'complete_user_registration';
  static String routePath = 'completeUserRegistration';

  @override
  State<CompleteUserRegistrationWidget> createState() =>
      _CompleteUserRegistrationWidgetState();
}

class _CompleteUserRegistrationWidgetState
    extends State<CompleteUserRegistrationWidget> {
  late CompleteUserRegistrationModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CompleteUserRegistrationModel());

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
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: custom_widgets.CompleteUserRegistration(
                  width: double.infinity,
                  height: double.infinity,
                  userId: FFAppState().authUser.id,
                  churchName: FFAppState().localChurch.name,
                  primaryColor: FlutterFlowTheme.of(context).primary,
                  secondaryColor: FlutterFlowTheme.of(context).secondary,
                  primaryBackgroundColor:
                      FlutterFlowTheme.of(context).primaryBackground,
                  secondaryBackgroundColor:
                      FlutterFlowTheme.of(context).secondaryBackground,
                  bucketName: 'users',
                  filePath: 'profile_pic',
                  supabasePublicKey: FFAppConstants.supabasePublicKey,
                  supabaseUrl: FFAppConstants.supabaseUrl,
                  marriedStatus: 3,
                  availableUsersDetails: FFAppState().authUser,
                  cellList: FFAppState().cells,
                  educationLevels: FFAppState().educationLevel,
                  skills: FFAppState().skills,
                  gifts: FFAppState().gifts,
                  occupations: FFAppState().occupations,
                  talents: FFAppState().talents,
                  gender: FFAppState().gender,
                  maritalStatus: FFAppState().maritalStatus,
                  employmentStatus: FFAppState().employmentStatus,
                  hobbies: FFAppState().hobbies,
                  privacyEntities: FFAppState().privacyEntity,
                  privacyLevels: FFAppState().privacyLevel,
                  departmentList: FFAppState().departments,
                  groupList: FFAppState().groups,
                  families: FFAppState().families,
                  ageGroups: FFAppState().ageGroup,
                  onSave: (usersData,
                      departmentsId,
                      groupsId,
                      cellId,
                      userEmployments,
                      userCustomEmployment,
                      userEducation,
                      userCustomTalents,
                      userCustomGifts,
                      userCustomSkills,
                      createdFamily,
                      familyMembers,
                      userCustomHobbies,
                      userPrivacySettings) async {},
                  onComplete: () async {
                    context.pushNamed(HomePageWidget.routeName);
                  },
                ),
              ),
            ].divide(SizedBox(height: 12)),
          ),
        ),
      ),
    );
  }
}
