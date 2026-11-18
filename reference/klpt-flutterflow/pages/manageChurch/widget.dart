import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'manage_church_model.dart';
export 'manage_church_model.dart';

class ManageChurchWidget extends StatefulWidget {
  const ManageChurchWidget({
    super.key,
    this.scopeEntityId,
  });

  final int? scopeEntityId;

  static String routeName = 'manageChurch';
  static String routePath = 'manageChurch';

  @override
  State<ManageChurchWidget> createState() => _ManageChurchWidgetState();
}

class _ManageChurchWidgetState extends State<ManageChurchWidget> {
  late ManageChurchModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ManageChurchModel());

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
                child: custom_widgets.ManageChurch(
                  width: double.infinity,
                  height: double.infinity,
                  churchId: FFAppState().authUser.currentChurchId,
                  userId: FFAppState().authUser.id,
                  supabaseUrl: FFAppConstants.supabaseUrl,
                  supabasePublicKey: FFAppConstants.supabasePublicKey,
                  bucketName: 'images',
                  filePath: 'all',
                  primaryColor: FlutterFlowTheme.of(context).primary,
                  secondaryColor: FlutterFlowTheme.of(context).secondary,
                  primaryBackgroundColor:
                      FlutterFlowTheme.of(context).primaryBackground,
                  secondaryBackgroundColor:
                      FlutterFlowTheme.of(context).secondaryBackground,
                  marriedId: 3,
                  verifiedBadge: Icon(
                    Icons.verified_sharp,
                    color: FlutterFlowTheme.of(context).primary,
                    size: 16,
                  ),
                  seniorPastorBadge: Icon(
                    Icons.verified_user,
                    color: FlutterFlowTheme.of(context).primary,
                    size: 16,
                  ),
                  userPermissions: FFAppState()
                      .userPermissions
                      .where((e) => e.organizationLevelId == 1)
                      .toList()
                      .firstOrNull,
                  onclickUser: (userId) async {},
                  onclickStatesExplore: (userStateId) async {},
                  onclickNational: () async {},
                  onManageRolesAndPermissions: () async {
                    context.pushNamed(
                      RolesAndPermissionsWidget.routeName,
                      queryParameters: {
                        'organizationLevelId': serializeParam(
                          1,
                          ParamType.int,
                        ),
                        'scopeEnityId': serializeParam(
                          FFAppState().authUser.currentChurchId,
                          ParamType.int,
                        ),
                      }.withoutNulls,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
