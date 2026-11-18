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
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';

class Amplitude {
  final double current;
  final double max;

  Amplitude({required this.current, required this.max});
}

class AudioRecorder extends StatefulWidget {
  const AudioRecorder({
    super.key,
    this.width,
    this.height,
    this.onFinished,
    this.primaryColor,
    this.maxDuration = const Duration(minutes: 10),
    this.showWaveform = true,
    this.showTimer = true,
    this.autoStart = false,
    this.compactMode = false,
  });

  final double? width;
  final double? height;
  final Future Function(FFUploadedFile? recordedFile)? onFinished;
  final Color? primaryColor;
  final Duration maxDuration;
  final bool showWaveform;
  final bool showTimer;
  final bool autoStart;
  final bool compactMode;

  @override
  State<AudioRecorder> createState() => _AudioRecorderState();
}

class _AudioRecorderState extends State<AudioRecorder>
    with TickerProviderStateMixin {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final FlutterSoundPlayer _player = FlutterSoundPlayer();

  String? _recordedFilePath;
  bool _isRecording = false;
  bool _isPaused = false;
  bool _isPlaying = false;
  bool _showReview = false;
  String? _recordingName;
  bool _hasPermission = false;
  bool _isInitialized = false;
  bool _initializationFailed = false;

  Duration _recordingDuration = Duration.zero;
  Duration _playbackPosition = Duration.zero;
  double _playbackSliderValue = 0.0;

  late AnimationController _waveformController;
  late Animation<double> _waveformAnimation;

  StreamController<Amplitude> _waveformStreamController =
      StreamController<Amplitude>.broadcast();
  Timer? _recordingTimer;
  Timer? _playbackTimer;
  StreamSubscription<RecordingDisposition>? _recordingSubscription;
  StreamSubscription<PlaybackDisposition>? _playbackSubscription;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initializeAudio().catchError((e) {
      debugPrint('Initialization error: $e');
      if (mounted) {
        setState(() {
          _initializationFailed = true;
        });
      }
    });
  }

  Future<void> _initializeAudio() async {
    try {
      await _checkAndRequestPermissions();
      if (_hasPermission) {
        await _initializeRecorder();
        if (widget.autoStart && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _startRecording();
          });
        }
      }
    } catch (e) {
      debugPrint('Audio initialization failed: $e');
      if (mounted) {
        setState(() {
          _initializationFailed = true;
        });
      }
      _showErrorSnackBar('Failed to initialize audio');
    }
  }

  Future<void> _checkAndRequestPermissions() async {
    try {
      final micStatus = await Permission.microphone.request();
      final storageStatus = await Permission.storage.request();

      if (mounted) {
        setState(() {
          _hasPermission = micStatus.isGranted && storageStatus.isGranted;
        });
      }

      if (!_hasPermission) {
        _showPermissionDeniedMessage();
      }
    } catch (e) {
      debugPrint('Permission error: $e');
      if (mounted) {
        _showErrorSnackBar('Failed to check permissions');
      }
    }
  }

  Future<void> _initializeRecorder() async {
    try {
      debugPrint('Initializing recorder...');
      await _recorder.openRecorder();
      await _player.openPlayer();
      debugPrint('Recorder initialized successfully');

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _initializationFailed = false;
        });
      }
    } catch (e) {
      debugPrint('Recorder initialization error: $e');
      if (mounted) {
        setState(() {
          _initializationFailed = true;
        });
      }
      rethrow;
    }
  }

  void _showPermissionDeniedMessage() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              const Text('Microphone permission is required to record audio'),
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () => openAppSettings(),
          ),
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _initAnimations() {
    _waveformController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _waveformAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _waveformController,
        curve: Curves.easeInOut,
      ),
    );
  }

  Future<String> _getTempFilePath() async {
    final directory = await getTemporaryDirectory();
    return '${directory.path}/recording_${Uuid().v4()}.aac';
  }

  Future<void> _startRecording() async {
    if (!_hasPermission || !_isInitialized) {
      await _checkAndRequestPermissions();
      return;
    }

    try {
      _recordedFilePath = await _getTempFilePath();

      await _recorder.startRecorder(
        toFile: _recordedFilePath,
        codec: Codec.aacADTS,
      );

      _recordingSubscription = _recorder.onProgress?.listen((disposition) {
        if (!_waveformStreamController.isClosed) {
          _waveformStreamController.add(Amplitude(
            current: disposition.decibels ?? 0,
            max: 120,
          ));
        }
      });

      setState(() {
        _isRecording = true;
        _isPaused = false;
        _recordingDuration = Duration.zero;
        _showReview = false;
      });

      _waveformController.repeat(reverse: true);

      _recordingTimer?.cancel();
      _recordingTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!_isPaused && mounted) {
          setState(() {
            _recordingDuration += const Duration(milliseconds: 100);
          });

          if (_recordingDuration >= widget.maxDuration) {
            _stopRecording();
          }
        }
      });
    } catch (e) {
      debugPrint('Error starting recording: $e');
      _showErrorSnackBar('Failed to start recording');
    }
  }

  Future<void> _pauseRecording() async {
    try {
      await _recorder.pauseRecorder();
      _recordingSubscription?.pause();
      setState(() {
        _isPaused = true;
      });
      _recordingTimer?.cancel();
      _waveformController.stop();
    } catch (e) {
      debugPrint('Error pausing recording: $e');
      _showErrorSnackBar('Failed to pause recording');
    }
  }

  Future<void> _resumeRecording() async {
    try {
      await _recorder.resumeRecorder();
      _recordingSubscription?.resume();
      setState(() {
        _isPaused = false;
      });
      _waveformController.repeat(reverse: true);

      _recordingTimer?.cancel();
      _recordingTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (mounted) {
          setState(() {
            _recordingDuration += const Duration(milliseconds: 100);
          });

          if (_recordingDuration >= widget.maxDuration) {
            _stopRecording();
          }
        }
      });
    } catch (e) {
      debugPrint('Error resuming recording: $e');
      _showErrorSnackBar('Failed to resume recording');
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _recorder.stopRecorder();
      _recordingSubscription?.cancel();
      _recordingTimer?.cancel();
      _waveformController.stop();

      setState(() {
        _isRecording = false;
        _isPaused = false;
      });

      _askForRecordingName();
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      _showErrorSnackBar('Failed to stop recording');
    }
  }

  void _askForRecordingName() async {
    final controller = TextEditingController(
      text: 'Recording ${DateTime.now().toString().substring(0, 16)}',
    );

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Name your recording'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Recording name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          maxLength: 50,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      setState(() {
        _recordingName = name;
        _showReview = true;
      });
    } else {
      await _deleteRecording();
    }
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
              _playbackPosition = Duration.zero;
              _playbackSliderValue = 0.0;
            });
          }
        },
      );

      _playbackSubscription = _player.onProgress?.listen((disposition) {
        if (mounted) {
          setState(() {
            _playbackPosition = disposition.position;
            _recordingDuration = disposition.duration; // â this is correct
            _playbackSliderValue =
                disposition.position.inMilliseconds.toDouble();
          });
        }
      });

      setState(() {
        _isPlaying = true;
      });

      _playbackSubscription = _player.onProgress?.listen((disposition) {
        if (mounted) {
          setState(() {
            _playbackPosition = disposition.position;
            _playbackSliderValue =
                disposition.position.inMilliseconds.toDouble();
          });
        }
      });

      _playbackTimer?.cancel();
      _playbackTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!_isPlaying) {
          timer.cancel();
        }
      });
    } catch (e) {
      debugPrint('Error playing recording: $e');
      _showErrorSnackBar('Failed to play recording');
    }
  }

  Future<void> _pausePlayback() async {
    try {
      await _player.pausePlayer();
      setState(() {
        _isPlaying = false;
      });
      _playbackSubscription?.cancel();
      _playbackTimer?.cancel();
    } catch (e) {
      debugPrint('Error pausing playback: $e');
      _showErrorSnackBar('Failed to pause playback');
    }
  }

  Future<void> _seekPlayback(double value) async {
    setState(() {
      _playbackSliderValue = value;
      _playbackPosition = Duration(milliseconds: value.toInt());
    });

    if (_isPlaying) {
      try {
        await _player.seekToPlayer(Duration(milliseconds: value.toInt()));
      } catch (e) {
        debugPrint('Error seeking playback: $e');
      }
    }
  }

  Future<void> _deleteRecording() async {
    try {
      if (_recordedFilePath != null) {
        final file = File(_recordedFilePath!);
        if (await file.exists()) {
          await file.delete();
        }
      }

      setState(() {
        _recordedFilePath = null;
        _recordingName = null;
        _showReview = false;
        _recordingDuration = Duration.zero;
        _playbackPosition = Duration.zero;
        _playbackSliderValue = 0.0;
        _isPlaying = false;
      });
    } catch (e) {
      debugPrint('Error deleting recording: $e');
      _showErrorSnackBar('Failed to delete recording');
    }
  }

  Future<void> _confirmRecording() async {
    if (_recordedFilePath == null || _recordingName == null) return;

    try {
      final file = File(_recordedFilePath!);
      final bytes = await file.readAsBytes();

      final uploadedFile = FFUploadedFile(
        name: '$_recordingName.aac',
        bytes: Uint8List.fromList(bytes),
      );

      if (widget.onFinished != null) {
        await widget.onFinished!(uploadedFile);
      }
    } catch (e) {
      debugPrint('Error confirming recording: $e');
      _showErrorSnackBar('Failed to save recording');
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours > 0 ? '${twoDigits(duration.inHours)}:' : '';
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours$minutes:$seconds';
  }

  Widget _buildWaveform() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;

    return StreamBuilder<Amplitude>(
      stream: _waveformStreamController.stream,
      builder: (context, snapshot) {
        final amplitude = snapshot.data?.current ?? 0;
        final normalizedAmplitude = amplitude / 120;

        return AnimatedBuilder(
          animation: _waveformAnimation,
          builder: (context, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(20, (index) {
                final height = math.max(
                    4.0,
                    24.0 *
                        normalizedAmplitude *
                        _waveformAnimation.value *
                        (0.5 + math.sin(index * math.pi / 10) * 0.5));

                return Container(
                  width: 3,
                  height: height,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: effectivePrimaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }

  Widget _buildPlaybackControls() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonForeground = isDark ? Colors.black : Colors.white;

    return Column(
      children: [
        Slider(
          min: 0,
          max: _recordingDuration.inMilliseconds.toDouble(),
          value: _playbackSliderValue.clamp(
              0, _recordingDuration.inMilliseconds.toDouble()),
          onChanged: _seekPlayback,
          activeColor: effectivePrimaryColor,
          inactiveColor: effectivePrimaryColor.withOpacity(0.3),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_playbackPosition),
                style: theme.bodySmall,
              ),
              IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: effectivePrimaryColor,
                  size: 32,
                ),
                onPressed: () {
                  if (_isPlaying) {
                    _pausePlayback();
                  } else {
                    _playRecording();
                  }
                },
              ),
              Text(
                _formatDuration(_recordingDuration),
                style: theme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingControls() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;

    return Column(
      children: [
        if (widget.showWaveform) _buildWaveform(),
        if (widget.showTimer) ...[
          const SizedBox(height: 16),
          Text(
            _formatDuration(_recordingDuration),
            style: theme.headlineSmall,
          ),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isPaused)
              IconButton(
                icon: const Icon(Icons.delete, size: 32),
                color: Colors.red,
                onPressed: _deleteRecording,
              ),
            const SizedBox(width: 24),
            ElevatedButton(
              onPressed: () {
                if (_isPaused) {
                  _resumeRecording();
                } else {
                  _pauseRecording();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _isPaused ? Colors.green : Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Icon(
                _isPaused ? Icons.mic : Icons.pause,
                size: 24,
              ),
            ),
            const SizedBox(width: 24),
            ElevatedButton(
              onPressed: _stopRecording,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Icon(Icons.stop, size: 24),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStartRecordingButton() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonForeground = isDark ? Colors.black : Colors.white;

    return ElevatedButton(
      onPressed: _startRecording,
      style: ElevatedButton.styleFrom(
        backgroundColor: effectivePrimaryColor,
        foregroundColor: buttonForeground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.mic, size: 24),
          const SizedBox(width: 8),
          Text(
            'Start Recording',
            style: theme.titleMedium.override(
              color: buttonForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewControls() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonForeground = isDark ? Colors.black : Colors.white;

    return Column(
      children: [
        Text(
          _recordingName ?? 'Recording',
          style: theme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          _formatDuration(_recordingDuration),
          style: theme.bodySmall,
        ),
        const SizedBox(height: 16),
        _buildPlaybackControls(),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton(
              onPressed: _deleteRecording,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Delete'),
            ),
            ElevatedButton(
              onPressed: _confirmRecording,
              style: ElevatedButton.styleFrom(
                backgroundColor: effectivePrimaryColor,
                foregroundColor: buttonForeground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Confirm'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPermissionDeniedView() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonForeground = isDark ? Colors.black : Colors.white;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.mic_off, size: 48, color: Colors.red),
        const SizedBox(height: 16),
        Text(
          'Microphone Access Required',
          style: theme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Please grant microphone permission to use the recorder',
          textAlign: TextAlign.center,
          style: theme.bodySmall,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _checkAndRequestPermissions,
          style: ElevatedButton.styleFrom(
            backgroundColor: effectivePrimaryColor,
            foregroundColor: buttonForeground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('Grant Permission'),
        ),
      ],
    );
  }

  Widget _buildInitializationFailedView() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonForeground = isDark ? Colors.black : Colors.white;

    return Column(
      children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.red),
        const SizedBox(height: 16),
        Text(
          'Audio system failed to initialize',
          style: theme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _initializeAudio,
          style: ElevatedButton.styleFrom(
            backgroundColor: effectivePrimaryColor,
            foregroundColor: buttonForeground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _buildInitializingIndicator() {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;

    return Column(
      children: [
        const SizedBox(height: 16),
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(effectivePrimaryColor),
        ),
        const SizedBox(height: 16),
        Text(
          'Setting up audio...',
          style: theme.bodySmall,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _playbackTimer?.cancel();
    _recordingSubscription?.cancel();
    _playbackSubscription?.cancel();
    _waveformStreamController.close();
    _waveformController.dispose();
    _recorder.closeRecorder();
    _player.closePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final effectivePrimaryColor = widget.primaryColor ?? theme.primary;

    return Container(
      width: widget.width ?? MediaQuery.of(context).size.width,
      height: widget.height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.secondaryBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.1),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_hasPermission) _buildPermissionDeniedView(),
          if (_hasPermission && !_showReview) ...[
            if (!widget.compactMode) ...[
              Text(
                _initializationFailed
                    ? 'Initialization Failed'
                    : _isRecording
                        ? 'Recording...'
                        : _isInitialized
                            ? 'Ready to record'
                            : 'Initializing...',
                style: theme.titleMedium,
              ),
              const SizedBox(height: 16),
            ],
            if (_initializationFailed) _buildInitializationFailedView(),
            if (!_initializationFailed && _isRecording)
              _buildRecordingControls(),
            if (!_initializationFailed && !_isRecording && _isInitialized)
              _buildStartRecordingButton(),
            if (!_initializationFailed && !_isInitialized)
              _buildInitializingIndicator(),
          ],
          if (_showReview) _buildReviewControls(),
        ],
      ),
    );
  }
}