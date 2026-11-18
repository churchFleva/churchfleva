import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/empt_roles_widget.dart';
import '/components/news_page_view_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/news/text_input_field/text_input_field_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import 'news_opened_widget.dart' show NewsOpenedWidget;
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:octo_image/octo_image.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class NewsOpenedModel extends FlutterFlowModel<NewsOpenedWidget> {
  ///  Local state fields for this page.

  List<PhotoTypeStruct> newsPhotos = [];
  void addToNewsPhotos(PhotoTypeStruct item) => newsPhotos.add(item);
  void removeFromNewsPhotos(PhotoTypeStruct item) => newsPhotos.remove(item);
  void removeAtIndexFromNewsPhotos(int index) => newsPhotos.removeAt(index);
  void insertAtIndexInNewsPhotos(int index, PhotoTypeStruct item) =>
      newsPhotos.insert(index, item);
  void updateNewsPhotosAtIndex(int index, Function(PhotoTypeStruct) updateFn) =>
      newsPhotos[index] = updateFn(newsPhotos[index]);

  int viewAllReplies = -1;

  bool? newsPhotoUpdated;

  List<String> likes = [];
  void addToLikes(String item) => likes.add(item);
  void removeFromLikes(String item) => likes.remove(item);
  void removeAtIndexFromLikes(int index) => likes.removeAt(index);
  void insertAtIndexInLikes(int index, String item) =>
      likes.insert(index, item);
  void updateLikesAtIndex(int index, Function(String) updateFn) =>
      likes[index] = updateFn(likes[index]);

  List<String> views = [];
  void addToViews(String item) => views.add(item);
  void removeFromViews(String item) => views.remove(item);
  void removeAtIndexFromViews(int index) => views.removeAt(index);
  void insertAtIndexInViews(int index, String item) =>
      views.insert(index, item);
  void updateViewsAtIndex(int index, Function(String) updateFn) =>
      views[index] = updateFn(views[index]);

  int showFirsReply = 0;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Update Row(s)] action in newsOpened widget.
  List<NewsRow>? updateViewers;
  // Stores action output result for [Backend Call - API (news)] action in newsOpened widget.
  ApiCallResponse? updateNewsViewers;
  // Stores action output result for [Backend Call - API (newsComments)] action in newsOpened widget.
  ApiCallResponse? newsComment;
  // Stores action output result for [Backend Call - API (newsCommentsReplies)] action in newsOpened widget.
  ApiCallResponse? newsCommentRepplies;
  // State field(s) for scrollableContent widget.
  ScrollController? scrollableContentScrollController;
  // State field(s) for ListView widget.
  ScrollController? listViewController1;
  // State field(s) for PageView widget.
  PageController? pageViewController;

  int get pageViewCurrentIndex => pageViewController != null &&
          pageViewController!.hasClients &&
          pageViewController!.page != null
      ? pageViewController!.page!.round()
      : 0;
  // Model for newsPageView component.
  late NewsPageViewModel newsPageViewModel;
  // State field(s) for AllComments widget.
  ScrollController? allCommentsScrollController;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Icon widget.
  List<NewsCommentsRow>? deleteComment;
  // Stores action output result for [Backend Call - API (newsComments)] action in Icon widget.
  ApiCallResponse? updatedNewscomments;
  // Stores action output result for [Backend Call - API (newsCommentsReplies)] action in Text widget.
  ApiCallResponse? retrieveAddedCommentReply;
  // Stores action output result for [Backend Call - Insert Row] action in Text widget.
  NewsCommentsRepliesRow? addCommentReply;
  // State field(s) for ListView widget.
  ScrollController? listViewController2;
  // Stores action output result for [Backend Call - Delete Row(s)] action in Icon widget.
  List<NewsCommentsRepliesRow>? deleteCommentReplies;
  // Stores action output result for [Backend Call - API (newsCommentsReplies)] action in Icon widget.
  ApiCallResponse? updatedCommentReplies;
  // Stores action output result for [Backend Call - API (newsComments)] action in Container widget.
  ApiCallResponse? getSentNewsComment;
  // Stores action output result for [Backend Call - Insert Row] action in Container widget.
  NewsCommentsRow? addComment;
  // Stores action output result for [Backend Call - Update Row(s)] action in Icon widget.
  List<NewsRow>? updateLikes;
  // Stores action output result for [Backend Call - API (news)] action in Icon widget.
  ApiCallResponse? getlikeNews;
  // Stores action output result for [Backend Call - Update Row(s)] action in Icon widget.
  List<NewsRow>? updateLikesCopy;
  // Stores action output result for [Backend Call - API (news)] action in Icon widget.
  ApiCallResponse? getunlikeNews;

  @override
  void initState(BuildContext context) {
    scrollableContentScrollController = ScrollController();
    listViewController1 = ScrollController();
    newsPageViewModel = createModel(context, () => NewsPageViewModel());
    allCommentsScrollController = ScrollController();
    listViewController2 = ScrollController();
  }

  @override
  void dispose() {
    scrollableContentScrollController?.dispose();
    listViewController1?.dispose();
    newsPageViewModel.dispose();
    allCommentsScrollController?.dispose();
    listViewController2?.dispose();
  }
}
