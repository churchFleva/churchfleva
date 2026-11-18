import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'select_region_or_city_widget.dart' show SelectRegionOrCityWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SelectRegionOrCityModel
    extends FlutterFlowModel<SelectRegionOrCityWidget> {
  ///  Local state fields for this component.

  int? cityId;

  ///  State fields for stateful widgets in this component.

  // State field(s) for DropDown widget.
  int? dropDownValue;
  FormFieldController<int>? dropDownValueController;
  Stream<List<CitiesRow>>? dropDownSupabaseStream;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
