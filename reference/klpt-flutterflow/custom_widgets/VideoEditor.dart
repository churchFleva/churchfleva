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

import '/custom_code/widgets/index.dart';
import '/custom_code/actions/index.dart';
import '/flutter_flow/custom_functions.dart';

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'dart:isolate';
import 'package:wechat_assets_picker/wechat_assets_picker.dart' as asset_picker;
import 'package:wechat_camera_picker/wechat_camera_picker.dart'
    as camera_picker;
import 'package:video_player/video_player.dart';
import 'package:blurhash_dart/blurhash_dart.dart' as blurhash_lib;
import 'package:image/image.dart' as img;
import 'package:camera/camera.dart' as camera_pkg;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pro_video_editor/pro_video_editor.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'dart:ui';
import 'package:flutter/foundation.dart';

class VideoEditor extends StatefulWidget {
  const VideoEditor({
    super.key,
    this.width,
    this.height,
    this.onSend,
    required this.primaryColor,
    required this.secondaryColor,
    required this.maxVideoSeconds,
    required this.maxVideoSizeMB,
    required this.maxVideos,
    this.videoSendIcon,
    required this.showCaptionField,
  });

  final double? width;
  final double? height;
  final Future Function(
    List<FFUploadedFile> videoFiles,
    List<FFUploadedFile>? thumbnails,
    List<String>? blurhashes,
    String? caption,
  )? onSend;
  final Color primaryColor;
  final Color secondaryColor;
  final int maxVideoSeconds;
  final int maxVideoSizeMB;
  final int maxVideos;
  final Widget? videoSendIcon;
  final bool showCaptionField;

  @override
  State<VideoEditor> createState() => _VideoEditorState();
}

