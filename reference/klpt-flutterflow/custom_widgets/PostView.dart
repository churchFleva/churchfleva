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

import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:wave/wave.dart';

class PostView extends StatefulWidget {
  const PostView({
    super.key,
    this.width,
    this.height,
    this.postItems,
    this.postId,
  });

  final double? width;
  final double? height;
  final List<PostItemStruct>? postItems;
  final int? postId;

  @override
  State<PostView> createState() => _PostViewState();
}

class _PostViewState extends State<PostView> {
  late PageController _pageController;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentPageIndex = 0;
  int _currentAudioPosition = 0;
  int _audioDuration = 0;
  bool _isAudioPlaying = false;
  bool _isAudioMuted = true;

  List<PostItemStruct> get _effectivePostItems {
    if (widget.postItems != null && widget.postItems!.isNotEmpty) {
      return widget.postItems!;
    } else {
      return _samplePostItems;
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (_effectivePostItems.isNotEmpty) {
      _initializeMedia(0);
    }
  }

  void _initializeMedia(int index) {
    final item = _effectivePostItems[index];

    _videoController?.dispose();
    _chewieController?.dispose();
    _audioPlayer.stop();

    if (item.mediaType == 'video') {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(item.mediaUrl),
        videoPlayerOptions: VideoPlayerOptions(),
        httpHeaders: <String, String>{},
      )..initialize().then((_) {
          setState(() {
            _videoController!.setVolume(0);
            _chewieController = ChewieController(
              videoPlayerController: _videoController!,
              autoPlay: true,
              looping: false,
              showControls: true,
              allowFullScreen: false,
              allowMuting: true,
              placeholder: Image.network(item.thumbnail, fit: BoxFit.cover),
            );
          });
        });
    } else if (item.mediaType == 'audio') {
      _audioPlayer.play(UrlSource(item.mediaUrl));
      _audioPlayer.setVolume(_isAudioMuted ? 0.0 : 1.0);
      _audioPlayer.onPositionChanged.listen((duration) {
        setState(() {
          _currentAudioPosition = duration.inSeconds;
        });
      });
      _audioPlayer.onDurationChanged.listen((duration) {
        setState(() {
          _audioDuration = duration.inSeconds;
        });
      });
      _audioPlayer.onPlayerComplete.listen((_) {
        setState(() {
          _isAudioPlaying = false;
        });
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onSwipeLeft() {
    if (_currentPageIndex < _effectivePostItems.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onSwipeRight() {
    if (_currentPageIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Color? _parseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) return null;
    try {
      return Color(
          int.parse(colorString.replaceFirst('#', ''), radix: 16) + 0xFF000000);
    } catch (e) {
      return null;
    }
  }

  List<Color> _generateWaveColors(Color primaryColor) {
    return [
      primaryColor.withAlpha(150),
      primaryColor.withAlpha(200),
      primaryColor.withAlpha(255),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_effectivePostItems.isEmpty) {
      return Center(
        child: Text(
          'No posts available',
          style: FlutterFlowTheme.of(context).bodyMedium,
        ),
      );
    }

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! > 0) {
          _onSwipeRight();
        } else if (details.primaryVelocity! < 0) {
          _onSwipeLeft();
        }
      },
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _effectivePostItems.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPageIndex = index;
                });
                _initializeMedia(index);
              },
              itemBuilder: (context, index) {
                final item = _effectivePostItems[index];

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.mediaType == 'text')
                      Container(
                        color: _parseColor(item.textBackground) ?? Colors.black,
                        alignment: Alignment.center,
                        child: Text(
                          item.textContent,
                          style: TextStyle(
                            fontSize: item.fontSize ?? 24,
                            color: _parseColor(item.fontColor) ?? Colors.white,
                            fontFamily: item.fontFamily ?? 'Roboto',
                          ),
                        ),
                      ).animate().fadeIn(duration: 500.ms),
                    if (item.mediaType == 'image')
                      CachedNetworkImage(
                        imageUrl: item.mediaUrl,
                        placeholder: (context, url) =>
                            Image.network(item.imageBashString),
                        fit: BoxFit.cover,
                      ).animate().fadeIn(duration: 500.ms),
                    if (item.mediaType == 'video' && _chewieController != null)
                      Chewie(controller: _chewieController!),
                    if (item.mediaType == 'audio')
                      Container(
                        color:
                            _parseColor(item.audioBackground) ?? Colors.purple,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 150,
                              child: WaveWidget(
                                config: CustomConfig(
                                  colors: [
                                    Colors.white.withAlpha(150),
                                    Colors.white.withAlpha(200),
                                    Colors.white.withAlpha(255),
                                  ],
                                  durations: [3000, 4000, 5000],
                                  heightPercentages: [0.5, 0.6, 0.7],
                                ),
                                size: Size(double.infinity, 150),
                                waveAmplitude: 10,
                              ),
                            ),
                            SizedBox(height: 20),
                            Text(
                              _isAudioPlaying
                                  ? formatTime(_currentAudioPosition)
                                  : formatTime(_audioDuration),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 20),
                            Slider(
                              value: _currentAudioPosition.toDouble(),
                              min: 0.0,
                              max: _audioDuration.toDouble(),
                              onChanged: (value) {
                                setState(() {
                                  _currentAudioPosition = value.toInt();
                                  _audioPlayer.seek(
                                      Duration(seconds: _currentAudioPosition));
                                });
                              },
                              activeColor: Colors.white,
                              inactiveColor: Colors.white.withAlpha(100),
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    _isAudioPlaying
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                    size: 48,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      if (_isAudioPlaying) {
                                        _audioPlayer.pause();
                                      } else {
                                        _audioPlayer.resume();
                                      }
                                      _isAudioPlaying = !_isAudioPlaying;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),

            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(128),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_currentPageIndex + 1}/${_effectivePostItems.length}',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),

            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_effectivePostItems.length, (index) {
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPageIndex == index ? 12 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPageIndex == index
                          ? Colors.white
                          : Colors.grey,
                    ),
                  ).animate().scale(duration: 200.ms);
                }),
              ),
            ),

            // Mute/Unmute button at the bottom left for audio posts
            if (_effectivePostItems[_currentPageIndex].mediaType == 'audio')
              Positioned(
                bottom: 10,
                left: 10,
                child: IconButton(
                  icon: Icon(
                    _isAudioMuted ? Icons.volume_off : Icons.volume_up,
                    size: 32,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _isAudioMuted = !_isAudioMuted;
                      _audioPlayer.setVolume(_isAudioMuted ? 0.0 : 1.0);
                    });
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final List<PostItemStruct> _samplePostItems = [
  PostItemStruct(
    postId: 1,
    mediaType: 'image',
    mediaUrl:
        'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/users/profile_pic/1722681281176000.jpg',
    textContent: '',
    textBackground: '#0000FF',
    audioBackground: '#000000',
    imageBashString: 'https://via.placeholder.com/400x800?text=Loading...',
    thumbnail: 'https://via.placeholder.com/400x800?text=Loading...',
    fontSize: null,
    fontColor: null,
    fontFamily: null,
  ),
  PostItemStruct(
    postId: 1,
    mediaType: 'video',
    mediaUrl:
        'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/sermon//WhatsApp%20Video%202025-02-17%20at%207.01.46%20PM.mp4',
    textContent: '',
    textBackground: '#000000',
    audioBackground: '#000000',
    imageBashString: 'https://via.placeholder.com/400x800?text=Loading...',
    thumbnail: 'https://via.placeholder.com/400x800?text=Loading...',
    fontSize: null,
    fontColor: null,
    fontFamily: null,
  ),
  PostItemStruct(
    postId: 1,
    mediaType: 'text',
    mediaUrl: '',
    textContent: 'Hello, this is a text post!',
    textBackground: '#00FF00',
    audioBackground: '#000000',
    imageBashString: 'https://via.placeholder.com/400x800?text=Loading...',
    thumbnail: 'https://via.placeholder.com/400x800?text=Loading...',
    fontSize: 30,
    fontColor: '#FFFF00',
    fontFamily: 'Roboto',
  ),
  PostItemStruct(
    postId: 1,
    mediaType: 'audio',
    mediaUrl:
        'https://iynebazmhdpwwtmfqghx.supabase.co/storage/v1/object/public/sermon//uploadedAudio',
    textContent: '',
    textBackground: '#000000',
    audioBackground: '#800080',
    imageBashString: 'https://via.placeholder.com/400x800?text=Loading...',
    thumbnail: 'https://via.placeholder.com/400x800?text=Loading...',
    fontSize: null,
    fontColor: null,
    fontFamily: null,
  ),
];