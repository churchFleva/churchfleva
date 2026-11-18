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
import 'create_announcement_widget.dart' show CreateAnnouncementWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class CreateAnnouncementModel
    extends FlutterFlowModel<CreateAnnouncementWidget> {
  ///  Local state fields for this page.

  List<FFUploadedFile> announcementPhotos = [];
  void addToAnnouncementPhotos(FFUploadedFile item) =>
      announcementPhotos.add(item);
  void removeFromAnnouncementPhotos(FFUploadedFile item) =>
      announcementPhotos.remove(item);
  void removeAtIndexFromAnnouncementPhotos(int index) =>
      announcementPhotos.removeAt(index);
  void insertAtIndexInAnnouncementPhotos(int index, FFUploadedFile item) =>
      announcementPhotos.insert(index, item);
  void updateAnnouncementPhotosAtIndex(
          int index, Function(FFUploadedFile) updateFn) =>
      announcementPhotos[index] = updateFn(announcementPhotos[index]);

  int index = 0;

  List<String> photosHashed = [];
  void addToPhotosHashed(String item) => photosHashed.add(item);
  void removeFromPhotosHashed(String item) => photosHashed.remove(item);
  void removeAtIndexFromPhotosHashed(int index) => photosHashed.removeAt(index);
  void insertAtIndexInPhotosHashed(int index, String item) =>
      photosHashed.insert(index, item);
  void updatePhotosHashedAtIndex(int index, Function(String) updateFn) =>
      photosHashed[index] = updateFn(photosHashed[index]);

  List<FFUploadedFile> pdfAnnouncemnets = [];
  void addToPdfAnnouncemnets(FFUploadedFile item) => pdfAnnouncemnets.add(item);
  void removeFromPdfAnnouncemnets(FFUploadedFile item) =>
      pdfAnnouncemnets.remove(item);
  void removeAtIndexFromPdfAnnouncemnets(int index) =>
      pdfAnnouncemnets.removeAt(index);
  void insertAtIndexInPdfAnnouncemnets(int index, FFUploadedFile item) =>
      pdfAnnouncemnets.insert(index, item);
  void updatePdfAnnouncemnetsAtIndex(
          int index, Function(FFUploadedFile) updateFn) =>
      pdfAnnouncemnets[index] = updateFn(pdfAnnouncemnets[index]);

  List<String> pdfUrlList = [];
  void addToPdfUrlList(String item) => pdfUrlList.add(item);
  void removeFromPdfUrlList(String item) => pdfUrlList.remove(item);
  void removeAtIndexFromPdfUrlList(int index) => pdfUrlList.removeAt(index);
  void insertAtIndexInPdfUrlList(int index, String item) =>
      pdfUrlList.insert(index, item);
  void updatePdfUrlListAtIndex(int index, Function(String) updateFn) =>
      pdfUrlList[index] = updateFn(pdfUrlList[index]);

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
  bool isDataUploading_uplodImageAnnouncements = false;
  List<FFUploadedFile> uploadedLocalFiles_uplodImageAnnouncements = [];

  bool isDataUploading_uploadPdfAnnouncements = false;
  List<FFUploadedFile> uploadedLocalFiles_uploadPdfAnnouncements = [];

  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetBlurHash] action in Button widget.
  String? uploadPhotoAnnouncementSupabase;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetUrl] action in Button widget.
  String? uploadPdfAnnouncementsSupabase;
  // Stores action output result for [Backend Call - Insert Row] action in Button widget.
  AnnouncementsRow? createAnnouncemnet;
  // Stores action output result for [Backend Call - API (announcements)] action in Button widget.
  ApiCallResponse? getAnnouncements7c;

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
