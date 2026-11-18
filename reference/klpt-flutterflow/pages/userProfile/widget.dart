import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'user_profile_model.dart';
export 'user_profile_model.dart';

class UserProfileWidget extends StatefulWidget {
  const UserProfileWidget({super.key});

  static String routeName = 'userProfile';
  static String routePath = 'userProfile';

  @override
  State<UserProfileWidget> createState() => _UserProfileWidgetState();
}

class _UserProfileWidgetState extends State<UserProfileWidget> {
  late UserProfileModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UserProfileModel());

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
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  child: custom_widgets.UserProfile(
                    width: double.infinity,
                    height: double.infinity,
                    userId: FFAppState().authUser.id,
                    primaryColor: FlutterFlowTheme.of(context).primary,
                    secondaryColor: FlutterFlowTheme.of(context).secondary,
                    primaryBackground:
                        FlutterFlowTheme.of(context).primaryBackground,
                    secondaryBackground:
                        FlutterFlowTheme.of(context).secondaryBackground,
                    supabaseUrl: FFAppConstants.supabaseUrl,
                    supabasePublicKey: FFAppConstants.supabasePublicKey,
                    bucketName: 'all',
                    filePath: 'image',
                    churchId: FFAppState().authUser.currentChurchId,
                    currentUserId: FFAppState().authUser.id,
                    skills: FFAppState().skills,
                    maritalStatus: FFAppState().maritalStatus,
                    gender: FFAppState().gender,
                    hobbies: FFAppState().hobbies,
                    talents: FFAppState().talents,
                    educationLevel: FFAppState().educationLevel,
                    occupation: FFAppState().occupations,
                    employmentStatus: FFAppState().employmentStatus,
                    ageGroups: FFAppState().ageGroup,
                    seniorPastorBadge: Icon(
                      Icons.verified_user,
                      color: FlutterFlowTheme.of(context).primary,
                      size: 16,
                    ),
                    verifiedBadge: Icon(
                      Icons.verified_sharp,
                      color: FlutterFlowTheme.of(context).primary,
                      size: 16,
                    ),
                    marriedID: 3,
                    gifts: FFAppState().gifts,
                    onClickChat: (userId) async {},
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
