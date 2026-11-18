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
import 'edit_library_item_widget.dart' show EditLibraryItemWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

class EditLibraryItemModel extends FlutterFlowModel<EditLibraryItemWidget> {
  ///  Local state fields for this page.

  int? category = 1;

  bool isDownloadable = false;

  bool isPaid = false;

  PhotoTypeStruct? bookImageUrl;
  void updateBookImageUrlStruct(Function(PhotoTypeStruct) updateFn) {
    updateFn(bookImageUrl ??= PhotoTypeStruct());
  }

  String? itemUrl;

  String? burhashedStringToSupabase;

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
        'jrgmdvsm' /* Title is required */,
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
  bool isDataUploading_uploadDataImageLibraryEdit = false;
  FFUploadedFile uploadedLocalFile_uploadDataImageLibraryEdit =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetBlurHash] action in Container widget.
  String? uploadImageUpdated;
  bool isDataUploading_uploadDataBookUpdated = false;
  FFUploadedFile uploadedLocalFile_uploadDataBookUpdated =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataBookUpdated = '';

  bool isDataUploading_uploadDataPdfUpdated = false;
  FFUploadedFile uploadedLocalFile_uploadDataPdfUpdated =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataPdfUpdated = '';

  bool isDataUploading_uploadDataAudioUpdated = false;
  FFUploadedFile uploadedLocalFile_uploadDataAudioUpdated =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadDataAudioUpdated = '';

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
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<LibraryRow>? updatedLibraryItem1;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<LibraryRow>? updatedLibraryItem2;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? updateLibraryItem3;
  // Stores action output result for [Custom Action - deleteFileFromSupabase] action in Button widget.
  String? deleteLibraryAudio;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<LibraryRow>? updatedLibraryItem4;
  // Stores action output result for [Custom Action - deleteFileFromSupabase] action in Button widget.
  String? deleteBookLibrary;
  // Stores action output result for [Custom Action - deleteFileFromSupabase] action in Button widget.
  String? deleteBookImage;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  LibraryRow? updatedLibraryItem5;
  // Stores action output result for [Custom Action - deleteFileFromSupabase] action in Button widget.
  String? deleteLibraryPdf;
  // Stores action output result for [Backend Call - API (library)] action in Button widget.
  ApiCallResponse? getLibraryItems1C;
  // Stores action output result for [Backend Call - API (libraryUserAccess)] action in Button widget.
  ApiCallResponse? getLibraryUserAccess1C;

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
