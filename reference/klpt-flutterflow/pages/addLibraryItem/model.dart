import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import 'add_library_item_widget.dart' show AddLibraryItemWidget;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AddLibraryItemModel extends FlutterFlowModel<AddLibraryItemWidget> {
  ///  Local state fields for this page.

  int? category = 1;

  bool isDownloadable = false;

  bool isPaid = false;

  FFUploadedFile? bookImage;

  FFUploadedFile? book;

  FFUploadedFile? pdf;

  FFUploadedFile? audio;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for DropDown-Audience widget.
  int? dropDownAudienceValue;
  FormFieldController<int>? dropDownAudienceValueController;
  // State field(s) for DropDown-Category widget.
  int? dropDownCategoryValue;
  FormFieldController<int>? dropDownCategoryValueController;
  // State field(s) for title widget.
  FocusNode? titleFocusNode;
  TextEditingController? titleTextController;
  String? Function(BuildContext, String?)? titleTextControllerValidator;
  String? _titleTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'zdqxze3q' /* Title is required */,
      );
    }

    return null;
  }

  // State field(s) for descriptions widget.
  FocusNode? descriptionsFocusNode;
  TextEditingController? descriptionsTextController;
  String? Function(BuildContext, String?)? descriptionsTextControllerValidator;
  // State field(s) for link widget.
  FocusNode? linkFocusNode;
  TextEditingController? linkTextController;
  String? Function(BuildContext, String?)? linkTextControllerValidator;
  bool isDataUploading_uploadDataBookImage = false;
  FFUploadedFile uploadedLocalFile_uploadDataBookImage =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  bool isDataUploading_uploadDataBook = false;
  FFUploadedFile uploadedLocalFile_uploadDataBook =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  bool isDataUploading_uploadDataPdf = false;
  FFUploadedFile uploadedLocalFile_uploadDataPdf =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  bool isDataUploading_uploadDataAudio = false;
  FFUploadedFile uploadedLocalFile_uploadDataAudio =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  // State field(s) for onlinePrice widget.
  FocusNode? onlinePriceFocusNode;
  TextEditingController? onlinePriceTextController;
  String? Function(BuildContext, String?)? onlinePriceTextControllerValidator;
  // State field(s) for downloadPrice widget.
  FocusNode? downloadPriceFocusNode;
  TextEditingController? downloadPriceTextController;
  String? Function(BuildContext, String?)? downloadPriceTextControllerValidator;
  // State field(s) for paymentDetails widget.
  FocusNode? paymentDetailsFocusNode;
  TextEditingController? paymentDetailsTextController;
  String? Function(BuildContext, String?)?
      paymentDetailsTextControllerValidator;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? validateForm;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? createLibraryItem1;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? createLibraryItem2;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetUrl] action in Button widget.
  String? uploadlibraryAudio;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? createLibraryItem3;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetBlurHash] action in Button widget.
  String? uploadlibraryBookImag;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetUrl] action in Button widget.
  String? uploadlibraryBook;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? createLibraryItem4;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetUrl] action in Button widget.
  String? uploadlibraryPdf;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? createLibraryItem5;
  // Stores action output result for [Backend Call - API (library)] action in Button widget.
  ApiCallResponse? getLibraryItems1d;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Button widget.
  ApiCallResponse? getLibraryUserAccess1d;

  @override
  void initState(BuildContext context) {
    titleTextControllerValidator = _titleTextControllerValidator;
  }

  @override
  void dispose() {
    titleFocusNode?.dispose();
    titleTextController?.dispose();

    descriptionsFocusNode?.dispose();
    descriptionsTextController?.dispose();

    linkFocusNode?.dispose();
    linkTextController?.dispose();

    onlinePriceFocusNode?.dispose();
    onlinePriceTextController?.dispose();

    downloadPriceFocusNode?.dispose();
    downloadPriceTextController?.dispose();

    paymentDetailsFocusNode?.dispose();
    paymentDetailsTextController?.dispose();
  }
}
