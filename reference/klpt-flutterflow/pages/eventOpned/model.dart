import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'event_opned_widget.dart' show EventOpnedWidget;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class EventOpnedModel extends FlutterFlowModel<EventOpnedWidget> {
  ///  Local state fields for this page.

  List<String> viewers = [];
  void addToViewers(String item) => viewers.add(item);
  void removeFromViewers(String item) => viewers.remove(item);
  void removeAtIndexFromViewers(int index) => viewers.removeAt(index);
  void insertAtIndexInViewers(int index, String item) =>
      viewers.insert(index, item);
  void updateViewersAtIndex(int index, Function(String) updateFn) =>
      viewers[index] = updateFn(viewers[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Update Row(s)] action in eventOpned widget.
  List<EventsRow>? updateViewers;
  // Stores action output result for [Backend Call - API (events)] action in eventOpned widget.
  ApiCallResponse? updatedViewers;
  // State field(s) for DropDown widget.
  int? dropDownValue;
  FormFieldController<int>? dropDownValueController;
  // Stores action output result for [Backend Call - Update Row(s)] action in DropDown widget.
  List<EventAttendancyResponceRow>? updateResponce;
  // Stores action output result for [Backend Call - API (eventAttendancyResponce)] action in DropDown widget.
  ApiCallResponse? updatedUserResponce;
  // Stores action output result for [Backend Call - Insert Row] action in DropDown widget.
  EventAttendancyResponceRow? addEventResponce;
  // Stores action output result for [Backend Call - API (eventAttendancyResponce)] action in DropDown widget.
  ApiCallResponse? addResponce;
  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController;
  int carouselCurrentIndex = 1;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
