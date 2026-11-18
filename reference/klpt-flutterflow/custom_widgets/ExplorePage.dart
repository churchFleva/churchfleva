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
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    this.width,
    this.height,
    this.postItems,
    this.backgroundColor,
    this.onClickedTile,
  });

  final double? width;
  final double? height;
  final List<PostItemStruct>? postItems;
  final Color? backgroundColor;
  final Future Function(int? postId, int? clickedPostItemId,
      List<PostItemStruct>? postItemsInPost)? onClickedTile;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _videoInitialized = {}; // Track video initialization

  final List<PostItemStruct> samplePosts = [
    PostItemStruct(
      postId: 6,
      id: 6,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730913143313_1730913120639000_1.PNG',
    ),
    PostItemStruct(
      postId: 7,
      id: 7,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730914138023_1730914056677000_0.PNG',
    ),
    PostItemStruct(
      postId: 8,
      id: 8,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730913143313_1730913120639000_1.PNG',
    ),
    PostItemStruct(
      postId: 9,
      id: 9,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730914138023_1730914056677000_0.PNG',
    ),
    PostItemStruct(
      postId: 10,
      id: 10,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730913143313_1730913120639000_1.PNG',
    ),
    PostItemStruct(
      postId: 1,
      id: 1,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730914138023_1730914056677000_0.PNG',
    ),
    PostItemStruct(
      postId: 2,
      id: 2,
      mediaType: 'video',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/sermon//WhatsApp%20Video%202025-02-17%20at%207.01.46%20PM.mp4',
    ),
    PostItemStruct(
      postId: 3,
      id: 3,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730914138023_1730914056677000_0.PNG',
    ),
    PostItemStruct(
      postId: 4,
      id: 4,
      mediaType: 'video',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/sermon//WhatsApp%20Video%202024-10-23%20at%2011.25.47%20AM.mp4',
    ),
    PostItemStruct(
      postId: 5,
      id: 5,
      mediaType: 'image',
      mediaUrl:
          'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/news/images/1730914138023_1730914056677000_0.PNG',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeVideoControllers();
  }

  @override
  void dispose() {
    for (var controller in _videoControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeVideoControllers() {
    for (var post in samplePosts) {
      if (post.mediaType == 'video' &&
          !_videoControllers.containsKey(post.postId)) {
        final controller = VideoPlayerController.network(post.mediaUrl)
          ..setLooping(true)
          ..setVolume(0.0)
          ..initialize().then((_) {
            setState(() {
              _videoInitialized[post.postId!] = true; // Mark as initialized
            });
          });
        _videoControllers[post.postId!] = controller;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = 2.0; // Padding between tiles
    final totalPadding = padding * 2; // Total padding for 3 columns
    final tileSize = (screenWidth - totalPadding) / 3; // Tile size formula

    return Scaffold(
      backgroundColor: widget.backgroundColor ?? Colors.white,
      body: Padding(
        padding: EdgeInsets.all(padding), // Use non-constant padding
        child: _buildMasonryGridView(tileSize, padding),
      ),
    );
  }

  Widget _buildMasonryGridView(double tileSize, double padding) {
    return MasonryGridView.count(
      crossAxisCount: 3, // 3 columns
      mainAxisSpacing: padding,
      crossAxisSpacing: padding,
      itemCount: samplePosts.length,
      itemBuilder: (context, index) {
        final post = samplePosts[index];
        final isTallTile =
            post.mediaType == 'video' && _shouldBeTallTile(index);
        return _buildTile(post, tileSize, isTallTile: isTallTile);
      },
    );
  }

  bool _shouldBeTallTile(int index) {
    // Only one tall tile every 2 rows for videos
    return index % 6 == 0; // Tall tile every 6th index (rows 1-2, 7-8, etc.)
  }

  Widget _buildTile(PostItemStruct post, double tileSize,
      {bool isTallTile = false}) {
    return GestureDetector(
      onTap: () async {
        if (widget.onClickedTile != null) {
          await widget.onClickedTile!(
            post.postId,
            post.id,
            samplePosts.where((item) => item.postId == post.postId).toList(),
          );
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: tileSize,
          height: isTallTile
              ? tileSize * 2
              : tileSize, // Tall tiles are twice the height
          child: Stack(
            children: [
              post.mediaType == 'video'
                  ? _buildVideoTile(post, isTallTile: isTallTile)
                  : _buildImageTile(post),
              if (post.mediaType == 'video')
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.videocam,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoTile(PostItemStruct post, {bool isTallTile = false}) {
    final controller = _videoControllers[post.postId];
    if (controller == null || !_videoInitialized[post.postId]!) {
      return const Center(child: CircularProgressIndicator());
    }

    return VisibilityDetector(
      key: Key(post.postId.toString()),
      onVisibilityChanged: (info) {
        if (isTallTile && info.visibleFraction > 0.5) {
          if (!controller.value.isPlaying) {
            controller.play();
          }
        } else {
          if (controller.value.isPlaying) {
            controller.pause();
          }
        }
      },
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio, // Respect video aspect ratio
        child: VideoPlayer(controller),
      ),
    );
  }

  Widget _buildImageTile(PostItemStruct post) {
    return CachedNetworkImage(
      imageUrl: post.mediaUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: Colors.grey[300]),
      errorWidget: (context, url, error) => Icon(Icons.error),
    );
  }
}