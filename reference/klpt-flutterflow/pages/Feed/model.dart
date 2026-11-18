import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_toggle_icon.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'feed_widget.dart' show FeedWidget;
import 'package:badges/badges.dart' as badges;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class FeedModel extends FlutterFlowModel<FeedWidget> {
  ///  Local state fields for this page.

  bool toggle = true;

  List<String> book = [];
  void addToBook(String item) => book.add(item);
  void removeFromBook(String item) => book.remove(item);
  void removeAtIndexFromBook(int index) => book.removeAt(index);
  void insertAtIndexInBook(int index, String item) => book.insert(index, item);
  void updateBookAtIndex(int index, Function(String) updateFn) =>
      book[index] = updateFn(book[index]);

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
