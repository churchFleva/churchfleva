import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'commitment_staus_model.dart';
export 'commitment_staus_model.dart';

class CommitmentStausWidget extends StatefulWidget {
  const CommitmentStausWidget({super.key});

  @override
  State<CommitmentStausWidget> createState() => _CommitmentStausWidgetState();
}

class _CommitmentStausWidgetState extends State<CommitmentStausWidget> {
  late CommitmentStausModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CommitmentStausModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EvangelismCommitmentStatusRow>>(
      future: EvangelismCommitmentStatusTable().queryRows(
        queryFn: (q) => q,
      ),
      builder: (context, snapshot) {
        // Customize what your widget looks like when it's loading.
        if (!snapshot.hasData) {
          return Center(
            child: SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white,
                ),
              ),
            ),
          );
        }
        List<EvangelismCommitmentStatusRow>
            dropDownEvangelismCommitmentStatusRowList = snapshot.data!;

        return FlutterFlowDropDown<int>(
          controller: _model.dropDownValueController ??=
              FormFieldController<int>(
            _model.dropDownValue ??= 1,
          ),
          options: List<int>.from(dropDownEvangelismCommitmentStatusRowList
              .map((e) => e.id)
              .toList()),
          optionLabels: dropDownEvangelismCommitmentStatusRowList
              .map((e) => e.name)
              .withoutNulls
              .toList(),
          onChanged: (val) => safeSetState(() => _model.dropDownValue = val),
          width: 120,
          height: 50,
          textStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                font: GoogleFonts.inter(
                  fontWeight:
                      FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                ),
                color: FlutterFlowTheme.of(context).offblack,
                letterSpacing: 0.0,
                fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
              ),
          hintText: FFLocalizations.of(context).getText(
            '22o9ac4r' /* All */,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: FlutterFlowTheme.of(context).secondary,
            size: 24,
          ),
          fillColor: FlutterFlowTheme.of(context).primaryBackground,
          elevation: 2,
          borderColor: FlutterFlowTheme.of(context).lineColor,
          borderWidth: 2,
          borderRadius: 8,
          margin: EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
          hidesUnderline: true,
          isOverButton: true,
          isSearchable: false,
          isMultiSelect: false,
          labelText: FFLocalizations.of(context).getText(
            'z3iwdapf' /* Commitment Status */,
          ),
          labelTextStyle: FlutterFlowTheme.of(context).labelMedium.override(
                font: GoogleFonts.inter(
                  fontWeight:
                      FlutterFlowTheme.of(context).labelMedium.fontWeight,
                  fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                ),
                color: FlutterFlowTheme.of(context).offblack,
                letterSpacing: 0.0,
                fontWeight: FlutterFlowTheme.of(context).labelMedium.fontWeight,
                fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
              ),
        );
      },
    );
  }
}
