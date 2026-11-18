import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import 'create_news_widget.dart' show CreateNewsWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class CreateNewsModel extends FlutterFlowModel<CreateNewsWidget> {
  ///  Local state fields for this page.

  List<FFUploadedFile> otherPhotos = [];
  void addToOtherPhotos(FFUploadedFile item) => otherPhotos.add(item);
  void removeFromOtherPhotos(FFUploadedFile item) => otherPhotos.remove(item);
  void removeAtIndexFromOtherPhotos(int index) => otherPhotos.removeAt(index);
  void insertAtIndexInOtherPhotos(int index, FFUploadedFile item) =>
      otherPhotos.insert(index, item);
  void updateOtherPhotosAtIndex(int index, Function(FFUploadedFile) updateFn) =>
      otherPhotos[index] = updateFn(otherPhotos[index]);

  int index = 0;

  List<String> otherPhotosBashed = [];
  void addToOtherPhotosBashed(String item) => otherPhotosBashed.add(item);
  void removeFromOtherPhotosBashed(String item) =>
      otherPhotosBashed.remove(item);
  void removeAtIndexFromOtherPhotosBashed(int index) =>
      otherPhotosBashed.removeAt(index);
  void insertAtIndexInOtherPhotosBashed(int index, String item) =>
      otherPhotosBashed.insert(index, item);
  void updateOtherPhotosBashedAtIndex(int index, Function(String) updateFn) =>
      otherPhotosBashed[index] = updateFn(otherPhotosBashed[index]);

  String? strinBash;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for DropDown widget.
  int? dropDownValue;
  FormFieldController<int>? dropDownValueController;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode1;
  TextEditingController? textController1;
  String? Function(BuildContext, String?)? textController1Validator;
  String? _textController1Validator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'mksiw0au' /* Title is required */,
      );
    }

    return null;
  }

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode2;
  TextEditingController? textController2;
  String? Function(BuildContext, String?)? textController2Validator;
  String? _textController2Validator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'm46zx4im' /* Short Description of what is g... */,
      );
    }

    return null;
  }

  bool isDataUploading_coverPhotoo = false;
  FFUploadedFile uploadedLocalFile_coverPhotoo =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');

  bool isDataUploading_uploadMediaa = false;
  List<FFUploadedFile> uploadedLocalFiles_uploadMediaa = [];

  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetBlurHash] action in Button widget.
  String? coverPhoto;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetBlurHash] action in Button widget.
  String? otherPhoto;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  NewsRow? addNews;

  @override
  void initState(BuildContext context) {
    textController1Validator = _textController1Validator;
    textController2Validator = _textController2Validator;
  }

  @override
  void dispose() {
    textFieldFocusNode1?.dispose();
    textController1?.dispose();

    textFieldFocusNode2?.dispose();
    textController2?.dispose();
  }
}
