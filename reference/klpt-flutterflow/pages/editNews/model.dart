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
import '/flutter_flow/custom_functions.dart' as functions;
import 'edit_news_widget.dart' show EditNewsWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:provider/provider.dart';

class EditNewsModel extends FlutterFlowModel<EditNewsWidget> {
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

  List<PhotoTypeStruct> otherPhoto = [];
  void addToOtherPhoto(PhotoTypeStruct item) => otherPhoto.add(item);
  void removeFromOtherPhoto(PhotoTypeStruct item) => otherPhoto.remove(item);
  void removeAtIndexFromOtherPhoto(int index) => otherPhoto.removeAt(index);
  void insertAtIndexInOtherPhoto(int index, PhotoTypeStruct item) =>
      otherPhoto.insert(index, item);
  void updateOtherPhotoAtIndex(int index, Function(PhotoTypeStruct) updateFn) =>
      otherPhoto[index] = updateFn(otherPhoto[index]);

  PhotoTypeStruct? coverPhoto;
  void updateCoverPhotoStruct(Function(PhotoTypeStruct) updateFn) {
    updateFn(coverPhoto ??= PhotoTypeStruct());
  }

  ///  State fields for stateful widgets in this page.

  // State field(s) for DropDown widget.
  int? dropDownValue;
  FormFieldController<int>? dropDownValueController;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode1;
  TextEditingController? textController1;
  String? Function(BuildContext, String?)? textController1Validator;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode2;
  TextEditingController? textController2;
  String? Function(BuildContext, String?)? textController2Validator;
  bool isDataUploading_coverPhoto1 = false;
  FFUploadedFile uploadedLocalFile_coverPhoto1 =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_coverPhoto1 = '';

  bool isDataUploading_uploadMediaaa = false;
  FFUploadedFile uploadedLocalFile_uploadMediaaa =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadMediaaa = '';

  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  NewsRow? editNews;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode1?.dispose();
    textController1?.dispose();

    textFieldFocusNode2?.dispose();
    textController2?.dispose();
  }
}
