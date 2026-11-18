import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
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
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'edit_announcement_widget.dart' show EditAnnouncementWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class EditAnnouncementModel extends FlutterFlowModel<EditAnnouncementWidget> {
  ///  Local state fields for this page.

  List<String> pdfs = [];
  void addToPdfs(String item) => pdfs.add(item);
  void removeFromPdfs(String item) => pdfs.remove(item);
  void removeAtIndexFromPdfs(int index) => pdfs.removeAt(index);
  void insertAtIndexInPdfs(int index, String item) => pdfs.insert(index, item);
  void updatePdfsAtIndex(int index, Function(String) updateFn) =>
      pdfs[index] = updateFn(pdfs[index]);

  List<PhotoTypeStruct> photos = [];
  void addToPhotos(PhotoTypeStruct item) => photos.add(item);
  void removeFromPhotos(PhotoTypeStruct item) => photos.remove(item);
  void removeAtIndexFromPhotos(int index) => photos.removeAt(index);
  void insertAtIndexInPhotos(int index, PhotoTypeStruct item) =>
      photos.insert(index, item);
  void updatePhotosAtIndex(int index, Function(PhotoTypeStruct) updateFn) =>
      photos[index] = updateFn(photos[index]);

  List<String> photosStringPhototype = [];
  void addToPhotosStringPhototype(String item) =>
      photosStringPhototype.add(item);
  void removeFromPhotosStringPhototype(String item) =>
      photosStringPhototype.remove(item);
  void removeAtIndexFromPhotosStringPhototype(int index) =>
      photosStringPhototype.removeAt(index);
  void insertAtIndexInPhotosStringPhototype(int index, String item) =>
      photosStringPhototype.insert(index, item);
  void updatePhotosStringPhototypeAtIndex(
          int index, Function(String) updateFn) =>
      photosStringPhototype[index] = updateFn(photosStringPhototype[index]);

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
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
  bool isDataUploading_uplodImageAnnouncementsEdit = false;
  List<FFUploadedFile> uploadedLocalFiles_uplodImageAnnouncementsEdit = [];

  // Stores action output result for [Custom Action - uploadMultipleFilesToSupabaseAndGetBlurHashes] action in Container widget.
  List<String>? uploaMultiplePhotosAnnouncementEdit;
  bool isDataUploading_uploadPdfAnnouncementsEdit = false;
  List<FFUploadedFile> uploadedLocalFiles_uploadPdfAnnouncementsEdit = [];
  List<String> uploadedFileUrls_uploadPdfAnnouncementsEdit = [];

  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<AnnouncementsRow>? updateAnnouncement;
  // Stores action output result for [Backend Call - API (announcements)] action in Button widget.
  ApiCallResponse? getAnnouncements1e;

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
