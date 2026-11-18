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

import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji_picker;
import 'package:permission_handler/permission_handler.dart';
import 'package:shimmer/shimmer.dart';
import 'package:characters/characters.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:waveform_flutter/waveform_flutter.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';

class MessageInputBar extends StatefulWidget {
  const MessageInputBar({
    super.key,
    this.width,
    this.height,
    required this.hintText,
    required this.onSendMessage,
    required this.onRecordAudio,
    required this.onAttachFile,
    required this.onTakePhoto,
    this.replyPreview,
    this.onCancelReply,
    this.primaryColor,
    this.emojiPickerBackgroundColor,
    this.emojiPickerIconColor,
    this.sendButtonColor,
  });

  final double? width;
  final double? height;
  final String hintText;
  final Future<dynamic> Function(String message) onSendMessage;
  final Future<dynamic> Function(String path) onRecordAudio;
  final Future<dynamic> Function() onAttachFile;
  final Future<dynamic> Function() onTakePhoto;
  final Widget? replyPreview;
  final Future<dynamic> Function()? onCancelReply;
  final Color? primaryColor;
  final Color? emojiPickerBackgroundColor;
  final Color? emojiPickerIconColor;
  final Color? sendButtonColor;

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showEmojiPicker = false;
  bool _isInitialized = false;
  bool _isInitializing = false;

  late FlutterSoundRecorder _recorder;
  late FlutterSoundPlayer _player;
  late Directory _appDirectory;

  bool _isRecording = false;
  bool _isLocked = false;
  bool _isPaused = false;
  bool _isPlaying = false;
  String? _recordedFilePath;
  Duration _recordingDuration = Duration.zero;
  Duration _totalRecordingDuration = Duration.zero;
  Duration _playbackPosition = Duration.zero;

  Offset _dragOffset = Offset.zero;
  bool _showCancelRecording = false;
  bool _showLockIndicator = false;
  bool _showRecordingUI = false;
  bool _showFloatingLockWidget = false;
  bool _isDraggingSlider = false;
  double _sliderValue = 0.0;

  late AnimationController _micScaleController;
  late AnimationController _floatingWidgetSlideController;
  late AnimationController _slideToCancelFadeController;
  late AnimationController _lockBounceController;
  late AnimationController _arrowSlideController;
  late AnimationController _arrowFadeController;

  final ValueNotifier<String> _recordingTimerText = ValueNotifier("00:00");
  final ValueNotifier<String> _playbackTimerText = ValueNotifier("00:00");
  final StreamController<Amplitude> _waveformStreamController =
      StreamController<Amplitude>.broadcast();
  final _debounceTimer = DebounceTimer(milliseconds: 300);
  final List<Amplitude> _amplitudeHistory = [];

  Timer? _recordingTimer;
  Timer? _playbackPositionTimer;
  StreamSubscription<PlaybackDisposition>? _playbackSubscription;
  StreamSubscription<RecordingDisposition>? _recordingSubscription;

  @override
  void initState() {
    super.initState();
    _initAudioControllers();
    _textController.addListener(_handleTextChange);
    _initializeAnimations();
  }

  Color get _primaryColor =>
      widget.primaryColor ?? Theme.of(context).colorScheme.primary;
  Color get _onPrimaryColor => Theme.of(context).colorScheme.onPrimary;
  Color get _surfaceColor => Theme.of(context).colorScheme.surface;
  Color get _onSurfaceColor => Theme.of(context).colorScheme.onSurface;
  Color get _surfaceVariant => Theme.of(context).colorScheme.surfaceVariant;
  Color get _onSurfaceVariant => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _outlineColor => Theme.of(context).colorScheme.outline;
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  void _initAudioControllers() {
    _recorder = FlutterSoundRecorder();
    _player = FlutterSoundPlayer();
  }

  void _initializeAnimations() {
    _micScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _floatingWidgetSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideToCancelFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      value: 1.0,
    );

