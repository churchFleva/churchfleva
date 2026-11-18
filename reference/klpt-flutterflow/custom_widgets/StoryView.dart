// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_story_presenter/flutter_story_presenter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StoryView extends StatefulWidget {
  const StoryView({
    super.key,
    this.width,
    this.height,
    this.storyModels,
    this.userStoryItems,
    this.isVerifiedIcon,
    this.isSeniourPastorIcon,
    this.onClickMore,
    this.onReplyTap,
    this.toggleOn,
    this.toggleOff,
    this.onToggledOn,
    this.onToggledOff,
    this.onClickShare,
    this.avatarBackgroundColor,
    this.backgroundColor,
    this.initialUserIndex = 0,
    required this.myStoryLikes,
  });

  final double? width;
  final double? height;
  final List<UserStoryModelStruct>? storyModels;
  final List<UserStoryItemStruct>? userStoryItems;
  final Widget? isVerifiedIcon;
  final Widget? isSeniourPastorIcon;
  final Future<void> Function()? onClickMore;
  final Future<void> Function(UserStoryItemStruct? repliedStory)? onReplyTap;
  final Widget? toggleOn;
  final Widget? toggleOff;
  final Future<void> Function(UserStoryItemStruct? likedStory)? onToggledOn;
  final Future<void> Function(UserStoryItemStruct? likedStory)? onToggledOff;
  final Future<void> Function(UserStoryItemStruct? storyToShare)? onClickShare;
  final Color? avatarBackgroundColor;
  final Color? backgroundColor;
  final int initialUserIndex;
  final List<int> myStoryLikes;

  @override
  State<StoryView> createState() => _StoryViewState();
}

class _StoryViewState extends State<StoryView> {
  late FlutterStoryController controller;
  late PageController pageController;
  int currentPageIndex = 0;
  Map<String, List<bool>> likedStories = {};
  Map<String, List<bool>> viewedStories = {};

  @override
  void initState() {
    controller = FlutterStoryController();
    pageController = PageController(initialPage: widget.initialUserIndex);
    _initializeLikedAndViewedStories();
    _loadStoryLikes();
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    pageController.dispose();
    _saveStoryLikes();
    super.dispose();
  }

  void _initializeLikedAndViewedStories() {
    for (final storyModel in widget.storyModels ?? []) {
      final userStories = widget.userStoryItems
              ?.where((item) => item.userId == storyModel.userId)
              .length ??
          0;
      likedStories[storyModel.userId] = List.filled(userStories, false);
      viewedStories[storyModel.userId] = List.filled(userStories, false);
    }
    debugPrint(
        "Initialized liked and viewed stories: $likedStories, $viewedStories");
  }

  int _getInitialStoryIndex(String userId) {
    final viewed = viewedStories[userId] ?? [];
    final firstUnviewedIndex = viewed.indexOf(false);
    debugPrint("Initial story index for user $userId: $firstUnviewedIndex");
    return firstUnviewedIndex != -1
        ? firstUnviewedIndex
        : 0; // Default to 0 if all stories are viewed
  }

  void _markStoryAsViewed(String userId, int storyIndex) {
    setState(() {
      viewedStories[userId]?[storyIndex] = true;
      debugPrint("Marked story as viewed: userId=$userId, index=$storyIndex");
    });
  }

  void _toggleLike(String userId, int storyIndex, int id) {
    setState(() {
      final isLiked = likedStories[userId]?[storyIndex] ?? false;
      likedStories[userId]?[storyIndex] = !isLiked;

      if (isLiked) {
        widget.myStoryLikes.remove(id); // Use the `id` field
        widget.onToggledOff
            ?.call(widget.userStoryItems?.firstWhere((item) => item.id == id));
      } else {
        widget.myStoryLikes.add(id); // Use the `id` field
        widget.onToggledOn
            ?.call(widget.userStoryItems?.firstWhere((item) => item.id == id));
      }
      debugPrint(
          "Toggled like for story: userId=$userId, index=$storyIndex, id=$id, isLiked=$isLiked");
    });
  }

