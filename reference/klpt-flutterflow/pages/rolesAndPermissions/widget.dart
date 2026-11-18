import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'roles_and_permissions_model.dart';
export 'roles_and_permissions_model.dart';

class RolesAndPermissionsWidget extends StatefulWidget {
  const RolesAndPermissionsWidget({
    super.key,
    required this.organizationLevelId,
    required this.scopeEnityId,
  });

  final int? organizationLevelId;
  final int? scopeEnityId;

  static String routeName = 'rolesAndPermissions';
  static String routePath = 'rolesAndPermissions';

  @override
  State<RolesAndPermissionsWidget> createState() =>
      _RolesAndPermissionsWidgetState();
}

class _RolesAndPermissionsWidgetState extends State<RolesAndPermissionsWidget> {
  late RolesAndPermissionsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RolesAndPermissionsModel());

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
                child: custom_widgets.ManageRolesAndPermissions(
                  width: double.infinity,
                  height: double.infinity,
                  userId: FFAppState().authUser.id,
                  organizationLevelId: widget!.organizationLevelId!,
                  entityScopeId: widget!.scopeEnityId!,
                  primaryColor: FlutterFlowTheme.of(context).primary,
                  secondaryColor: FlutterFlowTheme.of(context).secondary,
                  primaryBackgroundColor:
                      FlutterFlowTheme.of(context).primaryBackground,
                  secondaryBackgroundColor:
                      FlutterFlowTheme.of(context).secondaryBackground,
                  userPermissions: FFAppState()
                      .userPermissions
                      .where((e) =>
                          (e.organizationLevelId ==
                              widget!.organizationLevelId) &&
                          (e.scopeEntityId == widget!.scopeEnityId))
                      .toList()
                      .firstOrNull,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
