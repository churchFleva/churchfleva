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

import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YouTubePlayer extends StatefulWidget {
  const YouTubePlayer({
    super.key,
    this.width,
    this.height,
    required this.youtubeUrl,
    this.barColor,
    this.autoPlay,
    this.mute,
  });

  final double? width;
  final double? height;
  final String youtubeUrl;
  final Color? barColor;
  final bool? autoPlay;
  final bool? mute;

  @override
  State<YouTubePlayer> createState() => _YouTubePlayerState();
}

class _YouTubePlayerState extends State<YouTubePlayer> {
  late YoutubePlayerController _controller;
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();
    final videoId =
        YoutubePlayer.convertUrlToId(widget.youtubeUrl) ?? widget.youtubeUrl;

    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        autoPlay: widget.autoPlay ?? false,
        mute: widget.mute ?? false,
        enableCaption: true,
        useHybridComposition: true,
      ),
    )..addListener(_listener);
  }

  void _listener() {
    if (_isPlayerReady && mounted) {
      setState(() {});
    }
  }

  @override
  void deactivate() {
    _controller.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replayVideo() {
    if (_isPlayerReady) {
      _controller.seekTo(Duration.zero);
      _controller.play();
    }
  }

  void _toggleFullscreen() async {
    final videoId =
        YoutubePlayer.convertUrlToId(widget.youtubeUrl) ?? widget.youtubeUrl;

    await showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) {
        final fullscreenController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: YoutubePlayerFlags(
            autoPlay: true,
            mute: widget.mute ?? false,
            enableCaption: true,
            isLive: false,
          ),
        );

        // Set landscape orientation for fullscreen
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: YoutubePlayerBuilder(
                    player: YoutubePlayer(
                      controller: fullscreenController,
                      showVideoProgressIndicator: true,
                      bottomActions: [
                        CurrentPosition(),
                        ProgressBar(isExpanded: true),
                        RemainingDuration(),
                        FullScreenButton(controller: fullscreenController),
                      ],
                    ),
                    builder: (context, player) => player,
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: IconButton(
                    icon:
                        const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () {
                      // Reset orientation when exiting fullscreen
                      SystemChrome.setPreferredOrientations(
                          DeviceOrientation.values);
                      SystemChrome.setEnabledSystemUIMode(
                          SystemUiMode.edgeToEdge);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.barColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? Colors.blueAccent
            : Colors.redAccent);

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: _controller,
          showVideoProgressIndicator: true,
          progressIndicatorColor: accentColor,
          progressColors: ProgressBarColors(
            playedColor: accentColor,
            handleColor: accentColor.withOpacity(0.7),
            bufferedColor: accentColor.withOpacity(0.2),
            backgroundColor: accentColor.withOpacity(0.1),
          ),
          onReady: () {
            _isPlayerReady = true;
          },
          onEnded: (data) {
            _replayVideo();
          },
          bottomActions: [
            CurrentPosition(),
            const SizedBox(width: 8),
            ProgressBar(isExpanded: true),
            const SizedBox(width: 8),
            RemainingDuration(),
            const SizedBox(width: 4),
            PlaybackSpeedButton(controller: _controller),
            IconButton(
              icon: const Icon(Icons.fullscreen, color: Colors.white),
              onPressed: _toggleFullscreen,
            ),
          ],
          topActions: [
            Expanded(
              child: Text(
                _controller.metadata.title,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        builder: (context, player) => Column(
          children: [
            AspectRatio(aspectRatio: 16 / 9, child: player),
            if (_isPlayerReady)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      _controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: accentColor,
                    ),
                    onPressed: () {
                      _controller.value.isPlaying
                          ? _controller.pause()
                          : _controller.play();
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      _controller.value.volume == 0
                          ? Icons.volume_off
                          : Icons.volume_up,
                      color: accentColor,
                    ),
                    onPressed: () {
                      _controller.value.volume == 0
                          ? _controller.unMute()
                          : _controller.mute();
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.replay, color: accentColor),
                    onPressed: _replayVideo,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}