import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'text_status2_model.dart';
export 'text_status2_model.dart';

class TextStatus2Widget extends StatefulWidget {
  const TextStatus2Widget({super.key});

  @override
  State<TextStatus2Widget> createState() => _TextStatus2WidgetState();
}

class _TextStatus2WidgetState extends State<TextStatus2Widget> {
  late TextStatus2Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => TextStatus2Model());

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
      children: [
        Expanded(
          child: custom_widgets.TextEditor(
            width: double.infinity,
            height: double.infinity,
            maxLines: 10,
            maxCharacters: 700,
            initialText: FFLocalizations.of(context).getText(
              'p35rqxck' /* Write something... */,
            ),
            initialColor: FlutterFlowTheme.of(context).whiteAll,
            onEditCompleted: (editedText) async {},
          ),
        ),
      ],
    );
  }
}
