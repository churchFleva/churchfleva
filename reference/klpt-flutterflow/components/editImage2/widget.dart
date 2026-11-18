import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'edit_image2_model.dart';
export 'edit_image2_model.dart';

class EditImage2Widget extends StatefulWidget {
  const EditImage2Widget({super.key});

  @override
  State<EditImage2Widget> createState() => _EditImage2WidgetState();
}

class _EditImage2WidgetState extends State<EditImage2Widget> {
  late EditImage2Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EditImage2Model());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 2,
                sigmaY: 2,
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SafeArea(
                  child: Container(
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    child: custom_widgets.EditImage2(
                      width: double.infinity,
                      height: double.infinity,
                      buttonsColor: FlutterFlowTheme.of(context).primary,
                      buttonFontsColor:
                          FlutterFlowTheme.of(context).secondaryText,
                      maxImages: 5,
                      showCaptionField: true,
                      editorAppBarColor: FlutterFlowTheme.of(context).primary,
                      editorBottomBarColor:
                          FlutterFlowTheme.of(context).primary,
                      editorThemeColor: FlutterFlowTheme.of(context).primary,
                      background:
                          FlutterFlowTheme.of(context).editorBackgroundColor,
                      onSend: (images, caption, blurhashes) async {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
