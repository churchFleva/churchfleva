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

import 'package:just_audio/just_audio.dart' as just_audio;
import 'package:rxdart/rxdart.dart';
import 'package:audio_session/audio_session.dart';

class AudioPlayerCustom extends StatefulWidget {
  const AudioPlayerCustom({
    super.key,
    this.width,
    this.height,
    required this.audioUrl,
    this.title,
    this.showSpeedControl,
    this.onClickDownload,
    this.backGroundColor,
    this.buttonsColor,
    this.showDownloadButton,
    this.seekBarActiveColor,
    this.seekBarInactiveColor,
    this.titleColor,
  });

  final double? width;
  final double? height;
  final String audioUrl;
  final String? title;
  final bool? showSpeedControl;
  final Future Function(String fileUrl)? onClickDownload;
  final Color? backGroundColor;
  final Color? buttonsColor;
  final bool? showDownloadButton;
  final Color? seekBarActiveColor;
  final Color? seekBarInactiveColor;
  final Color? titleColor;

  @override
  State<AudioPlayerCustom> createState() => _AudioPlayerCustomState();
}

class _AudioPlayerCustomState extends State<AudioPlayerCustom>
    with WidgetsBindingObserver {
  final just_audio.AudioPlayer _audioPlayer = just_audio.AudioPlayer();
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String? _extractedTitle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _extractTitleFromUrl();
    _initAudioPlayer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _audioPlayer.stop();
    }
  }

  void _extractTitleFromUrl() {
    try {
      final uri = Uri.parse(widget.audioUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        String lastSegment = pathSegments.last;
        // Remove query parameters if any
        lastSegment = lastSegment.split('?').first;
        // Remove file extension
        final dotIndex = lastSegment.lastIndexOf('.');
        if (dotIndex != -1) {
          lastSegment = lastSegment.substring(0, dotIndex);
        }
        // Replace separators with spaces and capitalize
        lastSegment = lastSegment.replaceAll(RegExp(r'[-_]'), ' ');
        _extractedTitle = lastSegment.split(' ').map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        }).join(' ');
      }
    } catch (e) {
      // If extraction fails, _extractedTitle remains null
    }
  }

  Future<void> _initAudioPlayer() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());

      _audioPlayer.playbackEventStream.listen((event) {}, onError: (e) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = e.toString();
          });
        }
      });

      await _audioPlayer.setAudioSource(
          just_audio.AudioSource.uri(Uri.parse(widget.audioUrl)));

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Failed to load audio: ${e.toString()}';
        });
      }
    }
  }

  Stream<PositionData> get _positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
        _audioPlayer.positionStream,
        _audioPlayer.bufferedPositionStream,
        _audioPlayer.durationStream,
        (position, bufferedPosition, duration) => PositionData(
          position,
          bufferedPosition,
          duration ?? Duration.zero,
        ),
      );

  String get _displayTitle {
    // Return in order of preference:
    // 1. Explicitly provided title
    // 2. Extracted title from URL
    // 3. Raw filename from URL
    return widget.title ??
        _extractedTitle ??
        widget.audioUrl.split('/').last.split('?').first;
  }

  @override
  Widget build(BuildContext context) {
    final defaultHeight = widget.height ?? 60.0;

    return SizedBox(
      width: widget.width,
      height: defaultHeight,
      child: _isLoading
          ? _buildLoadingIndicator()
          : _hasError
              ? _buildErrorWidget()
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: widget.backGroundColor,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Play/Pause Button
                      _buildPlayButton(),
                      const SizedBox(width: 8),
                      // Main content (title + seek bar)
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _displayTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    overflow: TextOverflow.ellipsis,
                                    color: widget.titleColor,
                                  ),
                              maxLines: 1,
                            ),
                            const SizedBox(height: 4),
                            _buildSeekBar(),
                          ],
                        ),
                      ),
                      // Additional controls
                      if (widget.showSpeedControl == true) _buildSpeedButton(),
                      if (widget.showDownloadButton == true &&
                          widget.onClickDownload != null) ...[
                        const SizedBox(width: 4),
                        _buildDownloadButton(),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: widget.buttonsColor ?? Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Error loading audio',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton() {
    return StreamBuilder<just_audio.PlayerState>(
      stream: _audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;
        final playing = playerState?.playing;

        if (processingState == just_audio.ProcessingState.loading ||
            processingState == just_audio.ProcessingState.buffering) {
          return SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.buttonsColor ?? Theme.of(context).primaryColor,
            ),
          );
        } else if (playing != true) {
          return IconButton(
            icon: Icon(Icons.play_arrow, size: 24),
            color: widget.buttonsColor ?? Theme.of(context).primaryColor,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: _audioPlayer.play,
          );
        } else if (processingState != just_audio.ProcessingState.completed) {
          return IconButton(
            icon: Icon(Icons.pause, size: 24),
            color: widget.buttonsColor ?? Theme.of(context).primaryColor,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: _audioPlayer.pause,
          );
        } else {
          return IconButton(
            icon: Icon(Icons.replay, size: 24),
            color: widget.buttonsColor ?? Theme.of(context).primaryColor,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _audioPlayer.seek(Duration.zero),
          );
        }
      },
    );
  }

  Widget _buildSeekBar() {
    return StreamBuilder<PositionData>(
      stream: _positionDataStream,
      builder: (context, snapshot) {
        final positionData = snapshot.data;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor:
                    widget.seekBarActiveColor ?? Theme.of(context).primaryColor,
                inactiveTrackColor: widget.seekBarInactiveColor ??
                    Theme.of(context).dividerColor,
                thumbColor:
                    widget.seekBarActiveColor ?? Theme.of(context).primaryColor,
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
              ),
              child: Slider(
                min: 0.0,
                max: positionData?.duration.inMilliseconds.toDouble() ?? 1.0,
                value: positionData?.position.inMilliseconds.toDouble() ?? 0.0,
                onChangeStart: (_) => _audioPlayer.pause(),
                onChangeEnd: (value) {
                  _audioPlayer.seek(Duration(milliseconds: value.toInt()));
                  _audioPlayer.play();
                },
                onChanged: (value) {
                  _audioPlayer.seek(Duration(milliseconds: value.toInt()));
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(positionData?.position ?? Duration.zero),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                      ),
                ),
                Text(
                  _formatDuration(positionData?.duration ?? Duration.zero),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                      ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSpeedButton() {
    return StreamBuilder<double>(
      stream: _audioPlayer.speedStream,
      builder: (context, snapshot) {
        return TextButton(
          onPressed: () => _showSpeedSlider(context),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(36, 36),
          ),
          child: Text(
            '${snapshot.data?.toStringAsFixed(1)}x',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: widget.buttonsColor ?? Theme.of(context).primaryColor,
                ),
          ),
        );
      },
    );
  }

  Widget _buildDownloadButton() {
    return IconButton(
      icon: Icon(Icons.download, size: 20),
      color: widget.buttonsColor ?? Theme.of(context).iconTheme.color,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      onPressed: () {
        if (widget.onClickDownload != null) {
          widget.onClickDownload!(widget.audioUrl);
        }
      },
    );
  }

  void _showSpeedSlider(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Playback Speed',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            StreamBuilder<double>(
              stream: _audioPlayer.speedStream,
              builder: (context, snapshot) {
                return Slider(
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  value: snapshot.data ?? 1.0,
                  onChanged: _audioPlayer.setSpeed,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
}

class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData(this.position, this.bufferedPosition, this.duration);
}