import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/assign_church_member_widget.dart';
import '/components/reassign_church_member_widget.dart';
import '/evangilism/gospel_lead_update/gospel_lead_update_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'out_reach_lead_widget.dart' show OutReachLeadWidget;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class OutReachLeadModel extends FlutterFlowModel<OutReachLeadWidget> {
  ///  Local state fields for this page.

  GospelLeadsStruct? outreachLead;
  void updateOutreachLeadStruct(Function(GospelLeadsStruct) updateFn) {
    updateFn(outreachLead ??= GospelLeadsStruct());
  }

  int showFirstReply = 0;

  int viewAllReplies = -1;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
