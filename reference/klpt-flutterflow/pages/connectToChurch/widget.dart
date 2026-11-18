import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'connect_to_church_model.dart';
export 'connect_to_church_model.dart';

class ConnectToChurchWidget extends StatefulWidget {
  const ConnectToChurchWidget({
    super.key,
    required this.states,
    required this.churches,
  });

  final List<StatesStruct>? states;
  final List<ChurchesStruct>? churches;

  static String routeName = 'connectToChurch';
  static String routePath = 'connectToChurch';

  @override
  State<ConnectToChurchWidget> createState() => _ConnectToChurchWidgetState();
}

class _ConnectToChurchWidgetState extends State<ConnectToChurchWidget> {
  late ConnectToChurchModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ConnectToChurchModel());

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
                child: custom_widgets.ConnectToChurch(
                  width: double.infinity,
                  height: double.infinity,
                  userId: FFAppState().authUser.id,
                  primaryColor: FlutterFlowTheme.of(context).primary,
                  secondaryColor: FlutterFlowTheme.of(context).secondary,
                  primaryBackgroundColor:
                      FlutterFlowTheme.of(context).primaryBackground,
                  secondaryBackgroundColor:
                      FlutterFlowTheme.of(context).primaryBackground,
                  states: widget!.states!,
                  churches: widget!.churches!,
                  verificationBadge: Icon(
                    Icons.verified_sharp,
                    color: FlutterFlowTheme.of(context).secondary,
                    size: 16,
                  ),
                  onComplete: (isChurchCreated, isUserSeniorPastor,
                      selectedChurchId, createdChurch) async {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