  Future<void> _saveStoryLikes() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('myStoryLikes', jsonEncode(widget.myStoryLikes));
    debugPrint("Saved story likes: ${widget.myStoryLikes}");
  }

  Future<void> _loadStoryLikes() async {
    final prefs = await SharedPreferences.getInstance();
    final storedLikes = prefs.getString('myStoryLikes');
    if (storedLikes != null) {
      setState(() {
        widget.myStoryLikes.clear();
        widget.myStoryLikes.addAll(List<int>.from(jsonDecode(storedLikes)));
      });
      debugPrint("Loaded story likes: ${widget.myStoryLikes}");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.storyModels == null || widget.storyModels!.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'No stories available',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final storyViewIndicatorConfig = StoryViewIndicatorConfig(
      height: 4,
      activeColor: Colors.white,
      backgroundCompletedColor: Colors.white,
      backgroundDisabledColor: Colors.white.withAlpha(128),
      horizontalGap: 1,
      borderRadius: 1.5,
    );

    return Scaffold(
      backgroundColor: widget.backgroundColor ?? Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: widget.storyModels?.length ?? 0,
            onPageChanged: (index) {
              setState(() {
                currentPageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final storyModel = widget.storyModels![index];
              final initialStoryIndex =
                  _getInitialStoryIndex(storyModel.userId);

              debugPrint(
                  "Building story for user ${storyModel.userId} at index $index, initialStoryIndex: $initialStoryIndex");

              return FlutterStoryPresenter(
                flutterStoryController: controller,
                items: _getStoryItems(storyModel.userId),
                footerWidget: MessageBoxView(
                  controller: controller,
                  caption: _getCaptionForStoryItem(
                      storyModel.userId, initialStoryIndex),
                  onReplyTap: widget.onReplyTap,
                  toggleOn: widget.toggleOn,
                  toggleOff: widget.toggleOff,
                  onToggledOn: widget.onToggledOn,
                  onToggledOff: widget.onToggledOff,
                  onClickShare: widget.onClickShare,
                  likedStories: likedStories[storyModel.userId] ?? [],
                  storyModel: storyModel,
                  userStoryItems: widget.userStoryItems,
                  toggleLike: (storyIndex, id) {
                    debugPrint(
                        "Toggling like for story index: $storyIndex, id: $id");
                    _toggleLike(storyModel.userId, storyIndex, id);
                  },
                ),
                storyViewIndicatorConfig: storyViewIndicatorConfig,
                initialIndex: initialStoryIndex >= 0 ? initialStoryIndex : 0,
                onStoryChanged: (index) {
                  debugPrint(
                      "Story changed to index: $index for user: ${storyModel.userId}");
                  _markStoryAsViewed(storyModel.userId, index);
                  if (_getStoryItems(storyModel.userId)[index].storyItemType ==
                      StoryItemType.custom) {
                    controller.playCustomWidget();
                  }
                },
                onPreviousCompleted: () async {
                  if (currentPageIndex > 0) {
                    await pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                onCompleted: () async {
                  if (currentPageIndex <
                      (widget.storyModels?.length ?? 0) - 1) {
                    await pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                onLeftTap: () async {
                  if (currentPageIndex > 0) {
                    await pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                    return true; // Return true to indicate the tap was handled
                  }
                  return false; // Return false if no action was taken
                },
                onRightTap: () async {
                  if (currentPageIndex <
                      (widget.storyModels?.length ?? 0) - 1) {
                    await pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                    return true; // Return true to indicate the tap was handled
                  }
                  return false; // Return false if no action was taken
                },
                onSlideDown: (distance) {
                  Navigator.of(context).pop();
                },
              );
            },
          ),
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: ProfileView(
              storyModel: widget.storyModels![currentPageIndex],
              isVerifiedIcon: widget.isVerifiedIcon,
              isSeniourPastorIcon: widget.isSeniourPastorIcon,
              avatarBackgroundColor: widget.avatarBackgroundColor,
              onClickMore: widget.onClickMore,
            ),
          ),
        ],
      ),
    );
  }

  List<StoryItem> _getStoryItems(String userId) {
    final items = widget.userStoryItems
        ?.where((item) => item.userId == userId)
        .map((item) {
          // Skip invalid story items (e.g., null URLs)
          if ((item.url == null || item.url!.isEmpty) &&
              item.storyItemType != 'custom') {
            debugPrint(
                "Skipping invalid story: userId=${item.userId}, id=${item.id}, url=${item.url}, storyItemType=${item.storyItemType}, duration=${item.duration}, isMuteByDefault=${item.isMuteByDefault}, caption=${item.caption}");
            return null;
          }

          debugPrint(
              "Adding story item: userId=${item.userId}, id=${item.id}, caption=${item.caption}");
          return StoryItem(
            storyItemType: _parseStoryItemType(item.storyItemType),
            url: item.url,
            duration: Duration(seconds: item.duration ?? 3),
            isMuteByDefault: item.isMuteByDefault ?? false,
            textConfig: item.storyItemType == 'text'
                ? StoryViewTextConfig(
                    textWidget: Text(
                      item.url ?? '',
                      style: TextStyle(
                        color: Color(int.parse(item.fontColor ?? '0xFFFFFFFF',
                            radix: 16)),
                        fontSize: item.fontSize ?? 18,
                        fontFamily: item.fontFamily,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundWidget: Container(
                      color: Color(int.parse(
                          item.textStoryBackgroundColor ?? '0xFF000000',
                          radix: 16)),
                    ),
                  )
                : null,
            customWidget: (controller, audioPlayer) {
              return CaptionView(caption: item.caption ?? '');
            },
          );
        })
        .where((item) => item != null) // Remove null items
        .cast<StoryItem>()
        .toList();

    debugPrint("Total story items for user $userId: ${items?.length}");
    return items ?? [];
  }

  String? _getCaptionForStoryItem(String userId, int storyIndex) {
    final storyItems =
        widget.userStoryItems?.where((item) => item.userId == userId).toList();

    if (storyItems == null || storyIndex >= storyItems.length) {
      debugPrint("Invalid story index: $storyIndex for user: $userId");
      return null;
    }

    final storyItem = storyItems[storyIndex];
    debugPrint(
        "Fetched caption for user $userId at index $storyIndex with id ${storyItem.id}: ${storyItem.caption}");
    return storyItem.caption;
  }

  StoryItemType _parseStoryItemType(String type) {
    switch (type) {
      case 'image':
        return StoryItemType.image;
      case 'video':
        return StoryItemType.video;
      case 'custom':
        return StoryItemType.custom;
      case 'web':
        return StoryItemType.web;
      case 'text':
        return StoryItemType.text;
      default:
        return StoryItemType.image;
    }
  }
}

class CaptionView extends StatefulWidget {
  final String caption;
  const CaptionView({Key? key, required this.caption}) : super(key: key);

  @override
  State<CaptionView> createState() => _CaptionViewState();
}

class _CaptionViewState extends State<CaptionView> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.black.withAlpha(128),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: isExpanded
                  ? widget.caption
                  : widget.caption.length > 100
                      ? '${widget.caption.substring(0, 100)}...'
                      : widget.caption,
              style: const TextStyle(color: Colors.white),
              children: [
                if (widget.caption.length > 100)
                  TextSpan(
                    text: isExpanded ? " Read Less" : " Read More",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        setState(() {
                          isExpanded = !isExpanded;
                        });
                      },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MessageBoxView extends StatelessWidget {
  const MessageBoxView({
    Key? key,
    required this.controller,
    this.caption,
    this.onReplyTap,
    this.toggleOn,
    this.toggleOff,
    this.onToggledOn,
    this.onToggledOff,
    this.onClickShare,
    required this.likedStories,
    required this.storyModel,
    required this.userStoryItems,
    required this.toggleLike,
  }) : super(key: key);

  final FlutterStoryController controller;
  final String? caption;
  final Future<void> Function(UserStoryItemStruct? repliedStory)? onReplyTap;
  final Widget? toggleOn;
  final Widget? toggleOff;
  final Future<void> Function(UserStoryItemStruct? likedStory)? onToggledOn;
  final Future<void> Function(UserStoryItemStruct? likedStory)? onToggledOff;
  final Future<void> Function(UserStoryItemStruct? storyToShare)? onClickShare;
  final List<bool> likedStories;
  final UserStoryModelStruct storyModel;
  final List<UserStoryItemStruct>? userStoryItems;
  final Function(int storyIndex, int id) toggleLike;

  @override
  Widget build(BuildContext context) {
    final userStoryItem = userStoryItems
        ?.where((item) => item.userId == storyModel.userId)
        .firstOrNull;
    final isLiked = likedStories.isNotEmpty ? likedStories[0] : false;

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (caption != null && caption!.isNotEmpty)
              CaptionView(caption: caption!),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20)
                  .copyWith(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        if (onReplyTap != null) {
                          await onReplyTap!(null);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: TextFormField(
                          enabled: false,
                          style: const TextStyle(fontWeight: FontWeight.w400),
                          decoration: const InputDecoration(
                            hintText: 'Enter Message',
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  IconButton(
                    onPressed: () {
                      toggleLike(0, userStoryItem?.id ?? 0);
                    },
                    icon: isLiked ? toggleOn! : toggleOff!,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 5),
                  IconButton(
                    onPressed: () async {
                      if (onClickShare != null) {
                        await onClickShare!(userStoryItem);
                      }
                    },
                    iconSize: 24,
                    icon: Transform.rotate(
                      angle: -0.6,
                      child: const Padding(
                        padding: EdgeInsets.only(bottom: 9),
                        child: Icon(Icons.send, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({
    Key? key,
    required this.storyModel,
    this.isVerifiedIcon,
    this.isSeniourPastorIcon,
    this.avatarBackgroundColor,
    this.onClickMore,
  }) : super(key: key);

  final UserStoryModelStruct storyModel;
  final Widget? isVerifiedIcon;
  final Widget? isSeniourPastorIcon;
  final Color? avatarBackgroundColor;
  final Future<void> Function()? onClickMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: storyModel.userProfile,
                      height: 35,
                      width: 35,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          storyModel.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 5),
                        if (storyModel.isVerified && isVerifiedIcon != null)
                          isVerifiedIcon!,
                        if (storyModel.isSeniourPastor &&
                            isSeniourPastorIcon != null)
                          isSeniourPastorIcon!,
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDateTime(storyModel.createdAt),
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              if (onClickMore != null) {
                await onClickMore!();
              }
            },
            icon: const Icon(Icons.more_vert, color: Colors.white),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return '';
    final dateTime = DateTime.tryParse(dateTimeString);
    if (dateTime == null) return '';
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Today, ${_formatTime(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'Yesterday, ${_formatTime(dateTime)}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}, ${_formatTime(dateTime)}';
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12;
    final minute = dateTime.minute;
    final period = dateTime.hour < 12 ? 'AM' : 'PM';
    return '$hour:${minute.toString().padLeft(2, '0')} $period';
  }
}

// Sample Data for All Story Types
final sampleStoryItems = [
  UserStoryItemStruct(
    userId: 'user1',
    id: 1,
    url: 'https://example.com/image1.jpg',
    storyItemType: 'image',
    duration: 5,
    caption: 'This is an image story',
  ),
  UserStoryItemStruct(
    userId: 'user1',
    id: 2,
    url: 'https://example.com/video1.mp4',
    storyItemType: 'video',
    duration: 10,
    caption: 'This is a video story',
  ),
  UserStoryItemStruct(
    userId: 'user1',
    id: 3,
    url: 'Hello, this is a text story!',
    storyItemType: 'text',
    duration: 7,
    caption: 'This is a text story',
    fontFamily: 'Roboto',
    fontSize: 24,
    fontColor: '#FFFFFF',
    textStoryBackgroundColor: '#000000',
  ),
  UserStoryItemStruct(
    userId: 'user1',
    id: 4,
    url: 'https://example.com/custom',
    storyItemType: 'custom',
    duration: 8,
    caption: 'This is a custom story',
  ),
  UserStoryItemStruct(
    userId: 'user1',
    id: 5,
    url: 'https://example.com/web',
    storyItemType: 'web',
    duration: 6,
    caption: 'This is a web story',
  ),
];