    _lockBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _lockBounceController.reverse();
        }
      });

    _arrowSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _arrowFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  void _handleTextChange() {
    _debounceTimer.run(() {
      if (mounted) setState(() {});
    });
  }

  Future<bool> _ensureMicPermission() async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;

    status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _initializeRecorder() async {
    if (_isInitializing || _isInitialized) return;
    setState(() => _isInitializing = true);

    try {
      _appDirectory = await getApplicationDocumentsDirectory();
      await _recorder.openRecorder();
      await _player.openPlayer();

      if (!await _recorder.isEncoderSupported(Codec.aacADTS)) {
        throw Exception('Codec not supported');
      }

      setState(() => _isInitialized = true);
    } catch (e) {
      debugPrint('Error initializing recorder: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Audio initialization failed: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isInitializing = false);
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_handleTextChange);
    _textController.dispose();
    _focusNode.dispose();
    _recorder.closeRecorder();
    _player.closePlayer();
    _recordingTimerText.dispose();
    _playbackTimerText.dispose();
    _waveformStreamController.close();
    _micScaleController.dispose();
    _floatingWidgetSlideController.dispose();
    _slideToCancelFadeController.dispose();
    _lockBounceController.dispose();
    _arrowSlideController.dispose();
    _arrowFadeController.dispose();
    _recordingTimer?.cancel();
    _playbackPositionTimer?.cancel();
    _playbackSubscription?.cancel();
    _recordingSubscription?.cancel();
    _debounceTimer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Future<void> _startRecording() async {
    if (!_isInitialized && !_isInitializing) {
      await _initializeRecorder();
    }

    if (!_isInitialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Audio recorder is initializing')),
        );
      }
      return;
    }

    final hasPermission = await _ensureMicPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission is required.')),
        );
      }
      return;
    }

    try {
      final uuid = const Uuid().v4();
      _recordedFilePath = '${_appDirectory.path}/recording_$uuid.aac';

      setState(() {
        _isRecording = true;
        _showRecordingUI = true;
        _isLocked = false;
        _isPaused = false;
        _recordingDuration = Duration.zero;
        _totalRecordingDuration = Duration.zero;
        _recordingTimerText.value = '00:00';
        _showCancelRecording = true;
        _showFloatingLockWidget = true;
      });

      _micScaleController.forward();
      _floatingWidgetSlideController.forward();
      _slideToCancelFadeController.forward();

      await _recorder.startRecorder(
        toFile: _recordedFilePath,
        codec: Codec.aacADTS,
      );

      // Setup recording subscription for waveform
      _recordingSubscription = _recorder.onProgress?.listen((disposition) {
        if (!_isPaused && !_isLocked) {
          _waveformStreamController.add(Amplitude(
            current: disposition.decibels ?? 0,
            max: 120, // Max dB for typical microphone input
          ));
        }
      });

      _recordingTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!_isPaused && !_isLocked) {
          _recordingDuration += const Duration(milliseconds: 100);
          _totalRecordingDuration += const Duration(milliseconds: 100);
          _recordingTimerText.value = _formatDuration(_totalRecordingDuration);
        }
      });
    } catch (e) {
      debugPrint('Error starting recording: $e');
      _resetRecordingState();
    }
  }

  Future<void> _pauseRecording() async {
    try {
      await _recorder.pauseRecorder();
      setState(() {
        _isPaused = true;
        _isPlaying = false;
      });
      _recordingTimer?.cancel();
      _recordingSubscription?.pause();
    } catch (e) {
      debugPrint('Error pausing recording: $e');
    }
  }

  Future<void> _resumeRecording() async {
    try {
      if (_isPlaying) {
        await _pausePlayback();
      }

      await _recorder.resumeRecorder();
      setState(() => _isPaused = false);

      _recordingSubscription?.resume();

      _recordingTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!_isPaused && !_isLocked) {
          _recordingDuration += const Duration(milliseconds: 100);
          _totalRecordingDuration += const Duration(milliseconds: 100);
          _recordingTimerText.value = _formatDuration(_totalRecordingDuration);
        }
      });
    } catch (e) {
      debugPrint('Error resuming recording: $e');
    }
  }

  Future<void> _stopRecording({bool shouldSend = true}) async {
    try {
      await _recorder.stopRecorder();
      _recordingTimer?.cancel();
      _recordingSubscription?.cancel();

      _resetRecordingState();

      if (shouldSend && _recordedFilePath != null) {
        await widget.onRecordAudio(_recordedFilePath!);
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      _resetRecordingState();
    }
  }

  void _resetRecordingState() {
    setState(() {
      _isRecording = false;
      _isLocked = false;
      _isPaused = false;
      _isPlaying = false;
      _showRecordingUI = false;
      _showLockIndicator = false;
      _showFloatingLockWidget = false;
      _showCancelRecording = false;
      _playbackPosition = Duration.zero;
      _sliderValue = 0.0;
    });
    _micScaleController.reverse();
    _floatingWidgetSlideController.reverse();
    _slideToCancelFadeController.reverse();
  }

  Future<void> _lockRecording() async {
    setState(() {
      _isLocked = true;
      _showFloatingLockWidget = false;
    });
    _slideToCancelFadeController.reverse();
    _showCancelRecording = false;

    _lockBounceController.forward();
  }

  Future<void> _playRecording() async {
    if (_recordedFilePath == null) return;

    try {
      await _player.startPlayer(
        fromURI: _recordedFilePath,
        codec: Codec.aacADTS,
        whenFinished: () {
          if (mounted) {
            setState(() {
              _isPlaying = false;
              _playbackTimerText.value =
                  _formatDuration(_totalRecordingDuration);
              _playbackPosition = Duration.zero;
              _sliderValue = 0.0;
            });
          }
        },
      );

      setState(() {
        _isPlaying = true;
        _playbackTimerText.value = _formatDuration(_totalRecordingDuration);
      });

      _playbackSubscription = _player.onProgress?.listen((disposition) {
        if (!_isDraggingSlider && mounted) {
          setState(() {
            _playbackPosition = disposition.position;
            _sliderValue = disposition.position.inMilliseconds.toDouble();
            _playbackTimerText.value =
                _formatDuration(_totalRecordingDuration - disposition.position);
          });
        }
      });

      _playbackPositionTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!_isDraggingSlider && _isPlaying && !_isPaused) {
          setState(() {
            _sliderValue = (_sliderValue + 100).clamp(
              0.0,
              _totalRecordingDuration.inMilliseconds.toDouble(),
            );
            _playbackPosition = Duration(milliseconds: _sliderValue.toInt());
            _playbackTimerText.value =
                _formatDuration(_totalRecordingDuration - _playbackPosition);
          });
        }
      });
    } catch (e) {
      debugPrint('Error playing recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error playing recording: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _pausePlayback() async {
    try {
      await _player.pausePlayer();
      setState(() => _isPlaying = false);
      _playbackSubscription?.cancel();
      _playbackPositionTimer?.cancel();
    } catch (e) {
      debugPrint('Error pausing playback: $e');
    }
  }

  Future<void> _handleDragUpdate(LongPressMoveUpdateDetails details) async {
    final dx = details.localOffsetFromOrigin.dx.clamp(-150.0, 0.0);
    final dy = details.localOffsetFromOrigin.dy.clamp(-150.0, 0.0);

    setState(() {
      _dragOffset = Offset(dx, dy);

      if (dx < -50 && !_showCancelRecording) {
        _showCancelRecording = true;
      } else if (dx >= -50 && _showCancelRecording) {
        _showCancelRecording = false;
      }

      if (dy < -50 && !_showLockIndicator) {
        _showLockIndicator = true;
        _arrowSlideController.forward();
        _arrowFadeController.forward();
      } else if (dy >= -50 && _showLockIndicator) {
        _showLockIndicator = false;
        _arrowSlideController.reverse();
        _arrowFadeController.reverse();
      }
    });
  }

  Future<void> _handleDragEnd(LongPressEndDetails details) async {
    if (!_isLocked) {
      if (_showCancelRecording) {
        await _stopRecording(shouldSend: false);
      } else if (_showLockIndicator) {
        await _lockRecording();
      } else {
        await _stopRecording(shouldSend: true);
      }
    }

    setState(() {
      _dragOffset = Offset.zero;
      _showCancelRecording = false;
      _showLockIndicator = _isRecording;
      _arrowSlideController.stop();
      _arrowFadeController.reverse();
    });
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
      if (_showEmojiPicker) {
        _focusNode.unfocus();
      } else {
        _focusNode.requestFocus();
      }
    });
  }

  void _onBackspacePressed() {
    final text = _textController.text;
    if (text.isEmpty) return;

    final characters = text.characters;
    final newText = characters.skipLast(1).toString();

    _textController.text = newText;
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: newText.length),
    );
  }

  Future<void> _sendMessage() async {
    if (_textController.text.trim().isEmpty) return;
    final message = _textController.text;
    _textController.clear();
    await widget.onSendMessage(message);
  }

  Widget _buildSendButton() {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.sendButtonColor ?? _primaryColor,
      ),
      child: IconButton(
        icon: Icon(Icons.send, color: _onPrimaryColor, size: 28),
        padding: const EdgeInsets.all(12),
        onPressed: _sendMessage,
      ),
    );
  }

  Widget _buildLockHintColumn() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(
          parent: _floatingWidgetSlideController,
          curve: Curves.easeOutBack,
        ),
      ),
      child: FadeTransition(
        opacity: _floatingWidgetSlideController,
        child: Container(
          width: 48,
          height: 80,
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _showLockIndicator
                    ? Column(
                        children: [
                          FadeTransition(
                            opacity: _arrowFadeController,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.5),
                                end: Offset.zero,
                              ).animate(_arrowSlideController),
                              child: Icon(Icons.arrow_upward,
                                  size: 24, color: _outlineColor),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Swipe up to lock',
                            style: TextStyle(
                              fontSize: 10,
                              color: _outlineColor,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(height: 24),
              ),
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: _lockBounceController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_lockBounceController.value * 0.2),
                    child: Icon(Icons.lock, size: 24, color: _outlineColor),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onLongPressStart: (_) => _startRecording(),
      onLongPressMoveUpdate: _handleDragUpdate,
      onLongPressEnd: _handleDragEnd,
      child: Transform.translate(
        offset: _dragOffset,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 1.3).animate(
            CurvedAnimation(
              parent: _micScaleController,
              curve: Curves.easeOutBack,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primaryColor,
              boxShadow: _isRecording
                  ? [
                      BoxShadow(
                        color: _primaryColor.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 3,
                      )
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                _isRecording ? Icons.mic : Icons.mic_none,
                color: _onPrimaryColor,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    if (widget.replyPreview == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _surfaceVariant,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 40,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(child: widget.replyPreview!),
          IconButton(
            icon: Icon(Icons.close, size: 18, color: _onSurfaceVariant),
            onPressed: () async {
              if (widget.onCancelReply != null) {
                await widget.onCancelReply!();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.emoji_emotions_outlined,
              color: _showEmojiPicker
                  ? Colors.amber[600]
                  : (widget.emojiPickerIconColor ?? _onSurfaceVariant),
            ),
            onPressed: _toggleEmojiPicker,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  hintStyle:
                      TextStyle(color: _onSurfaceVariant.withOpacity(0.6)),
                ),
                style: TextStyle(
                  color: _onSurfaceColor,
                ),
                maxLines: 5,
                minLines: 1,
                onSubmitted: (value) => _sendMessage(),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.camera_alt_outlined,
              color: _onSurfaceVariant,
            ),
            onPressed: widget.onTakePhoto,
          ),
          IconButton(
            icon: Icon(
              Icons.attach_file_outlined,
              color: _onSurfaceVariant,
            ),
            onPressed: widget.onAttachFile,
          ),
        ],
      ),
    );
  }

  Widget _buildInitializationIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 8),
          Text('Initializing audio recorder...'),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 250,
      child: emoji_picker.EmojiPicker(
        onEmojiSelected: (category, emoji) {
          _textController
            ..text += emoji.emoji
            ..selection = TextSelection.fromPosition(
              TextPosition(offset: _textController.text.length),
            );
        },
        onBackspacePressed: _onBackspacePressed,
        config: emoji_picker.Config(
          height: 256,
          checkPlatformCompatibility: true,
          emojiViewConfig: emoji_picker.EmojiViewConfig(
            backgroundColor: widget.emojiPickerBackgroundColor ?? _surfaceColor,
            columns: 7,
            emojiSizeMax: 24.0,
          ),
          categoryViewConfig: emoji_picker.CategoryViewConfig(
            backgroundColor: _surfaceColor,
            indicatorColor: _primaryColor,
            iconColor: _onSurfaceColor,
          ),
        ),
      ),
    );
  }

  Widget _buildPlayPauseButton() {
    return IconButton(
      icon: Icon(
        _isPlaying ? Icons.pause : Icons.play_arrow,
        color: _isPlaying ? Colors.orange : Colors.green,
        size: 24,
      ),
      onPressed: () {
        if (_isPlaying) {
          _pausePlayback();
        } else {
          _playRecording();
        }
      },
    );
  }

  Widget _buildRecordingControls() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red, size: 24),
            onPressed: () => _stopRecording(shouldSend: false),
          ),
          IconButton(
            icon: Icon(
              _isPaused ? Icons.mic : Icons.pause,
              color: _isPaused ? Colors.blue : Colors.orange,
              size: 24,
            ),
            onPressed: () {
              _isPaused ? _resumeRecording() : _pauseRecording();
            },
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primaryColor,
            ),
            child: IconButton(
              icon: Icon(Icons.send, color: _onPrimaryColor, size: 20),
              padding: const EdgeInsets.all(8),
              onPressed: () => _stopRecording(shouldSend: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBetterWaveformVisualizer() {
    return SizedBox(
      height: 40,
      child: StreamBuilder<Amplitude>(
        stream: _waveformStreamController.stream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Container();

          _amplitudeHistory.add(snapshot.data!);
          if (_amplitudeHistory.length > 50) {
            _amplitudeHistory.removeAt(0); // Keep the last 50 bars
          }

          return Row(
            children: _amplitudeHistory.map((amplitude) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 1),
                child: WaveFormBar(
                  amplitude: amplitude,
                  color: _primaryColor,
                  maxHeight: 40,
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildPlaybackSlider() {
    return SliderTheme(
      data: SliderThemeData(
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        activeTrackColor: _primaryColor,
        inactiveTrackColor: _primaryColor.withOpacity(0.3),
      ),
      child: Slider(
        min: 0.0,
        max: _totalRecordingDuration.inMilliseconds.toDouble(),
        value: _sliderValue.clamp(
          0.0,
          _totalRecordingDuration.inMilliseconds.toDouble(),
        ),
        onChanged: (value) {
          setState(() {
            _isDraggingSlider = true;
            _sliderValue = value;
            _playbackPosition = Duration(milliseconds: value.toInt());
            _playbackTimerText.value =
                _formatDuration(_totalRecordingDuration - _playbackPosition);
          });
        },
        onChangeEnd: (value) async {
          if (_isPlaying) {
            await _player.seekToPlayer(Duration(milliseconds: value.toInt()));
          }
          setState(() {
            _isDraggingSlider = false;
          });
        },
      ),
    );
  }

  Widget _buildRecordingHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_isPaused)
          _buildPlayPauseButton()
        else
          Icon(Icons.mic, color: Colors.red, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: _isPlaying
              ? _buildPlaybackSlider()
              : _buildBetterWaveformVisualizer(),
        ),
        const SizedBox(width: 8),
        ValueListenableBuilder<String>(
          valueListenable:
              _isPlaying ? _playbackTimerText : _recordingTimerText,
          builder: (_, value, __) => Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _onSurfaceColor,
            ),
          ),
        ),
        if (!_isLocked && !_isPaused) ...[
          const SizedBox(width: 8),
          FadeTransition(
            opacity: _slideToCancelFadeController,
            child: Shimmer.fromColors(
              baseColor: _outlineColor,
              highlightColor: _surfaceColor,
              child: Row(
                children: [
                  Icon(Icons.arrow_back, color: _outlineColor),
                  const SizedBox(width: 4),
                  Text(
                    "Slide to cancel",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _outlineColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRecordingContent() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _buildRecordingHeader(),
          if (_isLocked || _isPaused) _buildRecordingControls(),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return _textController.text.trim().isEmpty
        ? _buildMicButton()
        : _buildSendButton();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildReplyPreview(),
        Container(
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            color: _surfaceColor,
            border: Border(
              top:
                  BorderSide(color: _outlineColor.withOpacity(0.5), width: 0.5),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  if (_isInitializing) _buildInitializationIndicator(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _showRecordingUI
                              ? _buildRecordingContent()
                              : _buildInputField(),
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (!_isLocked) _buildActionButton(),
                    ],
                  ),
                ],
              ),
              if (_showFloatingLockWidget && !_isLocked)
                Positioned(
                  bottom: 70,
                  right: 20,
                  child: _buildLockHintColumn(),
                ),
            ],
          ),
        ),
        if (_showEmojiPicker) _buildEmojiPicker(),
      ],
    );
  }
}

class DebounceTimer {
  final int milliseconds;
  Timer? _timer;

  DebounceTimer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}