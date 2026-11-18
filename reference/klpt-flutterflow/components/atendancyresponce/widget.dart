import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'atendancyresponce_model.dart';
export 'atendancyresponce_model.dart';

class AtendancyresponceWidget extends StatefulWidget {
  const AtendancyresponceWidget({
    super.key,
    this.dropDownCallBack,
  });

  final Future Function()? dropDownCallBack;

  @override
  State<AtendancyresponceWidget> createState() =>
      _AtendancyresponceWidgetState();
}

class _AtendancyresponceWidgetState extends State<AtendancyresponceWidget> {
  late AtendancyresponceModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AtendancyresponceModel());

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
                      FormFieldController<int>(null),
                  options: List<int>.from([1, 2, 3]),
                  optionLabels: [
                    FFLocalizations.of(context).getText(
                      'ovaq1m8u' /* Attended */,
                    ),
                    FFLocalizations.of(context).getText(
                      'bz5jigke' /* Permission */,
                    ),
                    FFLocalizations.of(context).getText(
                      '5wteh6vf' /* Not Attended */,
                    )
                  ],
                  onChanged: (val) async {
                    safeSetState(() => _model.dropDownValue = val);
                    _model.attendancyResponce = _model.dropDownValue;
                    safeSetState(() {});
                    await widget.dropDownCallBack?.call();
                  },
                  width: 120,
                  height: 45,
                  textStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                          fontStyle:
                              FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                        ),
                        letterSpacing: 0.0,
                        fontWeight: FontWeight.normal,
                        fontStyle:
                            FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                      ),
                  hintText: FFLocalizations.of(context).getText(
                    'u4kpc6fu' /* Select... */,
                  ),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: FlutterFlowTheme.of(context).secondary,
                    size: 24,
                  ),
                  fillColor: FlutterFlowTheme.of(context).secondaryBackground,
                  elevation: 2,
                  borderColor: Colors.transparent,
                  borderWidth: 0,
                  borderRadius: 8,
                  margin: EdgeInsetsDirectional.fromSTEB(8, 0, 16, 0),
                  hidesUnderline: true,
                  isOverButton: true,
                  isSearchable: false,
                  isMultiSelect: false,
                  labelText: FFLocalizations.of(context).getText(
                    'pnrdk8k7' /* Attendance responce */,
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
