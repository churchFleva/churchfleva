import '/backend/schema/structs/index.dart';
import '/components/leaders_in_horizontal_corousel_widget.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/support_ticket/empty_state_dynamic/empty_state_dynamic_widget.dart';
import 'dart:ui';
import 'local_church_leaders_widget.dart' show LocalChurchLeadersWidget;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class LocalChurchLeadersModel
    extends FlutterFlowModel<LocalChurchLeadersWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController;
  int carouselCurrentIndex = 1;

  // Models for departmentLeaders.
  late FlutterFlowDynamicModels<LeadersInHorizontalCorouselModel>
      departmentLeadersModels;

  @override
  void initState(BuildContext context) {
    departmentLeadersModels =
        FlutterFlowDynamicModels(() => LeadersInHorizontalCorouselModel());
  }

  @override
  void dispose() {
    tabBarController?.dispose();
    departmentLeadersModels.dispose();
  }
}
