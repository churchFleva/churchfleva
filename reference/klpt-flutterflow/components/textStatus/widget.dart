import '/components/text_status_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'text_status_model.dart';
export 'text_status_model.dart';

class TextStatusWidget extends StatefulWidget {
  const TextStatusWidget({super.key});

  @override
  State<TextStatusWidget> createState() => _TextStatusWidgetState();
}

class _TextStatusWidgetState extends State<TextStatusWidget> {
  late TextStatusModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => TextStatusModel());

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
          child: wrapWithModel(
            model: _model.textStatusModel1,
            updateCallback: () => safeSetState(() {}),
            child: TextStatusWidget(),
          ),
        ),
        Expanded(
          child: wrapWithModel(
            model: _model.textStatusModel2,
            updateCallback: () => safeSetState(() {}),
            child: TextStatusWidget(),
          ),
        ),
      ],
    );
  }
}
