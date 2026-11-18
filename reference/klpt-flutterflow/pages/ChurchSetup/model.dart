import '/backend/supabase/supabase.dart';
import '/components/map_location_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_radio_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/request_manager.dart';

import '/index.dart';
import 'church_setup_widget.dart' show ChurchSetupWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ChurchSetupModel extends FlutterFlowModel<ChurchSetupWidget> {
  ///  Local state fields for this page.

  LatLng? churchMapLocattion;

  String? churchCode;

  double? lat = 0.0;

  double? long = 0.0;

  bool? mapUpdated;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_churchImage = false;
  FFUploadedFile uploadedLocalFile_churchImage =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  // State field(s) for ChurchName widget.
  FocusNode? churchNameFocusNode;
  TextEditingController? churchNameTextController;
  String? Function(BuildContext, String?)? churchNameTextControllerValidator;
  String? _churchNameTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'zm9yowlk' /* Field is required */,
      );
    }

    return null;
  }

  // State field(s) for ChurchStatus widget.
  FormFieldController<String>? churchStatusValueController;
  // State field(s) for State widget.
  String? stateValue;
  FormFieldController<String>? stateValueController;
  // State field(s) for Address widget.
  FocusNode? addressFocusNode;
  TextEditingController? addressTextController;
  String? Function(BuildContext, String?)? addressTextControllerValidator;
  // State field(s) for churchLocation widget.
  late ExpandableController churchLocationExpandableController;

  // State field(s) for AboutChurch widget.
  late ExpandableController aboutChurchExpandableController;

  // State field(s) for aboutChurch widget.
  FocusNode? aboutChurchFocusNode;
  TextEditingController? aboutChurchTextController;
  String? Function(BuildContext, String?)? aboutChurchTextControllerValidator;
  Stream<List<CellsRow>>? cellContainerSupabaseStream;
  // State field(s) for cell widget.
  String? cellValue;
  FormFieldController<String>? cellValueController;
  Stream<List<DepartmentsRow>>? dptContainerSupabaseStream;
  // State field(s) for dpt widget.
  String? dptValue;
  FormFieldController<String>? dptValueController;
  Stream<List<GroupsRow>>? groupContainerSupabaseStream;
  // State field(s) for Grp widget.
  String? grpValue;
  FormFieldController<String>? grpValueController;
  Stream<List<FamiliesRow>>? familyContainerSupabaseStream;
  // State field(s) for Families widget.
  String? familiesValue;
  FormFieldController<String>? familiesValueController;
  // Stores action output result for [Backend Call - Query Rows] action in Button widget.
  List<StatesRow>? getStateId;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<ChurchesRow>? updateChurchInfo;

  /// Query cache managers for this widget.

  final _statesManager = FutureRequestManager<List<StatesRow>>();
  Future<List<StatesRow>> states({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Future<List<StatesRow>> Function() requestFn,
  }) =>
      _statesManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearStatesCache() => _statesManager.clear();
  void clearStatesCacheKey(String? uniqueKey) =>
      _statesManager.clearRequest(uniqueKey);

  final _cellsManager = StreamRequestManager<List<CellsRow>>();
  Stream<List<CellsRow>> cells({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Stream<List<CellsRow>> Function() requestFn,
  }) =>
      _cellsManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearCellsCache() => _cellsManager.clear();
  void clearCellsCacheKey(String? uniqueKey) =>
      _cellsManager.clearRequest(uniqueKey);

  final _departmentsManager = StreamRequestManager<List<DepartmentsRow>>();
  Stream<List<DepartmentsRow>> departments({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Stream<List<DepartmentsRow>> Function() requestFn,
  }) =>
      _departmentsManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearDepartmentsCache() => _departmentsManager.clear();
  void clearDepartmentsCacheKey(String? uniqueKey) =>
      _departmentsManager.clearRequest(uniqueKey);

  final _grpManager = StreamRequestManager<List<GroupsRow>>();
  Stream<List<GroupsRow>> grp({
    String? uniqueQueryKey,
    bool? overrideCache,
    required Stream<List<GroupsRow>> Function() requestFn,
  }) =>
      _grpManager.performRequest(
        uniqueQueryKey: uniqueQueryKey,
        overrideCache: overrideCache,
        requestFn: requestFn,
      );
  void clearGrpCache() => _grpManager.clear();
  void clearGrpCacheKey(String? uniqueKey) =>
      _grpManager.clearRequest(uniqueKey);

  @override
  void initState(BuildContext context) {
    churchNameTextControllerValidator = _churchNameTextControllerValidator;
  }

  @override
  void dispose() {
    churchNameFocusNode?.dispose();
    churchNameTextController?.dispose();

    addressFocusNode?.dispose();
    addressTextController?.dispose();

    churchLocationExpandableController.dispose();
    aboutChurchExpandableController.dispose();
    aboutChurchFocusNode?.dispose();
    aboutChurchTextController?.dispose();

    /// Dispose query cache managers for this widget.

    clearStatesCache();

    clearCellsCache();

    clearDepartmentsCache();

    clearGrpCache();
  }

  /// Additional helper methods.
  String? get churchStatusValue => churchStatusValueController?.value;
}
