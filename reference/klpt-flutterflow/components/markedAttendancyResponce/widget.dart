import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'marked_attendancy_responce_model.dart';
export 'marked_attendancy_responce_model.dart';

class MarkedAttendancyResponceWidget extends StatefulWidget {
  const MarkedAttendancyResponceWidget({
    super.key,
    this.responce,
  });

  final int? responce;

  @override
  State<MarkedAttendancyResponceWidget> createState() =>
      _MarkedAttendancyResponceWidgetState();
}

class _MarkedAttendancyResponceWidgetState
    extends State<MarkedAttendancyResponceWidget> {
  late MarkedAttendancyResponceModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MarkedAttendancyResponceModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional(1, -1),
      children: [
        Padding(
          padding: EdgeInsets.all(2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: FlutterFlowDropDown<int>(
                  controller: _model.dropDownValueController ??=
                      FormFieldController<int>(
                    _model.dropDownValue ??= widget!.responce,
                  ),
                  options: List<int>.from([1, 2, 3]),
                  optionLabels: [
                    FFLocalizations.of(context).getText(
                      '8oi2ipnd' /* Attended */,
                    ),
                    FFLocalizations.of(context).getText(
                      '3qrgsr6l' /* Permission */,
                    ),
                    FFLocalizations.of(context).getText(
                      'kmf4u35w' /* Not Attended */,
                    )
                  ],
                  onChanged: (val) =>
                      safeSetState(() => _model.dropDownValue = val),
                  width: 120,
                  height: 35,
                  textStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                          fontStyle:
                              FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                        ),
                        fontSize: 11,
                        letterSpacing: 0.0,
                        fontWeight: FontWeight.normal,
                        fontStyle:
                            FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                      ),
                  icon: Icon(
                    Icons.task_alt,
                    color: FlutterFlowTheme.of(context).success,
                    size: 18,
                  ),
                  fillColor: FlutterFlowTheme.of(context).secondaryBackground,
                  elevation: 2,
                  borderColor: Colors.transparent,
                  borderWidth: 0,
                  borderRadius: 8,
                  margin: EdgeInsetsDirectional.fromSTEB(8, 0, 16, 0),
                  hidesUnderline: true,
                  disabled: _model.fixed == 1,
                  isOverButton: false,
                  isSearchable: false,
                  isMultiSelect: false,
                  labelText: FFLocalizations.of(context).getText(
                    '2pey8t9h' /*  */,
                  ),
                  labelTextStyle: FlutterFlowTheme.of(context)
                      .labelMedium
                      .override(
                        font: GoogleFonts.inter(
                          fontWeight: FlutterFlowTheme.of(context)
                              .labelMedium
                              .fontWeight,
                          fontStyle: FlutterFlowTheme.of(context)
                              .labelMedium
                              .fontStyle,
                        ),
                        letterSpacing: 0.0,
                        fontWeight:
                            FlutterFlowTheme.of(context).labelMedium.fontWeight,
                        fontStyle:
                            FlutterFlowTheme.of(context).labelMedium.fontStyle,
                      ),
                ),
              ),
            ].divide(SizedBox(width: 2)),
          ),
        ),
      ],
    );
  }
}