class _VideoEditorState extends State<VideoEditor>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  // Video state
  List<File> _videoFiles = [];
  List<VideoPlayerController?> _videoControllers = [];
  int _currentVideoIndex = 0;
  bool _isProcessing = false;

  // Upload UX state
  bool _isUploading = false;

  // Blurhash + thumbs
  List<String?> _blurHashes = [];
  final Map<int, Uint8List> _thumbnailCache = {};
  final Map<int, String> _blurHashCache = {};
  List<List<Uint8List>> _thumbnailsList = [];

  // Performance tracking
  List<bool> _isControllerInitialized = [];
  List<VideoMetadata?> _videoMetadata = [];

  // Camera state
  camera_pkg.CameraController? _cameraController;
  bool _cameraInitialized = false;

  // UI state
  final TextEditingController _captionController = TextEditingController();
  List<bool> _isVideoPlaying = [];
  late AnimationController _playPauseAnimationController;

  // Lifecycle
  bool _isDisposed = false;
  final _performanceThrottler = _PerformanceThrottler();

  // Size limit validation
  bool _showSizeLimitDialog = false;
  int? _oversizedVideoIndex;

  // Constants
  static const _thumbnailSize = Size(120, 120);
  static const _blurhashSize = Size(16, 16);
  static const _thumbnailCount = 5;
  static const _supportedVideoFormats = [
    '.mp4',
    '.mov',
    '.avi',
    '.mkv',
    '.webm',
    '.m4v',
    '.3gp'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _playPauseAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _openVideoPicker());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pauseAllVideos();
    } else if (state == AppLifecycleState.resumed && _videoFiles.isNotEmpty) {
      if (_currentVideoIndex < _isVideoPlaying.length &&
          _isVideoPlaying[_currentVideoIndex]) {
        _videoControllers[_currentVideoIndex]?.play();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _disposeAllControllers();
    _cameraController?.dispose();
    _captionController.dispose();
    _playPauseAnimationController.dispose();
    _performanceThrottler.dispose();
    super.dispose();
  }

  void _pauseAllVideos() {
    for (int i = 0; i < _videoControllers.length; i++) {
      if (_videoControllers[i] != null && _isVideoPlaying[i]) {
        _videoControllers[i]!.pause();
      }
    }
  }

  void _disposeAllControllers() {
    for (var controller in _videoControllers) {
      controller?.removeListener(() {});
      controller?.dispose();
    }
    _videoControllers.clear();
  }

  Future<void> _initializeCamera() async {
    if (_cameraInitialized) return;
    try {
      final cameras = await camera_pkg.availableCameras();
      if (cameras.isEmpty) return;
      _cameraController = camera_pkg.CameraController(
        cameras.firstWhere(
          (camera) =>
              camera.lensDirection == camera_pkg.CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        camera_pkg.ResolutionPreset.medium,
        enableAudio: true,
      );
      await _cameraController?.initialize();
      if (mounted && !_isDisposed) setState(() => _cameraInitialized = true);
    } catch (e) {
      debugPrint("Camera init error: $e");
      if (mounted && !_isDisposed) {
        _showErrorSnackbar("Camera initialization failed");
      }
    }
  }

  Future<void> _openVideoPicker() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final assets = await asset_picker.AssetPicker.pickAssets(
        context,
        pickerConfig: asset_picker.AssetPickerConfig(
          maxAssets: widget.maxVideos,
          requestType: asset_picker.RequestType.video,
          specialPickerType: asset_picker.SpecialPickerType.noPreview,
          textDelegate: const asset_picker.EnglishAssetPickerTextDelegate(),
          specialItemBuilder: (context, _, __) => _buildCameraPreviewTile(),
        ),
      );

      if (assets != null && assets.isNotEmpty) {
        await _processSelectedVideos(assets);
      } else if (assets == null &&
          _videoFiles.isEmpty &&
          mounted &&
          !_isDisposed) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorSnackbar("Failed to pick videos: ${e.toString()}");
    } finally {
      if (mounted && !_isDisposed) setState(() => _isProcessing = false);
    }
  }

  Widget _buildCameraPreviewTile() {
    return GestureDetector(
      onTap: _openCamera,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_cameraController != null && _cameraInitialized)
              camera_pkg.CameraPreview(_cameraController!)
            else
              Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.videocam, size: 42, color: Colors.grey),
                ),
              ),
            const Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "Camera",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCamera() async {
    setState(() => _isProcessing = true);
    try {
      final entity = await camera_picker.CameraPicker.pickFromCamera(
        context,
        pickerConfig: camera_picker.CameraPickerConfig(
          enableAudio: true,
          enableRecording: true,
          onlyEnableRecording: true,
          textDelegate: const camera_picker.EnglishCameraPickerTextDelegate(),
          preferredLensDirection: camera_picker.CameraLensDirection.back,
          maximumRecordingDuration: Duration(seconds: widget.maxVideoSeconds),
        ),
      );
      if (entity != null) await _processSelectedVideos([entity]);
    } catch (e) {
      _showErrorSnackbar("Camera error: ${e.toString()}");
    } finally {
      if (mounted && !_isDisposed) setState(() => _isProcessing = false);
    }
  }

  Future<void> _processSelectedVideos(
      List<asset_picker.AssetEntity> assets) async {
    setState(() => _isProcessing = true);
    try {
      // Clear previous state
      _disposeAllControllers();
      _videoFiles.clear();
      _videoControllers.clear();
      _isVideoPlaying.clear();
      _thumbnailsList.clear();
      _blurHashes.clear();
      _isControllerInitialized.clear();
      _videoMetadata.clear();
      _thumbnailCache.clear();
      _blurHashCache.clear();

      List<File> validVideos = [];

      for (var asset in assets) {
        File? file = await asset.file;
        if (file == null) continue;

        // Check if video format is supported
        final fileExtension = path.extension(file.path).toLowerCase();
        if (!_supportedVideoFormats.contains(fileExtension)) {
          _showErrorSnackbar(
              'Unsupported video format: $fileExtension. Supported formats: ${_supportedVideoFormats.join(', ')}');
          continue;
        }

        // Check file size and duration
        final fileSize = await file.length();
        final duration = await _getVideoDuration(file);
        final exceedsSize = widget.maxVideoSizeMB > 0 &&
            fileSize > widget.maxVideoSizeMB * 1024 * 1024;
        final exceedsDuration = widget.maxVideoSeconds > 0 &&
            duration.inSeconds > widget.maxVideoSeconds;

        // If video exceeds limits, open editor
        if (exceedsSize || exceedsDuration) {
          _showLimitExceededSnackbar(exceedsSize, exceedsDuration);

          final edited = await Navigator.push<File?>(
            context,
            MaterialPageRoute(
              builder: (context) => _VideoEditorScreen(
                file: file!,
                maxVideoSeconds: widget.maxVideoSeconds,
                maxTrimDuration: duration.inSeconds > widget.maxVideoSeconds
                    ? Duration(seconds: widget.maxVideoSeconds)
                    : duration,
                initialController:
                    _videoControllers.isNotEmpty ? _videoControllers[0] : null,
              ),
            ),
          );

          if (edited == null) continue;
          file = edited;
        }

        validVideos.add(file);
      }

      if (validVideos.isEmpty) {
        if (mounted && !_isDisposed) {
          Navigator.of(context).pop();
        }
        return;
      }

      _videoFiles.addAll(validVideos);

      // Initialize state for each video
      for (int i = 0; i < _videoFiles.length; i++) {
        _isVideoPlaying.add(false);
        _blurHashes.add(null);
        _isControllerInitialized.add(false);
        _videoMetadata.add(null);
        _thumbnailsList.add([]);
        _videoControllers.add(null);
      }

      // Load first video
      if (_videoFiles.isNotEmpty) {
        await _loadVideo(0);
      }
    } catch (e) {
      _showErrorSnackbar("Video processing error: ${e.toString()}");
      if (mounted && !_isDisposed && _videoFiles.isEmpty) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted && !_isDisposed) setState(() => _isProcessing = false);
    }
  }

  void _showLimitExceededSnackbar(bool exceedsSize, bool exceedsDuration) {
    String message;

    if (exceedsSize && exceedsDuration) {
      message =
          'Video exceeds size (${widget.maxVideoSizeMB}MB) and duration (${widget.maxVideoSeconds}s) limits. Opening editor...';
    } else if (exceedsSize) {
      message =
          'Video exceeds ${widget.maxVideoSizeMB}MB size limit. Opening editor...';
    } else {
      message =
          'Video exceeds ${widget.maxVideoSeconds}s duration limit. Opening editor...';
    }

    if (mounted && !_isDisposed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    }
  }

  Future<void> _preloadVideo(int index) async {
    if (index >= _videoFiles.length || _videoControllers[index] != null) return;

    try {
      final controller = VideoPlayerController.file(_videoFiles[index]);
      await controller.initialize();

      if (_isDisposed) {
        controller.dispose();
        return;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          _videoControllers[index] = controller;
        });

        // Generate metadata for the preloaded video
        _performanceThrottler.scheduleTask(() async {
          _videoMetadata[index] = await ProVideoEditor.instance.getMetadata(
            EditorVideo.file(_videoFiles[index]),
          );
          if (mounted && !_isDisposed) setState(() {});
        });

        _performanceThrottler.scheduleTask(() {
          _generateBlurHash(index);
          _generateThumbnails(index);
        });
      }
    } catch (e) {
      debugPrint("Error preloading video $index: $e");
    }
  }

  Future<void> _loadVideo(int index) async {
    if (index < 0 || index >= _videoFiles.length || _isDisposed) return;

    setState(() => _isProcessing = true);

    try {
      // Pause current video
      if (_currentVideoIndex < _videoControllers.length &&
          _videoControllers[_currentVideoIndex] != null &&
          _isVideoPlaying[_currentVideoIndex]) {
        await _videoControllers[_currentVideoIndex]!.pause();
        setState(() => _isVideoPlaying[_currentVideoIndex] = false);
      }

      // Initialize controller if not already done
      if (_videoControllers[index] == null) {
        final controller = VideoPlayerController.file(_videoFiles[index]);
        await controller.initialize();

        if (_isDisposed) {
          controller.dispose();
          return;
        }

        _videoControllers[index] = controller;
      }

      setState(() => _currentVideoIndex = index);

      // Play the new video
      await _videoControllers[index]!.seekTo(Duration.zero);
      await _videoControllers[index]!.play();

      setState(() => _isVideoPlaying[index] = true);
      _playPauseAnimationController.forward();

      // Generate metadata if not already available
      if (_videoMetadata[index] == null) {
        _performanceThrottler.scheduleTask(() async {
          _videoMetadata[index] = await ProVideoEditor.instance.getMetadata(
            EditorVideo.file(_videoFiles[index]),
          );
          if (mounted && !_isDisposed) setState(() {});
        });
      }

      if (_thumbnailsList[index].isEmpty) {
        _performanceThrottler.scheduleTask(() {
          _generateBlurHash(index);
          _generateThumbnails(index);
        });
      }

      // Preload adjacent videos
      if (index > 0 && _videoControllers[index - 1] == null) {
        _performanceThrottler.scheduleTask(() {
          _preloadVideo(index - 1);
        });
      }

      if (index < _videoFiles.length - 1 &&
          _videoControllers[index + 1] == null) {
        _performanceThrottler.scheduleTask(() {
          _preloadVideo(index + 1);
        }, delay: const Duration(seconds: 1));
      }
    } catch (e) {
      debugPrint("Error loading video: $e");
      _showErrorSnackbar("Failed to load video");

      // Remove problematic video
      _videoFiles.removeAt(index);
      _videoControllers.removeAt(index)?.dispose();
      _isVideoPlaying.removeAt(index);
      _blurHashes.removeAt(index);
      _isControllerInitialized.removeAt(index);
      _videoMetadata.removeAt(index);
      _thumbnailsList.removeAt(index);

      if (_videoFiles.isEmpty) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted && !_isDisposed) setState(() => _isProcessing = false);
    }
  }

  Future<void> _openEditorForCurrentVideo() async {
    final currentFile = _videoFiles[_currentVideoIndex];
    final duration = await _getVideoDuration(currentFile);

    final edited = await Navigator.push<File?>(
      context,
      MaterialPageRoute(
        builder: (_) => _VideoEditorScreen(
          file: currentFile,
          maxVideoSeconds: widget.maxVideoSeconds,
          maxTrimDuration: duration.inSeconds > widget.maxVideoSeconds
              ? Duration(seconds: widget.maxVideoSeconds)
              : duration,
          initialController: _videoControllers[_currentVideoIndex],
          initialMetadata: _videoMetadata[_currentVideoIndex],
          initialThumbnails: _thumbnailsList[_currentVideoIndex]
              .map((b) => MemoryImage(b))
              .toList(),
        ),
      ),
    );

    if (edited != null && mounted && !_isDisposed) {
      final changed = edited.path != _videoFiles[_currentVideoIndex].path;
      _videoFiles[_currentVideoIndex] = edited;
      _thumbnailCache.remove(_currentVideoIndex);
      _blurHashCache.remove(_currentVideoIndex);

      if (changed) {
        _videoControllers[_currentVideoIndex]?.dispose();
        _videoControllers[_currentVideoIndex] = null;
      }
      await _loadVideo(_currentVideoIndex);
    }
  }

  Future<void> _generateBlurHash(int index) async {
    if (index < 0 || index >= _videoFiles.length || _isDisposed) return;

    if (_blurHashCache.containsKey(index)) {
      if (mounted && !_isDisposed) {
        setState(() => _blurHashes[index] = _blurHashCache[index]);
      }
      return;
    }

    try {
      final thumbnails = await ProVideoEditor.instance.getThumbnails(
        ThumbnailConfigs(
          video: EditorVideo.file(_videoFiles[index]),
          outputFormat: ThumbnailFormat.jpeg,
          timestamps: [Duration.zero],
          outputSize: _blurhashSize,
          boxFit: ThumbnailBoxFit.cover,
        ),
      );

      if (thumbnails.isNotEmpty && !_isDisposed) {
        final blurHash = await compute(_computeBlurHash, thumbnails.first);

        if (blurHash != null && mounted && !_isDisposed) {
          _blurHashCache[index] = blurHash;
          setState(() => _blurHashes[index] = blurHash);
        }
      }
    } catch (e) {
      debugPrint("Blurhash error: $e");
      if (mounted && !_isDisposed) {
        setState(() => _blurHashes[index] = "L5H2EC=PM+yV0g-mq.wG9c010J}I");
      }
    }
  }

  static String? _computeBlurHash(Uint8List imageData) {
    try {
      final image = img.decodeImage(imageData);
      if (image != null) {
        return blurhash_lib.BlurHash.encode(image, numCompX: 4, numCompY: 3)
            .hash;
      }
    } catch (e) {
      debugPrint("Isolate blurhash error: $e");
    }
    return null;
  }

  Future<void> _generateThumbnails(int index) async {
    if (index < 0 || index >= _videoFiles.length || _isDisposed) return;

    if (_thumbnailCache.containsKey(index) && mounted && !_isDisposed) {
      setState(() {
        if (_thumbnailsList[index].isEmpty) {
          _thumbnailsList[index] = [_thumbnailCache[index]!];
        }
      });
      return;
    }

    try {
      final duration = _videoControllers[index]?.value.duration ??
          await _getVideoDuration(_videoFiles[index]);

      final timestamps = List.generate(_thumbnailCount, (i) {
        final timeMs = (i * duration.inMilliseconds / _thumbnailCount).round();
        return Duration(milliseconds: timeMs);
      });

      final thumbnails = await ProVideoEditor.instance.getThumbnails(
        ThumbnailConfigs(
          video: EditorVideo.file(_videoFiles[index]),
          outputFormat: ThumbnailFormat.jpeg,
          timestamps: timestamps,
          outputSize: _thumbnailSize,
          boxFit: ThumbnailBoxFit.cover,
        ),
      );

      if (thumbnails.isNotEmpty && mounted && !_isDisposed) {
        _thumbnailCache[index] = thumbnails.first;
        setState(() => _thumbnailsList[index] = thumbnails);
      }
    } catch (e) {
      debugPrint("Thumbnail error: $e");
    }
  }

  Future<Duration> _getVideoDuration(File file) async {
    try {
      final controller = VideoPlayerController.file(file);
      await controller.initialize();
      final duration = controller.value.duration;
      controller.dispose();
      return duration;
    } catch (e) {
      debugPrint("Error getting video duration: $e");
      return const Duration(seconds: 0);
    }
  }

  Future<void> _togglePlayPause() async {
    if (_currentVideoIndex >= _videoControllers.length ||
        _videoControllers[_currentVideoIndex] == null) return;

    if (_isVideoPlaying[_currentVideoIndex]) {
      await _videoControllers[_currentVideoIndex]!.pause();
      if (mounted && !_isDisposed) {
        setState(() => _isVideoPlaying[_currentVideoIndex] = false);
      }
      _playPauseAnimationController.reverse();
    } else {
      await _videoControllers[_currentVideoIndex]!.play();
      if (mounted && !_isDisposed) {
        setState(() => _isVideoPlaying[_currentVideoIndex] = true);
      }
      _playPauseAnimationController.forward();
    }
  }

  Future<void> _sendVideos() async {
    if (_videoFiles.isEmpty || widget.onSend == null || _isDisposed) return;

    // Check for video size and duration limits
    final validationResult = await _validateVideos();
    if (!validationResult.isValid) {
      setState(() {
        _showSizeLimitDialog = true;
        _oversizedVideoIndex = validationResult.oversizedIndex;
      });
      return;
    }

    setState(() {
      _isProcessing = false;
      _isUploading = true;
    });

    try {
      final videoUploads = <FFUploadedFile>[];
      final thumbnailUploads = <FFUploadedFile>[];
      final blurhashes = <String>[];

      for (int i = 0; i < _videoFiles.length; i++) {
        final file = _videoFiles[i];

        // Thumbnail (use cache if exists)
        Uint8List thumbnailBytes;
        if (_thumbnailCache.containsKey(i)) {
          thumbnailBytes = _thumbnailCache[i]!;
        } else {
          final thumbs = await ProVideoEditor.instance.getThumbnails(
            ThumbnailConfigs(
              video: EditorVideo.file(file),
              outputFormat: ThumbnailFormat.jpeg,
              timestamps: [Duration.zero],
              outputSize: _thumbnailSize,
              boxFit: ThumbnailBoxFit.cover,
            ),
          );
          if (thumbs.isEmpty) {
            throw Exception("Failed to generate thumbnail");
          }
          thumbnailBytes = thumbs.first;
          _thumbnailCache[i] = thumbnailBytes;
        }

        // Blurhash (use cache if exists)
        String blurhash;
        if (_blurHashCache.containsKey(i)) {
          blurhash = _blurHashCache[i]!;
        } else {
          final image = img.decodeImage(thumbnailBytes);
          if (image == null) throw Exception("Failed to decode thumbnail");
          blurhash =
              blurhash_lib.BlurHash.encode(image, numCompX: 4, numCompY: 3)
                  .hash;
          _blurHashCache[i] = blurhash;
        }

        final videoBytes = await file.readAsBytes();

        videoUploads.add(FFUploadedFile(
          name: path.basename(file.path),
          bytes: videoBytes,
        ));

        thumbnailUploads.add(FFUploadedFile(
          name: 'thumbnail_${path.basename(file.path)}.jpg',
          bytes: thumbnailBytes,
        ));

        blurhashes.add(blurhash);
      }

      await widget.onSend!(
        videoUploads,
        thumbnailUploads,
        blurhashes,
        _captionController.text.trim().isEmpty
            ? null
            : _captionController.text.trim(),
      );
    } catch (e) {
      _showErrorSnackbar("Failed to send videos: ${e.toString()}");
    } finally {
      if (mounted && !_isDisposed) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<VideoValidationResult> _validateVideos() async {
    for (int i = 0; i < _videoFiles.length; i++) {
      final file = _videoFiles[i];

      // Check file size
      final fileSize = await file.length();
      if (widget.maxVideoSizeMB > 0 &&
          fileSize > widget.maxVideoSizeMB * 1024 * 1024) {
        return VideoValidationResult(
            isValid: false, oversizedIndex: i, errorType: VideoErrorType.size);
      }

      // Check video duration
      final duration = await _getVideoDuration(file);
      if (widget.maxVideoSeconds > 0 &&
          duration.inSeconds > widget.maxVideoSeconds) {
        return VideoValidationResult(
            isValid: false,
            oversizedIndex: i,
            errorType: VideoErrorType.duration);
      }
    }

    return VideoValidationResult(isValid: true);
  }

  Future<void> _openEditorForOversizedVideo() async {
    if (_oversizedVideoIndex == null) return;

    final duration =
        await _getVideoDuration(_videoFiles[_oversizedVideoIndex!]);

    final edited = await Navigator.push<File?>(
      context,
      MaterialPageRoute(
        builder: (_) => _VideoEditorScreen(
          file: _videoFiles[_oversizedVideoIndex!],
          maxVideoSeconds: widget.maxVideoSeconds,
          maxTrimDuration: duration.inSeconds > widget.maxVideoSeconds
              ? Duration(seconds: widget.maxVideoSeconds)
              : duration,
          initialController: _videoControllers[_oversizedVideoIndex!],
          initialMetadata: _videoMetadata[_oversizedVideoIndex!],
          initialThumbnails: _thumbnailsList[_oversizedVideoIndex!]
              .map((b) => MemoryImage(b))
              .toList(),
        ),
      ),
    );

    if (edited != null && mounted && !_isDisposed) {
      final changed = edited.path != _videoFiles[_oversizedVideoIndex!].path;
      _videoFiles[_oversizedVideoIndex!] = edited;
      _thumbnailCache.remove(_oversizedVideoIndex!);
      _blurHashCache.remove(_oversizedVideoIndex!);

      if (changed) {
        _videoControllers[_oversizedVideoIndex!]?.dispose();
        _videoControllers[_oversizedVideoIndex!] = null;
      }
      await _loadVideo(_oversizedVideoIndex!);
    }

    setState(() {
      _showSizeLimitDialog = false;
      _oversizedVideoIndex = null;
    });
  }

  void _navigateBackToPicker() {
    setState(() {
      _showSizeLimitDialog = false;
      _oversizedVideoIndex = null;
    });
    _openVideoPicker();
  }

  void _showBackToPickerConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Go back to video picker?'),
        content: Text('You will lose any unsent videos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _openVideoPicker();
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildSizeLimitDialog() {
    if (!_showSizeLimitDialog || _oversizedVideoIndex == null) {
      return const SizedBox.shrink();
    }

    final errorType = _getVideoErrorType();
    final errorMessage = errorType == VideoErrorType.size
        ? 'Video exceeds maximum size of ${widget.maxVideoSizeMB}MB. Please trim it.'
        : 'Video exceeds maximum duration of ${widget.maxVideoSeconds} seconds. Please trim it.';

    return AlertDialog(
      backgroundColor: Colors.grey[900],
      title: Text(
        'Video Too Large',
        style: TextStyle(color: widget.secondaryColor),
      ),
      content: Text(
        errorMessage,
        style: TextStyle(color: widget.secondaryColor.withOpacity(0.8)),
      ),
      actions: [
        TextButton(
          onPressed: _navigateBackToPicker,
          child: Text(
            'Cancel',
            style: TextStyle(color: widget.secondaryColor),
          ),
        ),
        ElevatedButton(
          onPressed: _openEditorForOversizedVideo,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.primaryColor,
          ),
          child: Text(
            'Trim Now',
            style: TextStyle(color: widget.secondaryColor),
          ),
        ),
      ],
    );
  }

  VideoErrorType _getVideoErrorType() {
    if (_oversizedVideoIndex != null) {
      final file = _videoFiles[_oversizedVideoIndex!];
      final fileSize = file.lengthSync();
      if (widget.maxVideoSizeMB > 0 &&
          fileSize > widget.maxVideoSizeMB * 1024 * 1024) {
        return VideoErrorType.size;
      }
    }
    return VideoErrorType.duration;
  }

  void _showErrorSnackbar(String message) {
    if (mounted && !_isDisposed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }

  Widget _buildVideoPreview() {
    if (_currentVideoIndex >= _videoControllers.length ||
        _videoControllers[_currentVideoIndex] == null ||
        !_videoControllers[_currentVideoIndex]!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final currentMetadata = _videoMetadata[_currentVideoIndex];
    final fileSize = currentMetadata != null
        ? _formatFileSize(currentMetadata.fileSize)
        : 'Loading...';

    return Stack(
      children: [
        if (_videoControllers[_currentVideoIndex]!.value.isInitialized)
          Center(
            child: AspectRatio(
              aspectRatio:
                  _videoControllers[_currentVideoIndex]!.value.aspectRatio,
              child: VideoPlayer(_videoControllers[_currentVideoIndex]!),
            ),
          ),
        Center(
          child: AnimatedOpacity(
            opacity: _isVideoPlaying[_currentVideoIndex] ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: GestureDetector(
              onTap: _togglePlayPause,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(24),
                child: AnimatedIcon(
                  icon: AnimatedIcons.play_pause,
                  progress: _playPauseAnimationController,
                  size: 48,
                  color: widget.secondaryColor,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            color: widget.primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _openEditorForCurrentVideo(),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _thumbnailsList.isNotEmpty &&
                                _thumbnailsList[_currentVideoIndex].isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(
                                  _thumbnailsList[_currentVideoIndex].first,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Icon(Icons.videocam,
                                color: widget.secondaryColor, size: 24),
                      ),
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.edit,
                            color: widget.secondaryColor, size: 24),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (widget.showCaptionField) ...[
                  Expanded(
                    child: TextField(
                      controller: _captionController,
                      style: TextStyle(color: widget.secondaryColor),
                      decoration: InputDecoration(
                        hintText: 'Add a caption...',
                        hintStyle: TextStyle(
                            color: widget.secondaryColor.withOpacity(0.7)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.3),
                      ),
                      maxLines: 2,
                      minLines: 1,
                    ),
                  ),
                ] else ...[
                  const Spacer(),
                ],
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.primaryColor
                        .withOpacity(_isUploading ? 0.4 : 0.8),
                  ),
                  child: IconButton(
                    padding: const EdgeInsets.all(8),
                    icon: widget.videoSendIcon ??
                        Icon(Icons.send,
                            color: widget.secondaryColor, size: 28),
                    onPressed: _isUploading ? null : _sendVideos,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: widget.primaryColor.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_currentVideoIndex + 1}/${_videoFiles.length}',
                  style: TextStyle(
                    color: widget.secondaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (currentMetadata != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    fileSize,
                    style: TextStyle(
                      color: widget.secondaryColor.withOpacity(0.8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoSelector() {
    if (_videoFiles.length <= 1) return const SizedBox.shrink();

    return Container(
      height: 80,
      color: Colors.black.withOpacity(0.3),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _videoFiles.length,
        itemBuilder: (context, index) {
          final isSelected = index == _currentVideoIndex;
          return GestureDetector(
            onTap: () => _loadVideo(index),
            child: Container(
              width: 80,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? widget.primaryColor : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Stack(
                children: [
                  if (_thumbnailsList[index].isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        _thumbnailsList[index].first,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      color: Colors.grey[800],
                      child: Center(
                        child: Icon(
                          Icons.videocam,
                          color: widget.secondaryColor,
                          size: 24,
                        ),
                      ),
                    ),
                  if (isSelected)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.check_circle,
                          color: widget.primaryColor,
                          size: 24,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUploadOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Uploading...',
              style: TextStyle(
                color: widget.secondaryColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isProcessing && !_isUploading,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_isUploading) {
          _showErrorSnackbar("Please wait for upload to complete");
        } else if (_isProcessing) {
          _showErrorSnackbar("Please wait for processing to complete");
        } else if (_videoFiles.isEmpty) {
          Navigator.of(context).pop();
        } else {
          _showBackToPickerConfirmation();
        }
      },
      child: Container(
        width: widget.width,
        height: widget.height,
        color: Colors.black,
        child: _isProcessing || _videoFiles.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Stack(
                children: [
                  Column(
                    children: [
                      Expanded(child: _buildVideoPreview()),
                      _buildVideoSelector(),
                    ],
                  ),
                  if (_isUploading) _buildUploadOverlay(),
                  if (_showSizeLimitDialog) _buildSizeLimitDialog(),
                ],
              ),
      ),
    );
  }
}

class _VideoEditorScreen extends StatefulWidget {
  final File file;
  final int maxVideoSeconds;
  final Duration maxTrimDuration;
  final VideoPlayerController? initialController;
  final VideoMetadata? initialMetadata;
  final List<ImageProvider>? initialThumbnails;

  const _VideoEditorScreen({
    required this.file,
    required this.maxVideoSeconds,
    required this.maxTrimDuration,
    this.initialController,
    this.initialMetadata,
    this.initialThumbnails,
  });

  @override
  State<_VideoEditorScreen> createState() => _VideoEditorScreenState();
}

class _VideoEditorScreenState extends State<_VideoEditorScreen> {
  final _outputFormat = VideoOutputFormat.mp4;

  /// Video editor configuration settings with maxTrimDuration
  late final VideoEditorConfigs _videoConfigs = VideoEditorConfigs(
    initialMuted: true,
    initialPlay: false,
    isAudioSupported: true,
    minTrimDuration: const Duration(seconds: 1),
    maxTrimDuration: widget.maxTrimDuration,
  );

  bool _isSeeking = false;
  TrimDurationSpan? _durationSpan;
  TrimDurationSpan? _tempDurationSpan;
  ProVideoController? _proVideoController;
  List<ImageProvider>? _thumbnails;
  late VideoMetadata _videoMetadata;
  final int _thumbnailCount = 7;
  late EditorVideo _video;
  String? _outputPath;
  Duration _videoGenerationTime = Duration.zero;
  late VideoPlayerController _videoController;
  final _taskId = DateTime.now().microsecondsSinceEpoch.toString();
  bool _isDisposed = false;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _video = EditorVideo.file(widget.file);
    _initializePlayer();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _videoController.dispose();
    super.dispose();
  }

  Future<void> _setMetadata() async {
    _videoMetadata = widget.initialMetadata ??
        await ProVideoEditor.instance.getMetadata(_video);
  }

  void _generateThumbnails() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _isDisposed) return;

      var imageWidth = MediaQuery.sizeOf(context).width /
          _thumbnailCount *
          MediaQuery.devicePixelRatioOf(context);

      List<Uint8List> thumbnailList = [];

      if (!kIsWeb && Platform.isAndroid) {
        thumbnailList = await ProVideoEditor.instance.getKeyFrames(
          KeyFramesConfigs(
            video: _video,
            outputSize: Size.square(imageWidth),
            boxFit: ThumbnailBoxFit.cover,
            maxOutputFrames: _thumbnailCount,
            outputFormat: ThumbnailFormat.jpeg,
          ),
        );
      } else {
        final duration = _videoMetadata.duration;
        final segmentDuration = duration.inMilliseconds / _thumbnailCount;

        thumbnailList = await ProVideoEditor.instance.getThumbnails(
          ThumbnailConfigs(
            video: _video,
            outputSize: Size.square(imageWidth),
            boxFit: ThumbnailBoxFit.cover,
            timestamps: List.generate(_thumbnailCount, (i) {
              final midpointMs = (i + 0.5) * segmentDuration;
              return Duration(milliseconds: midpointMs.round());
            }),
            outputFormat: ThumbnailFormat.jpeg,
          ),
        );
      }

      List<ImageProvider> temporaryThumbnails =
          thumbnailList.map(MemoryImage.new).toList();

      var cacheList =
          temporaryThumbnails.map((item) => precacheImage(item, context));
      await Future.wait(cacheList);
      _thumbnails = temporaryThumbnails;

      if (_proVideoController != null) {
        _proVideoController!.thumbnails = _thumbnails;
      }
    });
  }

  void _initializePlayer() async {
    await _setMetadata();
    _generateThumbnails();

    _videoController =
        widget.initialController ?? VideoPlayerController.file(widget.file);

    if (widget.initialController == null) {
      await _videoController.initialize();
    }

    await Future.wait([
      if (widget.initialController == null) _videoController.initialize(),
      _videoController.setLooping(false),
      _videoController.setVolume(_videoConfigs.initialMuted ? 0 : 100),
      _videoConfigs.initialPlay
          ? _videoController.play()
          : _videoController.pause(),
    ]);

    if (!mounted || _isDisposed) return;

    _proVideoController = ProVideoController(
      videoPlayer: _buildVideoPlayer(),
      initialResolution: _videoMetadata.resolution,
      videoDuration: _videoMetadata.duration,
      fileSize: _videoMetadata.fileSize,
      thumbnails: _thumbnails,
    );

    _videoController.addListener(_onDurationChange);

    setState(() {});
  }

  void _onDurationChange() {
    var totalVideoDuration = _videoMetadata.duration;
    var duration = _videoController.value.position;
    _proVideoController!.setPlayTime(duration);

    if (_durationSpan != null && duration >= _durationSpan!.end) {
      _seekToPosition(_durationSpan!);
    } else if (duration >= totalVideoDuration) {
      _seekToPosition(
        TrimDurationSpan(start: Duration.zero, end: totalVideoDuration),
      );
    }
  }

  Future<void> _seekToPosition(TrimDurationSpan span) async {
    _durationSpan = span;

    if (_isSeeking) {
      _tempDurationSpan = span;
      return;
    }
    _isSeeking = true;

    _proVideoController!.pause();
    _proVideoController!.setPlayTime(_durationSpan!.start);

    await _videoController.pause();
    await _videoController.seekTo(span.start);

    _isSeeking = false;

    if (_tempDurationSpan != null) {
      TrimDurationSpan nextSeek = _tempDurationSpan!;
      _tempDurationSpan = null;
      await _seekToPosition(nextSeek);
    }
  }

  Future<void> generateVideo(CompleteParameters parameters) async {
    final stopwatch = Stopwatch()..start();
    setState(() => _isExporting = true);

    unawaited(_videoController.pause());

    var exportModel = RenderVideoModel(
      id: _taskId,
      video: _video,
      outputFormat: _outputFormat,
      enableAudio: _proVideoController?.isAudioEnabled ?? true,
      imageBytes: parameters.layers.isNotEmpty ? parameters.image : null,
      blur: parameters.blur,
      colorMatrixList: parameters.colorFilters,
      startTime: parameters.startTime,
      endTime: parameters.endTime,
      transform: parameters.isTransformed
          ? ExportTransform(
              width: parameters.cropWidth,
              height: parameters.cropHeight,
              rotateTurns: parameters.rotateTurns,
              x: parameters.cropX,
              y: parameters.cropY,
              flipX: parameters.flipX,
              flipY: parameters.flipY,
            )
          : null,
    );

    try {
      final directory = await getTemporaryDirectory();
      final now = DateTime.now().millisecondsSinceEpoch;
      _outputPath = await ProVideoEditor.instance.renderVideoToFile(
        '${directory.path}/my_video_$now.mp4',
        exportModel,
      );
      _videoGenerationTime = stopwatch.elapsed;
    } catch (e) {
      debugPrint("Export error: $e");
      if (mounted && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to export video: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted && !_isDisposed) {
        setState(() => _isExporting = false);
      }
    }
  }

  void onCloseEditor(EditorMode editorMode) async {
    if (editorMode != EditorMode.main) return Navigator.pop(context);
    if (_outputPath != null) {
      final editedFile = File(_outputPath!);
      Navigator.pop(context, editedFile);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _proVideoController == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                ProImageEditor.video(
                  _proVideoController!,
                  callbacks: ProImageEditorCallbacks(
                    onCompleteWithParameters: generateVideo,
                    onCloseEditor: onCloseEditor,
                    videoEditorCallbacks: VideoEditorCallbacks(
                      onPause: _videoController.pause,
                      onPlay: _videoController.play,
                      onMuteToggle: (isMuted) {
                        _videoController.setVolume(isMuted ? 0 : 100);
                      },
                      onTrimSpanUpdate: (durationSpan) {
                        if (_videoController.value.isPlaying) {
                          _proVideoController!.pause();
                        }
                      },
                      onTrimSpanEnd: _seekToPosition,
                    ),
                  ),
                  configs: ProImageEditorConfigs(
                    videoEditor: _videoConfigs.copyWith(
                      playTimeSmoothingDuration:
                          const Duration(milliseconds: 600),
                    ),
                    paintEditor: const PaintEditorConfigs(
                      enableModePixelate: false,
                      enableModeBlur: false,
                    ),
                  ),
                ),
                if (_isExporting)
                  Container(
                    color: Colors.black.withOpacity(0.7),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text(
                            'Exporting...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildVideoPlayer() {
    return Center(
      child: AspectRatio(
        aspectRatio: _videoController.value.size.aspectRatio,
        child: VideoPlayer(_videoController),
      ),
    );
  }
}

class _PerformanceThrottler {
  final List<Function()> _tasks = [];
  Timer? _timer;
  bool _isDisposed = false;

  void scheduleTask(Function() task, {Duration delay = Duration.zero}) {
    if (_isDisposed) return;
    _tasks.add(task);
    if (_timer == null || !_timer!.isActive) {
      _timer = Timer(delay, _executeTasks);
    }
  }

  void _executeTasks() {
    if (_isDisposed || _tasks.isEmpty) return;
    final task = _tasks.removeAt(0);
    try {
      task();
    } catch (e) {
      debugPrint("Error executing throttled task: $e");
    }
    if (_tasks.isNotEmpty && !_isDisposed) {
      _timer = Timer(const Duration(milliseconds: 100), _executeTasks);
    }
  }

  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    _tasks.clear();
  }
}

class VideoValidationResult {
  final bool isValid;
  final int? oversizedIndex;
  final VideoErrorType? errorType;

  VideoValidationResult({
    required this.isValid,
    this.oversizedIndex,
    this.errorType,
  });
}

enum VideoErrorType { size, duration }