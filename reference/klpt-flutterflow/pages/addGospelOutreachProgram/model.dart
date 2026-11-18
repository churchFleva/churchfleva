import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'add_gospel_outreach_program_widget.dart'
    show AddGospelOutreachProgramWidget;
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AddGospelOutreachProgramModel
    extends FlutterFlowModel<AddGospelOutreachProgramWidget> {
  ///  Local state fields for this page.

  List<EvangelismProgrammeStruct> evangelismProgrammes = [];
  void addToEvangelismProgrammes(EvangelismProgrammeStruct item) =>
      evangelismProgrammes.add(item);
  void removeFromEvangelismProgrammes(EvangelismProgrammeStruct item) =>
      evangelismProgrammes.remove(item);
  void removeAtIndexFromEvangelismProgrammes(int index) =>
      evangelismProgrammes.removeAt(index);
  void insertAtIndexInEvangelismProgrammes(
          int index, EvangelismProgrammeStruct item) =>
      evangelismProgrammes.insert(index, item);
  void updateEvangelismProgrammesAtIndex(
          int index, Function(EvangelismProgrammeStruct) updateFn) =>
      evangelismProgrammes[index] = updateFn(evangelismProgrammes[index]);

  int? showSubProgrammeContainer;

  int index = 0;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for DropDown widget.
  int? dropDownValue;
  FormFieldController<int>? dropDownValueController;
  // State field(s) for programme widget.
  FocusNode? programmeFocusNode;
  TextEditingController? programmeTextController;
  String? Function(BuildContext, String?)? programmeTextControllerValidator;
  String? _programmeTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'pdj1cn7m' /* Please enter the patients full... */,
      );
    }

    return null;
  }

  // State field(s) for description widget.
  FocusNode? descriptionFocusNode;
  TextEditingController? descriptionTextController;
  String? Function(BuildContext, String?)? descriptionTextControllerValidator;
  // State field(s) for subProgramme widget.
  FocusNode? subProgrammeFocusNode;
  TextEditingController? subProgrammeTextController;
  String? Function(BuildContext, String?)? subProgrammeTextControllerValidator;
  // State field(s) for subProgrammeDescriptions widget.
  FocusNode? subProgrammeDescriptionsFocusNode;
  TextEditingController? subProgrammeDescriptionsTextController;
  String? Function(BuildContext, String?)?
      subProgrammeDescriptionsTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  EvangelismProgrammesRow? addProgramme;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  EvangelismSubProgrammesRow? addSubprogrammes;

  @override
  void initState(BuildContext context) {
    programmeTextControllerValidator = _programmeTextControllerValidator;
  }

  @override
  void dispose() {
    programmeFocusNode?.dispose();
    programmeTextController?.dispose();

    descriptionFocusNode?.dispose();
    descriptionTextController?.dispose();

    subProgrammeFocusNode?.dispose();
    subProgrammeTextController?.dispose();

    subProgrammeDescriptionsFocusNode?.dispose();
    subProgrammeDescriptionsTextController?.dispose();
  }
}
