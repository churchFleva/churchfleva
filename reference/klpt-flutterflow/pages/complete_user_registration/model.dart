import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'complete_user_registration_widget.dart'
    show CompleteUserRegistrationWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CompleteUserRegistrationModel
    extends FlutterFlowModel<CompleteUserRegistrationWidget> {
  ///  Local state fields for this page.

  List<String> otherPhotos = [];
  void addToOtherPhotos(String item) => otherPhotos.add(item);
  void removeFromOtherPhotos(String item) => otherPhotos.remove(item);
  void removeAtIndexFromOtherPhotos(int index) => otherPhotos.removeAt(index);
  void insertAtIndexInOtherPhotos(int index, String item) =>
      otherPhotos.insert(index, item);
  void updateOtherPhotosAtIndex(int index, Function(String) updateFn) =>
      otherPhotos[index] = updateFn(otherPhotos[index]);

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
