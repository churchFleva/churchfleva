import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/select_preacher_widget.dart';
import '/components/user_profile_without_roles_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import 'edit_sermon_widget.dart' show EditSermonWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditSermonModel extends FlutterFlowModel<EditSermonWidget> {
  ///  Local state fields for this page.

  List<FFUploadedFile> pdfs = [];
  void addToPdfs(FFUploadedFile item) => pdfs.add(item);
  void removeFromPdfs(FFUploadedFile item) => pdfs.remove(item);
  void removeAtIndexFromPdfs(int index) => pdfs.removeAt(index);
  void insertAtIndexInPdfs(int index, FFUploadedFile item) =>
      pdfs.insert(index, item);
  void updatePdfsAtIndex(int index, Function(FFUploadedFile) updateFn) =>
      pdfs[index] = updateFn(pdfs[index]);

  bool hasEpisodes = true;

  List<FFUploadedFile> audios = [];
  void addToAudios(FFUploadedFile item) => audios.add(item);
  void removeFromAudios(FFUploadedFile item) => audios.remove(item);
  void removeAtIndexFromAudios(int index) => audios.removeAt(index);
  void insertAtIndexInAudios(int index, FFUploadedFile item) =>
      audios.insert(index, item);
  void updateAudiosAtIndex(int index, Function(FFUploadedFile) updateFn) =>
      audios[index] = updateFn(audios[index]);

  int isRecording = 0;

  int index = 0;

  List<String> pdfUrls = [];
  void addToPdfUrls(String item) => pdfUrls.add(item);
  void removeFromPdfUrls(String item) => pdfUrls.remove(item);
  void removeAtIndexFromPdfUrls(int index) => pdfUrls.removeAt(index);
  void insertAtIndexInPdfUrls(int index, String item) =>
      pdfUrls.insert(index, item);
  void updatePdfUrlsAtIndex(int index, Function(String) updateFn) =>
      pdfUrls[index] = updateFn(pdfUrls[index]);

  List<String> audioUrls = [];
  void addToAudioUrls(String item) => audioUrls.add(item);
  void removeFromAudioUrls(String item) => audioUrls.remove(item);
  void removeAtIndexFromAudioUrls(int index) => audioUrls.removeAt(index);
  void insertAtIndexInAudioUrls(int index, String item) =>
      audioUrls.insert(index, item);
  void updateAudioUrlsAtIndex(int index, Function(String) updateFn) =>
      audioUrls[index] = updateFn(audioUrls[index]);

  List<String> utubeLinks = [];
  void addToUtubeLinks(String item) => utubeLinks.add(item);
  void removeFromUtubeLinks(String item) => utubeLinks.remove(item);
  void removeAtIndexFromUtubeLinks(int index) => utubeLinks.removeAt(index);
  void insertAtIndexInUtubeLinks(int index, String item) =>
      utubeLinks.insert(index, item);
  void updateUtubeLinksAtIndex(int index, Function(String) updateFn) =>
      utubeLinks[index] = updateFn(utubeLinks[index]);

  int showYoutubeLink = 0;

  bool isAuthUserPreacher = true;

  String? preacherName;

  String? preacherId;

  SermonStruct? editSermon;
  void updateEditSermonStruct(Function(SermonStruct) updateFn) {
    updateFn(editSermon ??= SermonStruct());
  }

  List<String> newlyUpdatedAudios = [];
  void addToNewlyUpdatedAudios(String item) => newlyUpdatedAudios.add(item);
  void removeFromNewlyUpdatedAudios(String item) =>
      newlyUpdatedAudios.remove(item);
  void removeAtIndexFromNewlyUpdatedAudios(int index) =>
      newlyUpdatedAudios.removeAt(index);
  void insertAtIndexInNewlyUpdatedAudios(int index, String item) =>
      newlyUpdatedAudios.insert(index, item);
  void updateNewlyUpdatedAudiosAtIndex(int index, Function(String) updateFn) =>
      newlyUpdatedAudios[index] = updateFn(newlyUpdatedAudios[index]);

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for Targetaudience widget.
  int? targetaudienceValue;
  FormFieldController<int>? targetaudienceValueController;
  // State field(s) for preacherName widget.
  FocusNode? preacherNameFocusNode;
  TextEditingController? preacherNameTextController;
  String? Function(BuildContext, String?)? preacherNameTextControllerValidator;
  // Model for userProfileWithoutRoles component.
  late UserProfileWithoutRolesModel userProfileWithoutRolesModel;
  // State field(s) for sermonTitle widget.
  FocusNode? sermonTitleFocusNode;
  TextEditingController? sermonTitleTextController;
  String? Function(BuildContext, String?)? sermonTitleTextControllerValidator;
  String? _sermonTitleTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'sirqxlun' /* Sermon Title is required */,
      );
    }

    return null;
  }

  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController1;

  // State field(s) for introduction widget.
  FocusNode? introductionFocusNode;
  TextEditingController? introductionTextController;
  String? Function(BuildContext, String?)? introductionTextControllerValidator;
  // State field(s) for Expandable widget.
  late ExpandableController expandableExpandableController2;

  // State field(s) for content widget.
  FocusNode? contentFocusNode;
  TextEditingController? contentTextController;
  String? Function(BuildContext, String?)? contentTextControllerValidator;
  String? _contentTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return FFLocalizations.of(context).getText(
        'fped0yhn' /* write here is required */,
      );
    }

    return null;
  }

  bool isDataUploading_newlyuploadedAudios = false;
  List<FFUploadedFile> uploadedLocalFiles_newlyuploadedAudios = [];
  List<String> uploadedFileUrls_newlyuploadedAudios = [];

  bool isDataUploading_newlyuploadedPdfs = false;
  List<FFUploadedFile> uploadedLocalFiles_newlyuploadedPdfs = [];
  List<String> uploadedFileUrls_newlyuploadedPdfs = [];

  // State field(s) for youtubeLin widget.
  FocusNode? youtubeLinFocusNode;
  TextEditingController? youtubeLinTextController;
  String? Function(BuildContext, String?)? youtubeLinTextControllerValidator;
  // Stores action output result for [Custom Action - uploadFileToSupabaseAndGetUrl] action in AudioRecorder widget.
  String? uploadedvoiceAudio;
  // Stores action output result for [Validate Form] action in Button widget.
  bool? formValidation;
  // Stores action output result for [Backend Call - Update Row(s)] action in Button widget.
  List<SermonsRow>? updateSermon;

  @override
  void initState(BuildContext context) {
    userProfileWithoutRolesModel =
        createModel(context, () => UserProfileWithoutRolesModel());
    sermonTitleTextControllerValidator = _sermonTitleTextControllerValidator;
    contentTextControllerValidator = _contentTextControllerValidator;
  }

  @override
  void dispose() {
    preacherNameFocusNode?.dispose();
    preacherNameTextController?.dispose();

    userProfileWithoutRolesModel.dispose();
    sermonTitleFocusNode?.dispose();
    sermonTitleTextController?.dispose();

    expandableExpandableController1.dispose();
    introductionFocusNode?.dispose();
    introductionTextController?.dispose();

    expandableExpandableController2.dispose();
    contentFocusNode?.dispose();
    contentTextController?.dispose();

    youtubeLinFocusNode?.dispose();
    youtubeLinTextController?.dispose();
  }
}
