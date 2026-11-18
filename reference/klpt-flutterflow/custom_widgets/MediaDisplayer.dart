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

import 'package:photo_view/photo_view.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

class MediaDisplayer extends StatefulWidget {
  const MediaDisplayer({
    super.key,
    this.width,
    this.height,
    this.media,
  });

  final double? width;
  final double? height;
  final MediaTypeStruct? media;

  @override
  State<MediaDisplayer> createState() => _MediaDisplayerState();
}

class _MediaDisplayerState extends State<MediaDisplayer> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _isVideoInitialized = false;
  bool _isImageLoaded = false;
  bool _isVideo = false;

  @override
  void initState() {
    super.initState();
    _initializeMedia();
  }

  void _initializeMedia() {
    final mediaUrl = widget.media?.mediaUrl ?? '';
    final thumbnailUrl = widget.media?.thumbnailUrl ?? '';
    final blurhash = widget.media?.blurhash ?? '';

    // Check if media is video (simple check for common video extensions)
    _isVideo = mediaUrl.toLowerCase().endsWith('.mp4') ||
        mediaUrl.toLowerCase().endsWith('.mov') ||
        mediaUrl.toLowerCase().endsWith('.webm');

    if (_isVideo) {
      _initializeVideo(mediaUrl);
    }
  }

  void _initializeVideo(String videoUrl) async {
    _videoController = VideoPlayerController.network(videoUrl);
    await _videoController.initialize().then((_) {
      setState(() {
        _isVideoInitialized = true;
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: false,
          looping: false,
          allowFullScreen: true,
          aspectRatio: _videoController.value.aspectRatio,
        );
      });
    });
  }

  @override
  void dispose() {
    if (_isVideo) {
      _videoController.dispose();
      _chewieController?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaUrl = widget.media?.mediaUrl ?? '';
    final thumbnailUrl = widget.media?.thumbnailUrl ?? mediaUrl;
    final blurhash = widget.media?.blurhash ?? '';
    final width = widget.width ?? MediaQuery.of(context).size.width;
    final height = widget.height ?? MediaQuery.of(context).size.height * 0.3;

    if (_isVideo) {
      return _buildVideoDisplay(width, height, thumbnailUrl, blurhash);
    } else {
      return _buildImageDisplay(width, height, mediaUrl, blurhash);
    }
  }

  Widget _buildVideoDisplay(
      double width, double height, String thumbnailUrl, String blurhash) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // Blurhash background
          if (blurhash.isNotEmpty && !_isVideoInitialized)
            SizedBox(
              width: width,
              height: height,
              child: BlurHash(hash: blurhash),
            ),

          // Thumbnail image
          if (!_isVideoInitialized && thumbnailUrl.isNotEmpty)
            Image.network(
              thumbnailUrl,
              width: width,
              height: height,
              fit: BoxFit.cover,
            ),

          // Video player
          if (_isVideoInitialized && _chewieController != null)
            Chewie(controller: _chewieController!),

          // Play button overlay for video thumbnails
          if (!_isVideoInitialized)
            Center(
              child: Icon(
                Icons.play_circle_filled,
                size: 50,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageDisplay(
      double width, double height, String imageUrl, String blurhash) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // Blurhash placeholder
          if (blurhash.isNotEmpty)
            BlurHash(
              hash: blurhash,
              image: imageUrl,
              imageFit: BoxFit.cover,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              onDecoded: () => setState(() => _isImageLoaded = true),
              onReady: () => setState(() => _isImageLoaded = true),
            ),

          // Main image with zoom capability
          if (imageUrl.isNotEmpty)
            PhotoView(
              imageProvider: NetworkImage(imageUrl),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              backgroundDecoration: BoxDecoration(
                color: Colors.transparent,
              ),
              loadingBuilder: (context, event) {
                return Center(child: CircularProgressIndicator());
              },
            ),
        ],
      ),
    );
  }
}