import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'storyview_model.dart';
export 'storyview_model.dart';

class StoryviewWidget extends StatefulWidget {
  const StoryviewWidget({
    super.key,
    required this.storyModels,
    required this.storyItems,
    required this.initialIndex,
  });

  final List<UserStoryModelStruct>? storyModels;
  final List<UserStoryItemStruct>? storyItems;
  final int? initialIndex;

  static String routeName = 'storyview';
  static String routePath = 'storyview';

  @override
  State<StoryviewWidget> createState() => _StoryviewWidgetState();
}

class _StoryviewWidgetState extends State<StoryviewWidget> {
  late StoryviewModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => StoryviewModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryText,
        body: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                ),
                child: custom_widgets.StoryView(
                  width: double.infinity,
                  height: double.infinity,
                  isVerifiedIcon: Icon(
                    Icons.verified_sharp,
                    color: FlutterFlowTheme.of(context).whiteAll,
                    size: 10,
                  ),
                  isSeniourPastorIcon: Icon(
                    Icons.verified_user,
                    color: FlutterFlowTheme.of(context).whiteAll,
                    size: 10,
                  ),
                  toggleOn: Icon(
                    Icons.favorite_sharp,
                    color: FlutterFlowTheme.of(context).primary,
                    size: 28,
                  ),
                  toggleOff: Icon(
                    Icons.favorite_border,
                    color: FlutterFlowTheme.of(context).whiteAll,
                    size: 28,
                  ),
                  avatarBackgroundColor: FlutterFlowTheme.of(context).primary,
                  backgroundColor: FlutterFlowTheme.of(context).black,
                  initialUserIndex: widget!.initialIndex!,
                  storyModels: widget!.storyModels,
                  userStoryItems: widget!.storyItems,
                  myStoryLikes: FFAppState().myStoryLikes,
                  onClickMore: () async {},
                  onReplyTap: (repliedStory) async {},
                  onToggledOn: (likedStory) async {},
                  onToggledOff: (likedStory) async {},
                  onClickShare: (storyToShare) async {},
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
